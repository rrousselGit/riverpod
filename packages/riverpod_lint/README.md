<p align="center">
<a href="https://github.com/rrousselGit/riverpod/actions"><img src="https://github.com/rrousselGit/riverpod/workflows/Build/badge.svg" alt="Build Status"></a>
<a href="https://codecov.io/gh/rrousselgit/riverpod"><img src="https://codecov.io/gh/rrousselgit/riverpod/branch/master/graph/badge.svg" alt="codecov"></a>
<a href="https://github.com/rrousselgit/riverpod"><img src="https://img.shields.io/github/stars/rrousselgit/riverpod.svg?style=flat&logo=github&colorB=deeppink&label=stars" alt="Star on Github"></a>
<a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/license-MIT-purple.svg" alt="License: MIT"></a>
<a href="https://discord.gg/GSt793j6eT"><img src="https://img.shields.io/discord/765557403865186374.svg?logo=discord&color=blue" alt="Discord"></a>

<p align="center">
<a href="https://www.netlify.com">
  <img src="https://www.netlify.com/img/global/badges/netlify-color-accent.svg" alt="Deploys by Netlify" />
</a>
</p>

<p align="center">
<img src="https://github.com/rrousselGit/riverpod/blob/master/resources/icon/Facebook%20Cover%20A.png?raw=true" width="100%" alt="Riverpod" />
</p>

</p>

---

Riverpod_lint is a developer tool for users of Riverpod, designed to help stop common
issues and simplify repetitive tasks.

Riverpod_lint adds various warnings with quick fixes and refactoring options, such as:

