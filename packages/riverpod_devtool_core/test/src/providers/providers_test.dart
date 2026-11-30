import 'package:riverpod/riverpod.dart';
import 'package:riverpod/src/internals.dart' as internals;
import 'package:riverpod_devtool_core/src/frames.dart';
import 'package:riverpod_devtool_core/src/providers/providers.dart';
import 'package:riverpod_devtool_core/src/vm_service.dart';
import 'package:test/test.dart';

ProviderElementAddEvent _addEvent({
  required String elementId,
  required String originId,
  required String originLabel,
  String arg = '',
  bool? isFamily,
  String? stateId,
}) {
  final family = isFamily ?? arg.isNotEmpty;
  return ProviderElementAddEvent(
    provider: ProviderMeta.test(
      elementId: elementId,
      originId: originId,
      label: originLabel,
      argToStringValue: arg,
      origin: OriginMeta.test(
        id: originId,
        label: originLabel,
        isFamily: family,
      ),
    ),
    state: ProviderStateRef.test(cacheId: stateId ?? 'state-$elementId'),
    notifier: null,
  );
}

ProviderElementUpdateEvent _updateEvent({
  required String elementId,
  required String originId,
  required String originLabel,
  String arg = '',
  bool? isFamily,
  String? stateId,
}) {
  final family = isFamily ?? arg.isNotEmpty;
  return ProviderElementUpdateEvent(
    provider: ProviderMeta.test(
      elementId: elementId,
      originId: originId,
      label: originLabel,
      argToStringValue: arg,
      origin: OriginMeta.test(
        id: originId,
        label: originLabel,
        isFamily: family,
      ),
    ),
    next: ProviderStateRef.test(cacheId: stateId ?? 'state-$elementId'),
    notifier: null,
  );
}

List<FoldedFrame> _foldedFrames(List<Frame> frames) {
  FoldedFrame? previous;
  return [
    for (final frame in frames)
      (() {
        final folded = FoldedFrame(frame: frame, previous: previous);
        previous = folded;
        return folded;
      })(),
  ];
}

Future<void> _settleProviders(ProviderContainer container) async {
  final subscription = container.listen<AsyncValue<List<FoldedFrame>>>(
    framesProvider,
    (_, _) {},
    fireImmediately: true,
  );
  addTearDown(subscription.close);
  // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
  await container.read(framesProvider.future);
  await pumpEventQueue();
}

ProviderContainer _createContainer([
  List<internals.Override> overrides = const [],
]) {
  return ProviderContainer.test(
    overrides: [hotRestartEventProvider.overrideWith((ref) {}), ...overrides],
  );
}

