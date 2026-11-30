import 'dart:async';

import 'package:devtools_app_shared/ui.dart' as devtools_shared_ui;
import 'package:devtools_app_shared/ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/src/internals.dart' as internals;
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_devtool_core/riverpod_devtool_core.dart';

import 'frames.dart';
import 'object.dart';
import 'provider_list.dart';
import 'state_inspector/inspector.dart';
import 'terminal.dart';
import 'ui_primitives/icon_button.dart';
import 'ui_primitives/panel.dart';
import 'ui_primitives/search_bar.dart';

class InspectorSettingsButton extends StatelessWidget {
  const InspectorSettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return DevtoolIconButton(
      onPressed: () => showDialog<void>(
        context: context,
        // DevTools wraps the devtool in the Material app of the SDK. Its root
        // navigator has neither our theme nor our localizations.
        useRootNavigator: false,
        builder: (context) => const _InspectorSettingsDialog(),
      ),
      tooltip: 'Inspector settings',
      icon: const Icon(Icons.settings),
    );
  }
}

class _InspectorSettingsDialog extends ConsumerWidget {
  const _InspectorSettingsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(inspectorSettingsProvider);
    final notifier = ref.watch(inspectorSettingsProvider.notifier);

    return AlertDialog(
      title: const Text('Inspector settings'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CheckboxListTile(
                value: settings.showExternalPrivateMembers,
                controlAffinity: .leading,
                contentPadding: .zero,
                onChanged: (value) => notifier.setShowExternalPrivateMembers(
                  value: value ?? false,
                ),
                title: const Text('Show private members from other packages'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class FrameView extends HookConsumerWidget {
  const FrameView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFrameNotifier = ref.watch(selectedFrameIdProvider.notifier);
    final searchController = useTextEditingController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _FramePanel(searchController: searchController)),
        Center(
          child: ValueListenableBuilder(
            valueListenable: searchController,
            builder: (context, search, child) {
              return FrameStepper(
                onSelect: (frame) => selectedFrameNotifier.state = frame,
                selectedFrame: ref.watch(selectedFrameProvider),
                selectedElement: ref.watch(
                  selectedProviderProvider(search.text),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FramePanel extends ConsumerWidget {
  const _FramePanel({super.key, required this.searchController});

  final TextEditingController searchController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFrame = ref.watch(selectedFrameProvider);

    if (selectedFrame != null) {
      return _FrameViewer(searchController: searchController);
    }

    return const Panel(child: Center(child: Text('No frame selected')));
  }
}

class _FrameViewer extends HookConsumerWidget {
  const _FrameViewer({super.key, required this.searchController});

  final TextEditingController searchController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final search = useValueListenable(searchController);
    final originStates = ref.watch(
      filteredProvidersForCurrentFrameProvider(search.text),
    );
    final selected = ref.watch(selectedProviderProvider(search.text));
    final selectedFrame = ref.watch(selectedFrameProvider);
    final frames = ref.watch(filteredFramesProvider).value;
    final selectedNotifier = ref.watch(
      selectedProviderIdProvider(search.text).notifier,
    );

    useEffect(() {
      if (selected?.origin.creationStackTrace case final trace?) {
        Future(() => openTraceInIDE(ref, trace));
      }

      return null;
    }, [selected?.origin.creationStackTrace]);

    return SplitPane(
      axis: Axis.horizontal,
      initialFractions: const [0.3, 0.7],
      minSizes: const [100, 150],
      children: [
        _ProviderPickerPanel(
          searchController: searchController,
          originStates: originStates,
          selectedId: selected?.element.provider.elementId,
          onSelected: (value) {
            selectedNotifier.state = value?.elementId ?? selectedNotifier.state;
          },
        ),

        if (selected case final selected?)
          ProviderViewer(
            element: selected.element,
            isCurrent:
                selectedFrame?.id == frames?.lastOrNull?.id &&
                selected.status != ProviderStatusInFrame.disposed,
          )
        else
          const Panel(child: Text('No provider selected')),
      ],
    );
  }
}

extension DevtoolTheme on ThemeData {
  Color get panelBorderColor => focusColor;
}

class InvalidateProviderButton extends ConsumerWidget {
  const InvalidateProviderButton({
    super.key,
    required this.element,
    this.enabled = true,
  });

  /// The live ProviderElement backing the provider to invalidate.
  final ElementMeta element;

  /// Whether [element] can be invalidated. A provider cannot when it is
  /// disposed, or shown as it was in a past frame.
  final bool enabled;

  Future<void> _invalidate(WidgetRef ref) async {
    final isAlive = Disposable();

    String? errorMessage;
    try {
      // ignore: riverpod_lint/avoid_ref_read_future, https://github.com/rrousselGit/riverpod/issues/5022
      final evalFactory = await ref.read(evalProvider.future);
      await element.invalidate(evalFactory, isAlive: isAlive);
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isAlive.dispose();
    }

    if (errorMessage != null && ref.context.mounted) {
      ScaffoldMessenger.of(ref.context).showSnackBar(
        SnackBar(content: Text('Failed to invalidate: $errorMessage')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DevtoolIconButton(
      onPressed: enabled ? () => _invalidate(ref) : null,
      tooltip: enabled
          ? 'Invalidate provider'
          : 'Only the current state of a provider can be invalidated',
      icon: const Icon(Icons.refresh),
    );
  }
}

const dividerHeight = 16.0;

class ProviderViewer extends StatelessWidget {
  const ProviderViewer({
    super.key,
    required this.element,
    required this.isCurrent,
  });

  final ElementMeta element;

  /// Whether [element] is the provider as it currently is in the application,
  /// as opposed to a past frame or a disposed provider.
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    const terminalMinSize = 60.0;
    const stateMinSize = 50.0;

    final state = (
      minSize: stateMinSize,
      fraction: element.notifier == null ? .8 : .6,
      content: Material(
        child: Column(
          spacing: denseRowSpacing,
          children: [
            devtools_shared_ui.AreaPaneHeader(
              roundedTopBorder: false,
              includeTopBorder: false,
              title: const Text('State'),
              actions: [
                InvalidateProviderButton(element: element, enabled: isCurrent),
                const InspectorSettingsButton(),
              ],
            ),
            Expanded(
              child: Inspector(
                key: ValueKey(element.provider.elementId),
                object: element.state.state,
              ),
            ),
          ],
        ),
      ),
    );

    final notifier = element.notifier.let((notifier) {
      return (
        minSize: stateMinSize,
        fraction: .2,
        heading: PreferredSize(
          preferredSize: const Size(0, 28),
          child: devtools_shared_ui.AreaPaneHeader(
            roundedTopBorder: false,
            // Frames record states, but notifiers are live objects.
            title: Text(isCurrent ? 'Notifier' : 'Notifier (as it is now)'),
          ),
        ),
        content: Material(
          child: Padding(
            padding: const .symmetric(vertical: 8),
            child: Inspector(
              key: ValueKey(element.provider.elementId),
              object: notifier.state,
            ),
          ),
        ),
      );
    });

    final terminal = (
      minSize: terminalMinSize,
      fraction: .2,
      heading: const PreferredSize(
        preferredSize: Size(0, 28),
        child: devtools_shared_ui.AreaPaneHeader(
          roundedTopBorder: false,
          title: Text('Terminal'),
        ),
      ),
      content: Material(
        child: Terminal(
          state: element.state.state,
          notifier: element.notifier?.state,
        ),
      ),
    );

    return Panel(
      child: SplitPane(
        // TODO remove key once devtools_app_shared 0.5.2 is released, with the fix of https://github.com/flutter/devtools/pull/9822
        key: ValueKey(notifier != null),
        axis: .vertical,
        initialFractions: [
          state.fraction,
          ?notifier?.fraction,
          terminal.fraction,
        ],
        minSizes: [state.minSize, ?notifier?.minSize, terminal.minSize],
        splitters: [if (notifier != null) notifier.heading, terminal.heading],
        // Force Material, to avoid issues with overflowing InkWells
        children: <Material>[
          state.content,
          ?notifier?.content,
          terminal.content,
        ],
      ),
    );
  }
}

class _ProviderPickerPanel extends HookConsumerWidget {
  const _ProviderPickerPanel({
    super.key,
    required this.selectedId,
    required this.onSelected,
    required this.originStates,
    required this.searchController,
  });

  final OriginStates originStates;
  final internals.ElementId? selectedId;
  final void Function(ProviderMeta?) onSelected;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Panel(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DevtoolSearchBar(
                hintText: 'Search Providers',
                controller: searchController,
              ),
            ),
            const Divider(),
            Expanded(
              child: ProviderList(
                originStates: originStates,
                showChanges: ref.watch(timeTravelProvider).value ?? false,
                onSelected: onSelected,
                selectedId: selectedId,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