- Warn if `runApp` does not include a `ProviderScope` at its root
- Warn if provider parameters do not respect [the rules of `family`](https://riverpod.dev/docs/concepts2/family)
- Refactor a widget to a ConsumerWidget/ConsumerStatefulWidget
- ...

![Convert to ConsumerStatefulWidget sample](https://raw.githubusercontent.com/rrousselGit/riverpod/master/packages/riverpod_lint/resources/convert_to_stateful_consumer.gif)

## Table of content

- [Table of content](#table-of-content)
- [Installing riverpod\_lint](#installing-riverpod_lint)
- [Running riverpod\_lint in the terminal/CI](#running-riverpod_lint-in-the-terminalci)
- [All the lints](#all-the-lints)
  - [missing\_provider\_scope](#missing_provider_scope)
  - [provider\_dependencies (riverpod\_generator only)](#provider_dependencies-riverpod_generator-only)
  - [scoped\_providers\_should\_specify\_dependencies (generator only)](#scoped_providers_should_specify_dependencies-generator-only)
  - [avoid\_build\_context\_in\_providers (riverpod\_generator only)](#avoid_build_context_in_providers-riverpod_generator-only)
  - [provider\_parameters](#provider_parameters)
  - [avoid\_public\_notifier\_properties](#avoid_public_notifier_properties)
  - [unsupported\_provider\_value (riverpod\_generator only)](#unsupported_provider_value-riverpod_generator-only)
  - [functional\_ref (riverpod\_generator only)](#functional_ref-riverpod_generator-only)
  - [notifier\_extends (riverpod\_generator only)](#notifier_extends-riverpod_generator-only)
  - [avoid\_ref\_inside\_state\_dispose](#avoid_ref_inside_state_dispose)
  - [only\_use\_keep\_alive\_inside\_keep\_alive (riverpod\_generator only)](#only_use_keep_alive_inside_keep_alive-riverpod_generator-only)
  - [prefer\_keep\_alive\_annotation (riverpod\_generator only)](#prefer_keep_alive_annotation-riverpod_generator-only)
  - [notifier\_build (riverpod\_generator only)](#notifier_build-riverpod_generator-only)
  - [riverpod\_syntax\_error (riverpod\_generator only)](#riverpod_syntax_error-riverpod_generator-only)
  - [async\_value\_nullable\_pattern](#async_value_nullable_pattern)
  - [protected\_notifier\_properties](#protected_notifier_properties)
  - [avoid\_ref\_read\_future](#avoid_ref_read_future)
- [All assists](#all-assists)
  - [Wrap widgets with a `Consumer`](#wrap-widgets-with-a-consumer)
  - [Wrap widgets with a `ProviderScope`](#wrap-widgets-with-a-providerscope)
  - [Convert widget to `ConsumerWidget`](#convert-widget-to-consumerwidget)
  - [Convert widget to `ConsumerStatefulWidget`](#convert-widget-to-consumerstatefulwidget)
  - [Convert functional `@riverpod` to class variant](#convert-functional-riverpod-to-class-variant)
  - [Convert class `@riverpod` to functional variant](#convert-class-riverpod-to-functional-variant)

## Installing riverpod_lint

Riverpod_lint is implemented using [analysis_server_plugin]. As such, it is installed through `analysis_options.yaml`

Long story short, create an `analysis_options.yaml` next to your `pubspec.yaml` and add:

```yaml
plugins:
  riverpod_lint: <version number>
```

## Running riverpod_lint in the terminal/CI

Once `riverpod_lint` is installed, `dart analyze` will show warnings
from the lint rules created by riverpod_lint.

Since your project should already have `riverpod_lint` installed
(cf [installing riverpod_lint](#installing-riverpod_lint)), then you should be
able to run:

```sh
dart analyze
```

## All the lints

<!-- Examples can assume:
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Stand-ins for the providers that riverpod_generator would generate.
final rootProvider = Provider<int>((ref) => 0);
final scopedProvider = Provider<int>(dependencies: const [], (ref) => 0);
final dependencyProvider = Provider<int>((ref) => 0);

final myProvider = Provider.family<int, Object?>((ref, parameter) => 0);

class ClassThatOverridesEqual {
  @override
  bool operator ==(Object other) => other is ClassThatOverridesEqual;

  @override
  int get hashCode => 0;
}

class ClassWithNoCustomEqual {}

Object? variable;

class MyService {
  void doSomething() {}
}

final provider = Provider<MyService>((ref) => MyService());

class MyWidget extends ConsumerStatefulWidget {
  @override
  ConsumerState<MyWidget> createState() => throw UnimplementedError();
}

Future<int> fetch() async => 0;

late WidgetRef ref;
late AsyncValue<int?> asyncValue;
-->

### missing_provider_scope

Flutter applications using Riverpod should have a ProviderScope widget at the top
of the widget tree.

**Good**:

```dart no-analyze
void main() {
  runApp(ProviderScope(child: MyApp()));
}
```

**Bad**:

```dart no-analyze
void main() {
  runApp(MyApp());
}
```

### provider_dependencies (riverpod_generator only)

If a provider depends on providers which specify `dependencies`, they should
specify `dependencies` and include all the scoped providers.

This lint only works for providers using the `@riverpod` annotation.

Consider the following providers:

```dart
// A non-scoped provider
@riverpod
int root(Ref ref) => 0;

// A possibly scoped provider
@Riverpod(dependencies: [])
int scoped(Ref ref) => 0;
```

**Good**:

```dart no-analyze
// No dependencies used, no need to specify "dependencies"
@riverpod
int example(Ref ref) => 0;

// We can specify an empty "dependencies" list if we wish to.
// This marks the provider as "scoped".
@Riverpod(dependencies: [])
int example(Ref ref) => 0;

@riverpod
void example(Ref ref) {
  // rootProvider is not scoped, no need to specify it as "dependencies"
  ref.watch(rootProvider);
}

@Riverpod(dependencies: [scoped])
void example(Ref ref) {
  // scopedProvider is scoped and as such specifying "dependencies" is required.
  ref.watch(scopedProvider);
}

// For non-provider objects that use scoped providers, we can use `@Dependencies`
// for similar purposes.
@Dependencies([scoped])
class BookView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedBookID = ref.watch(scopedProvider);
    return Text(selectedBookID.toString());
  }
}

// Alternatively, widgets specifically can opt to override scoped providers
// using `ProviderScope`:
ProviderScope(
  overrides: [
    scopedProvider.overrideWithValue(42),
  ],
  // Even though BookView uses "scopedProvider", the linter won't complain
  // as we override the provider.
  child: BookView(),
)
```

**Bad**:

```dart no-analyze
// scopedProvider isn't used and should therefore not be listed
@Riverpod(dependencies: [scoped])
int example(Ref ref) => 0;

@Riverpod(dependencies: [])
void example(Ref ref) {
  // scopedProvider is used but not present in the list of dependencies
  ref.watch(scopedProvider);
}

@Riverpod(dependencies: [root])
void example(Ref ref) {
  // rootProvider is not a scoped provider. As such it shouldn't be listed in "dependencies"
  ref.watch(rootProvider);
}

class BookView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // If a function/class uses a scoped provider, they must specify `@Dependencies`
    final selectedBookID = ref.watch(scopedProvider);
    return Text(selectedBookID.toString());
  }
}
```

### scoped_providers_should_specify_dependencies (generator only)

Providers that do not specify "dependencies" shouldn't be overridden in a
`ProviderScope`/`ProviderContainer` that is possibly not at the root of the tree.

Consider the following providers:

```dart
@Riverpod(dependencies: [])
int scoped(Ref ref) => 0;

@riverpod
int root(Ref ref) => 0;
```

(Providers defined without `riverpod_generator` are not supported)

**Good**

```dart
void main() {
  runApp(
    ProviderScope(
      // This is the main ProviderScope. All providers can be overridden there
      overrides: [
        rootProvider.overrideWith((ref) => 42),
        scopedProvider.overrideWith((ref) => 42),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      // This ProviderScope is not the root one, so only providers with "dependencies"
      // can be specified.
      overrides: [
        scopedProvider.overrideWith((ref) => 42),
      ],
      child: Container(),
    );
  }
}
```

**Bad**:

```dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ProviderScope(
        // This ProviderScope is not the root one, so only providers with "dependencies"
      // can be specified.
      overrides: [
        // rootProvider does not specify "dependencies" and therefore should not
        // be overridden here.
        rootProvider.overrideWith((ref) => 42),
      ],
      child: Container(),
    );
  }
}
```

### avoid_build_context_in_providers (riverpod_generator only)

Providers should not interact with `BuildContext`.

**Good**:

```dart no-analyze
@riverpod
int fn(Ref ref) => 0;

@riverpod
class MyNotifier extends _$MyNotifier {
  int build() => 0;

  void event() {}
}
```

**Bad**:

```dart no-analyze
// Providers should not receive a BuildContext as a parameter.
@riverpod
int fn(Ref ref, BuildContext context) => 0;

@riverpod
class MyNotifier extends _$MyNotifier {
  int build() => 0;

  // Notifiers should not have methods that receive a BuildContext as a parameter.
  void event(BuildContext context) {}
}
```

### provider_parameters

Providers' parameters should have a consistent ==. Meaning either the values should be cached, or the parameters should override ==.

**Good**:

```dart
// Parameters may override ==
ref.watch(myProvider(ClassThatOverridesEqual()));

// Constant objects are canonicalized and therefore have a consistent ==
ref.watch(myProvider(const Object()));
ref.watch(myProvider(const [42]));

// Passing a variable disable the lint, as the variable may be cached.
ref.watch(myProvider(variable));
```

**Bad**:

```dart
// New instances passed as provider parameter must override ==
ref.watch(myProvider(ClassWithNoCustomEqual()));
// List/map/set literals do not have a custom ==
ref.watch(myProvider([42]));
```

### avoid_public_notifier_properties

The `Notifier`/`AsyncNotifier` classes should not have a public state outside
of the `state` property.

The reasoning is that all "state" should be accessed through the `.state` property.
There should never be a case where you do `ref.watch(someProvider.notifier).someState`.
Instead, you should do `ref.watch(provider).someState`.

**Bad**:

```dart no-analyze
@riverpod
class GeneratedNotifier extends _$GeneratedNotifier {
  // Notifiers should not have public properties/getters
  int b = 0;

  @override
  int build() => 0;
}
```

**Good**:

```dart no-analyze
class Model {
  Model(this.a, this.b);
  final int a;
  final int b;
}

// Notifiers using the code-generator
@riverpod
class MyNotifier extends _$MyNotifier {
  // No public getters/fields, this is fine. Instead
  // Everything is available in the `state` object.
  @override
  Model build() => Model(0, 0);
}
```

```dart no-analyze
@riverpod
class MyNotifier extends _$MyNotifier {
  // Alternatively, notifiers are allowed to have properties/getters if they
  // are either private or annotated such that using inside widgets would
  // trigger a warning.
  int _internal = 0;
  @protected
  int publicButProtected = 0;
  @visibleForTesting
  int testOnly = 0;

  @override
  Something build() {...}
}
```

### unsupported_provider_value (riverpod_generator only)

The riverpod_generator package does not support `StateNotifier`/`ChangeNotifier` and
manually creating a `Notifier`/`AsyncNotifier`.

This lint warns against unsupported value types.

**Note**:

In some cases, you may voluntarily want to return a `ChangeNotifier` & co, even though
riverpod_generator will neither listen nor disposes of the value.  
In that scenario, you may explicitly wrap the value in `Raw`:

**Good**:

```dart no-analyze
@riverpod
int integer(Ref ref) => 0;

@riverpod
class IntegerNotifier extends _$IntegerNotifier {
  @override
  int build() => 0;
}

// By using "Raw", we can explicitly return a ChangeNotifier in a provider
// without triggering `unsupported_provider_value`.
@riverpod
Raw<GoRouter> myRouter(Ref ref) {
  final router = GoRouter(...);
  // Riverpod won't dispose the ChangeNotifier for you in this case. Don't forget
  // to do it on your own!
  ref.onDispose(router.dispose);
  return router;
}
```

**Bad**:

```dart
// KO: riverpod_generator does not support creating StateNotifier/ChangeNotifiers/...
// Instead annotate a class with @riverpod.
@riverpod
MyStateNotifier stateNotifier(Ref ref) => MyStateNotifier();

class MyStateNotifier extends StateNotifier<int> {
  MyStateNotifier(): super(0);
}
```

### functional_ref (riverpod_generator only)

Functional providers must receive a ref matching the provider name as their first positional parameter.

**Good**:

```dart no-analyze
@riverpod
int myProvider(Ref ref) => 0;
```

**Bad**:

```dart no-analyze
// No "ref" parameter found
@riverpod
int myProvider() => 0;

// The ref parameter is not correctly typed (int -> Ref)
@riverpod
int myProvider(int ref) => 0;
```

### notifier_extends (riverpod_generator only)

Classes annotated by `@riverpod` must extend \_$ClassName

**Good**:

```dart no-analyze
@riverpod
class Example extends _$Example {
  int build() => 0;
}
```

**Bad**:

```dart no-analyze
// No "extends" found
@riverpod
class Example {
  int build() => 0;
}

// An "extends" is present, but is not matching the class name
@riverpod
class Example extends Anything {
  int build() => 0;
}
```

### avoid_ref_inside_state_dispose

Avoid using `Ref` in the dispose method.

**Bad**:

```dart
class _MyWidgetState extends ConsumerState<MyWidget> {
  @override
  void dispose() {
    // Do not use 'ref' in the dispose method
    ref.read(provider).doSomething();
    super.dispose();
  }

  // ...
  @override
  Widget build(BuildContext context) => const Placeholder();
}
```

### only_use_keep_alive_inside_keep_alive (riverpod_generator only)

Warn when a `keepAlive` provider tries to use a non-`keepAlive` provider.

This is discouraged because such relationship would cause the non-`keepAlive` provider
to behave as a `keepAlive`, even though it isn't marked as such.

**Bad**:

```dart
@riverpod
int dependency(Ref ref) => 0;

@Riverpod(keepAlive: true)
int consumer(Ref ref) {
  // `keepAlive` providers should only depend on keepAlive providers.
  ref.watch(dependencyProvider);

  return 0;
}
```

**Good**: Let the consumer be disposed too.

```dart
@riverpod
int dependency(Ref ref) => 0;

@riverpod
int consumer(Ref ref) {
  ref.watch(dependencyProvider);

  return 0;
}
```

**Good**: Mark the dependency as `keepAlive` too. This also changes its lifetime for its other consumers.

```dart
@Riverpod(keepAlive: true)
int dependency(Ref ref) => 0;

@Riverpod(keepAlive: true)
int consumer(Ref ref) {
  ref.watch(dependencyProvider);

  return 0;
}
```

### prefer_keep_alive_annotation (riverpod_generator only)

Warn when the body of a provider starts with `ref.keepAlive()`.

Such a provider is always kept alive, which is what `@Riverpod(keepAlive: true)`
expresses. Using the annotation lets riverpod_lint know that the provider is
never disposed, which enables other lints such as
`only_use_keep_alive_inside_keep_alive`.

The lint only fires when `ref.keepAlive()` is the first statement of the body
and its `KeepAliveLink` is discarded. A `keepAlive` which is conditional, which
happens after an `await`, or whose link is closed later is a deliberate runtime
decision that the annotation cannot express.

**Bad**:

```dart
@riverpod
int fn(Ref ref) {
  // The provider is unconditionally kept alive.
  ref.keepAlive();

  return 0;
}
```

**Good**:

```dart
@Riverpod(keepAlive: true)
int fn(Ref ref) => 0;
```

**Good**:

```dart
@riverpod
Future<int> fn(Ref ref) async {
  final value = await fetch();
  // Only successful results are kept alive.
  ref.keepAlive();

  return value;
}
```

### notifier_build (riverpod_generator only)

Classes annotated by `@riverpod` must have the `build` method.

**Good**:

```dart no-analyze
@riverpod
class Example extends _$Example {

  @override
  int build() => 0;
}
```

**Bad**:

```dart no-analyze
// No "build" method found
@riverpod
class Example extends _$Example {}
```

### riverpod_syntax_error (riverpod_generator only)

A general purpose lint, for when an exception is detected
in `riverpod_generator`. This reports the error in the relevant file.

For example, an error will be shown if a "notifier" is abstract:

**Good**:

```dart no-analyze
@riverpod
class Example extends _$Example {
  @override
  int build() => 0;
}
```

**Bad**:

```dart no-analyze
@riverpod
abstract class Example extends _$Example {
  @override
  int build() => 0;
}
```

### async_value_nullable_pattern

Warn if the pattern `AsyncValue(:final value?)` is used when the data
is possibly nullable.

**Bad**:

```dart
switch (asyncValue) {
  // int? is nullable, therefore ":final value?" should not be used
  case AsyncValue<int?>(:final value?):
     print('data $value');
  default:
  // ...
}
```

**Good**:

```dart
switch (asyncValue) {
  // int is non-nullable, so using ":final value?" is fine.
  case AsyncValue<int>(:final value?):
     print('data $value');
  default:
  // ...
}
```

```dart
switch (asyncValue) {
  // int? is nullable, therefore we use "hasValue: true"
  case AsyncValue<int?>(:final value, hasValue: true):
     print('data $value');
  default:
  // ...
}
```

### protected_notifier_properties

Notifiers should not access the state of other notifiers.

This includes `.state`, `.future`, and `.ref`.

**Bad**:

```dart no-analyze
@riverpod
class A extends _$A {
  @override
  int build() => 0;
}

@riverpod
class B extends _$B {
  @override
  int build() => 0;

  void doSomething() {
    // KO: Reading protected properties
    ref.read(aProvider.notifier).state++;
  }
}
```

**Good**:

```dart no-analyze
@riverpod
class A extends _$A {
  @override
  int build() => 0;

  void increment() {
    state++;
  }
}

@riverpod
class B extends _$B {
  @override
  int build() => 0;

  void doSomething() {
    // Only access what notifiers explicitly enables us to.
    ref.read(aProvider.notifier).increment();
  }
}
```

### avoid_ref_read_future

Avoid `ref.read(provider.future)`, including with a `WidgetRef` or a
`ProviderContainer`. A provider that is only read is paused,
so its future may never complete, such as when the provider fails and retries.
Read it inside a mutation instead, with `tsx.get`, which keeps the provider
alive until the mutation completes.

**Bad**:

```dart
final userProvider = FutureProvider<String>((ref) async => 'John');

Future<void> onPressed(WidgetRef ref) async {
  // If nothing listens to userProvider, this may never complete
  await ref.read(userProvider.future);
}
```

**Good**:

```dart
import 'package:flutter_riverpod/experimental/mutation.dart';

final userProvider = FutureProvider<String>((ref) async => 'John');
final greet = Mutation<void>();

Future<void> onPressed(WidgetRef ref) async {
  await greet.run(ref, (tsx) async {
    final user = await tsx.get(userProvider.future);
    print('Hello $user');
  });
}
```

## All assists

### Wrap widgets with a `Consumer`

![Wrap with Consumer sample](https://raw.githubusercontent.com/rrousselGit/riverpod/master/packages/riverpod_lint/resources/wrap_with_consumer.gif)

### Wrap widgets with a `ProviderScope`

![Wrap with ProviderScope sample](https://raw.githubusercontent.com/rrousselGit/riverpod/master/packages/riverpod_lint/resources/wrap_with_provider_scope.gif)

### Convert widget to `ConsumerWidget`

![Convert to ConsumerWidget sample](https://raw.githubusercontent.com/rrousselGit/riverpod/master/packages/riverpod_lint/resources/convert_to_consumer_widget.gif)

### Convert widget to `ConsumerStatefulWidget`

![Convert to ConsumerStatefulWidget sample](https://raw.githubusercontent.com/rrousselGit/riverpod/master/packages/riverpod_lint/resources/convert_to_stateful_consumer.gif)

### Convert functional `@riverpod` to class variant

![Convert provider to class variant sample](https://raw.githubusercontent.com/rrousselGit/riverpod/master/packages/riverpod_lint/resources/convert_to_class_provider.gif)

### Convert class `@riverpod` to functional variant

![Convert provider to functional variant sample](https://raw.githubusercontent.com/rrousselGit/riverpod/master/packages/riverpod_lint/resources/convert_to_functional_provider.gif)

[analysis_server_plugin]: https://pub.dev/packages/analysis_server_plugin