void main() {
  group('provider state', () {
    test(
      'filtering during snapshot replacement sees the new origins',
      () async {
        List<FoldedFrame> snapshot(String id) => foldFrames(const [], [
          Frame.test(
            index: 0,
            events: [_addEvent(elementId: id, originId: id, originLabel: id)],
          ),
        ]);
        final container = _createContainer([
          framesProvider.overrideWithBuild((ref, self) => snapshot('old')),
        ]);
        await _settleProviders(container);
        final results = <OriginStates>[];
        final failures = <Object>[];
        // Read the picker as soon as frames change, before the origins listener
        // has a chance to update its separately stored state.
        final frames = container.listen(framesProvider, (_, next) {
          if (next.isLoading) return;
          try {
            results.add(
              container.read(
                filteredProvidersProvider((search: '', frame: FrameId(0))),
              ),
            );
          } catch (error) {
            failures.add(error);
          }
        });
        addTearDown(frames.close);
        final origins = container.listen(
          allDiscoveredOriginsProvider,
          (_, _) {},
        );
        addTearDown(origins.close);
        for (final id in ['new', 'another']) {
          container.read(framesProvider.notifier).state = AsyncData(
            snapshot(id),
          );
          await container.pump();
          expect(failures, isEmpty);
          expect(results.last.keys, [internals.OriginId(id)]);
          expect(results.last.values.single.foundCount, 1);
          expect(
            results
                .last
                .values
                .single
                .elements
                .single
                .element
                .provider
                .elementId,
            internals.ElementId(id),
          );
        }
      },
    );

    test(
      'selection and origins recover when snapshots discard providers',
      () async {
        List<FoldedFrame> snapshot(List<String> ids) => foldFrames(const [], [
          Frame.test(
            index: 0,
            events: [
              for (final id in ids)
                _addEvent(elementId: id, originId: id, originLabel: id),
            ],
          ),
        ]);
        final container = _createContainer([
          framesProvider.overrideWithBuild((ref, self) => snapshot(['a', 'b'])),
        ]);
        await _settleProviders(container);
        final selected = container.listen(
          selectedProviderProvider(''),
          (_, _) {},
        );
        final origins = container.listen(
          allDiscoveredOriginsProvider,
          (_, _) {},
        );
        addTearDown(selected.close);
        addTearDown(origins.close);
        await pumpEventQueue();
        expect(selected.read()?.element.provider.elementId, 'a');

        container.read(framesProvider.notifier).state = AsyncData(
          snapshot(['b']),
        );
        await pumpEventQueue();
        expect(selected.read()?.element.provider.elementId, 'b');
        expect(origins.read(), {'b'});

        container.read(framesProvider.notifier).state = AsyncData(snapshot([]));
        await pumpEventQueue();
        expect(selected.read(), isNull);
        expect(container.read(selectedFrameProvider), isNull);
        expect(origins.read(), isEmpty);
      },
    );

    test(
      'stopping history while an old frame is selected follows the snapshot',
      () async {
        final history = foldFrames(const [], [
          Frame.test(
            index: 0,
            events: [
              _addEvent(elementId: 'old', originId: 'old', originLabel: 'Old'),
            ],
          ),
          Frame.test(
            index: 1,
            events: [
              ProviderElementDisposeEvent(
                provider: ProviderMeta.test(elementId: 'old', originId: 'old'),
              ),
              _addEvent(
                elementId: 'current',
                originId: 'current',
                originLabel: 'Current',
              ),
            ],
          ),
        ]);
        final container = _createContainer([
          framesProvider.overrideWithBuild((ref, self) => history),
        ]);
        await _settleProviders(container);
        final selected = container.listen(
          selectedProviderProvider(''),
          (_, _) {},
        );
        addTearDown(selected.close);
        container.read(selectedFrameIdProvider.notifier).state =
            history.first.id;
        await pumpEventQueue();
        expect(selected.read()?.element.provider.elementId, 'old');

        final snapshot = foldFrames(history, [
          Frame.test(
            index: 0,
            events: [
              _updateEvent(
                elementId: 'current',
                originId: 'current',
                originLabel: 'Current',
              ),
            ],
          ),
        ]);
        container.read(framesProvider.notifier).state = AsyncData(snapshot);
        await pumpEventQueue();
        expect(container.read(selectedFrameProvider), same(snapshot.single));
        expect(selected.read()?.element.provider.elementId, 'current');
        expect(container.read(allDiscoveredOriginsProvider), {'current'});
      },
    );

    test(
      'latest snapshots update the selected provider without history',
      () async {
        List<FoldedFrame> snapshot(String stateId) => foldFrames(const [], [
          Frame.test(
            index: 0,
            events: [
              _updateEvent(
                elementId: 'counter',
                originId: 'counter-origin',
                originLabel: 'Counter',
                stateId: stateId,
              ),
            ],
          ),
        ]);

        final container = _createContainer([
          framesProvider.overrideWithBuild((ref, self) => snapshot('initial')),
        ]);
        await _settleProviders(container);
        final updates = <CacheId?>[];
        final selected = container.listen(
          selectedProviderProvider(''),
          (_, next) => updates.add(next?.element.state.state.id),
        );
        addTearDown(selected.close);
        await pumpEventQueue();
        expect(selected.read()?.element.state.state.id, CacheId('initial'));
        updates.clear();

        for (final stateId in ['second', 'third']) {
          container.read(framesProvider.notifier).state = AsyncData(
            snapshot(stateId),
          );
          await pumpEventQueue();
          expect(
            container.read(selectedFrameProvider),
            same(container.read(framesProvider).requireValue.single),
          );
          expect(selected.read()?.element.state.state.id, CacheId(stateId));
        }
        expect(updates, [CacheId('second'), CacheId('third')]);
      },
    );

    test(
      'allDiscoveredOriginsProvider tracks unique origins from add events',
      () async {
        final frames = _foldedFrames([
          Frame.test(
            index: 0,
            events: [
              _addEvent(
                elementId: 'alpha-1',
                originId: 'origin-alpha',
                originLabel: 'Alpha',
              ),
              _addEvent(
                elementId: 'beta-1',
                originId: 'origin-beta',
                originLabel: 'Beta',
              ),
            ],
          ),
          Frame.test(
            index: 1,
            events: [
              _addEvent(
                elementId: 'alpha-2',
                originId: 'origin-alpha',
                originLabel: 'Alpha',
              ),
              _updateEvent(
                elementId: 'beta-1',
                originId: 'origin-beta',
                originLabel: 'Beta',
              ),
            ],
          ),
        ]);
        final container = _createContainer([
          framesProvider.overrideWithBuild((ref, self) => frames),
        ]);

        await _settleProviders(container);

        expect(container.read(allDiscoveredOriginsProvider), {
          internals.OriginId('origin-alpha'),
          internals.OriginId('origin-beta'),
        });
      },
    );

    test(
      'filteredProvidersProvider groups matches and preserves per-origin counts',
      () async {
        final frames = _foldedFrames([
          Frame.test(
            index: 0,
            events: [
              _addEvent(
                elementId: 'alpha-1',
                originId: 'origin-alpha',
                originLabel: 'Alpha',
                arg: 'first value',
              ),
              _addEvent(
                elementId: 'beta-1',
                originId: 'origin-beta',
                originLabel: 'Beta',
                arg: 'other value',
              ),
            ],
          ),
          Frame.test(
            index: 1,
            events: [
              _updateEvent(
                elementId: 'alpha-1',
                originId: 'origin-alpha',
                originLabel: 'Alpha',
                arg: 'still not matching',
              ),
              _addEvent(
                elementId: 'alpha-2',
                originId: 'origin-alpha',
                originLabel: 'Alpha',
                arg: 'needle value',
              ),
            ],
          ),
        ]);
        final container = _createContainer([
          framesProvider.overrideWithBuild((ref, self) => frames),
        ]);

        await _settleProviders(container);

        final result = container.read(
          filteredProvidersProvider((search: 'needle', frame: FrameId(1))),
        );
        final alpha = result[internals.OriginId('origin-alpha')];
        final beta = result[internals.OriginId('origin-beta')];

        expect(alpha, isNotNull);
        expect(alpha!.foundCount, 2);
        expect(alpha.elements, hasLength(1));
        expect(
          alpha.elements.single.element.provider.elementId,
          internals.ElementId('alpha-2'),
        );
        expect(alpha.elements.single.argMatch.didMatch, isTrue);
        expect(alpha.elements.single.status, ProviderStatusInFrame.added);

        expect(beta, isNotNull);
        expect(beta!.foundCount, 1);
        expect(beta.elements, isEmpty);
      },
    );

    test(
      'selectedProviderIdProvider picks the first match again when selection becomes invalid',
      () async {
        final container = _createContainer([
          framesProvider.overrideWithBuild(
            (ref, self) => _foldedFrames([
              Frame.test(
                index: 0,
                events: [
                  _addEvent(
                    elementId: 'alpha-1',
                    originId: 'origin-alpha',
                    originLabel: 'Alpha',
                  ),
                  _addEvent(
                    elementId: 'beta-1',
                    originId: 'origin-beta',
                    originLabel: 'Beta',
                  ),
                ],
              ),
            ]),
          ),
        ]);

        await _settleProviders(container);
        final selectedIdSubscription = container.listen(
          selectedProviderIdProvider('Alpha'),
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(selectedIdSubscription.close);

        final selectedNotifier = container.read(
          selectedProviderIdProvider('Alpha').notifier,
        );

        expect(selectedNotifier.stateOrNull, internals.ElementId('alpha-1'));

        selectedNotifier.state = internals.ElementId('beta-1');

        container.read(framesProvider.notifier).state = AsyncData(
          _foldedFrames([
            Frame.test(
              index: 0,
              events: [
                _addEvent(
                  elementId: 'alpha-1',
                  originId: 'origin-alpha',
                  originLabel: 'Alpha',
                ),
                _addEvent(
                  elementId: 'beta-1',
                  originId: 'origin-beta',
                  originLabel: 'Beta',
                ),
              ],
            ),
            Frame.test(
              index: 1,
              events: [
                _updateEvent(
                  elementId: 'alpha-1',
                  originId: 'origin-alpha',
                  originLabel: 'Alpha',
                ),
                _addEvent(
                  elementId: 'alpha-2',
                  originId: 'origin-alpha',
                  originLabel: 'Alpha',
                ),
              ],
            ),
          ]),
        );
        await pumpEventQueue();

        expect(selectedNotifier.stateOrNull, internals.ElementId('alpha-1'));
      },
    );

    test(
      'selectedProviderProvider returns the currently selected filtered element',
      () async {
        final container = _createContainer([
          framesProvider.overrideWithBuild(
            (ref, self) => _foldedFrames([
              Frame.test(
                index: 0,
                events: [
                  _addEvent(
                    elementId: 'alpha-1',
                    originId: 'origin-alpha',
                    originLabel: 'Alpha',
                    arg: 'first value',
                  ),
                ],
              ),
              Frame.test(
                index: 1,
                events: [
                  _addEvent(
                    elementId: 'alpha-2',
                    originId: 'origin-alpha',
                    originLabel: 'Alpha',
                    arg: 'needle value',
                  ),
                ],
              ),
            ]),
          ),
        ]);

        await _settleProviders(container);
        final selectedIdSubscription = container.listen(
          selectedProviderIdProvider('needle'),
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(selectedIdSubscription.close);
        await pumpEventQueue();

        final selected = container.read(selectedProviderProvider('needle'));

        expect(selected, isNotNull);
        expect(
          selected!.element.provider.elementId,
          internals.ElementId('alpha-2'),
        );
        expect(selected.isSelected(internals.ElementId('alpha-2')), isTrue);
      },
    );

    test(
      'filteredProvidersProvider discovers origins from snapshot update events',
      () async {
        final container = _createContainer([
          framesProvider.overrideWithBuild(
            (ref, self) => _foldedFrames([
              Frame.test(
                index: 0,
                events: [
                  _updateEvent(
                    elementId: 'ghost-1',
                    originId: 'origin-ghost',
                    originLabel: 'Ghost',
                  ),
                ],
              ),
            ]),
          ),
        ]);

        await _settleProviders(container);

        final origins = container.read(
          filteredProvidersProvider((search: '', frame: FrameId(0))),
        );
        expect(origins.keys, [internals.OriginId('origin-ghost')]);
        expect(
          origins.values.single.elements.single.element.provider.elementId,
          internals.ElementId('ghost-1'),
        );
      },
    );

    test(
      'filteredProvidersProvider uses scoped in ProviderContainer#hash as label match for non-family providers',
      () async {
        final frames = _foldedFrames([
          Frame.test(
            index: 0,
            events: [
              _addEvent(
                elementId: 'todo-1',
                originId: 'origin-todo',
                originLabel: 'Provider<Todo>',
                isFamily: false,
              ),
            ],
          ),
        ]);
        final container = _createContainer([
          framesProvider.overrideWithBuild((ref, self) => frames),
        ]);

        await _settleProviders(container);

        final result = container.read(
          filteredProvidersProvider((
            search: 'scoped at #container-hash-todo-1',
            frame: FrameId(0),
          )),
        );
        final todo = result[internals.OriginId('origin-todo')];

        expect(todo, isNotNull);
        expect(todo!.elements, hasLength(1));
        expect(todo.elements.single.argMatch.didMatch, isTrue);
      },
    );
  });
}
