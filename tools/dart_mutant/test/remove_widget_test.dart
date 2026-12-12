import 'dart:convert';

import 'package:dart_mutant/src/io/analysis.dart';
import 'package:dart_mutant/src/typed_mutators.dart';
import 'package:test/test.dart';

import 'support/package_fixture.dart';

/// Enough of Flutter for the analyzer to know what a widget is: `Widget` is
/// declared where Flutter declares it.
const _framework = '''
abstract class Widget {
  const Widget();
}

abstract class BuildContext {}

typedef WidgetBuilder = Widget Function(BuildContext context);

abstract class PreferredSizeWidget implements Widget {}
''';

const _basic = '''
import 'framework.dart';

class Text extends Widget {
  const Text(this.data);
  final String data;
}

class Padding extends Widget {
  const Padding({required this.padding, this.child});
  final double padding;
  final Widget? child;
}

class Column extends Widget {
  const Column({this.children = const []});
  final List<Widget> children;
}

class Builder extends Widget {
  const Builder({required this.builder});
  final WidgetBuilder builder;
}

class CustomScrollView extends Widget {
  const CustomScrollView({this.slivers = const []});
  final List<Widget> slivers;
}

class SliverPadding extends Widget {
  const SliverPadding({this.sliver});
  final Widget? sliver;
}

class PreferredSize extends Widget implements PreferredSizeWidget {
  const PreferredSize({required this.child});
  final Widget child;
}

class AppBarSlot extends Widget {
  const AppBarSlot({required this.child});
  final PreferredSizeWidget child;
}
''';

void main() {
  late PackageFixture package;
  late PackageAnalysis analysis;

  setUpAll(() {
    package = PackageFixture()
      ..write('flutter/pubspec.yaml', 'name: flutter\n')
      ..write('flutter/lib/src/widgets/framework.dart', _framework)
      ..write('flutter/lib/src/widgets/basic.dart', _basic)
      ..write(
        'flutter/lib/widgets.dart',
        "export 'src/widgets/basic.dart';\n"
            "export 'src/widgets/framework.dart';\n",
      )
      ..write(
        '.dart_tool/package_config.json',
        jsonEncode({
          'configVersion': 2,
          'packages': [
            {
              'name': 'fixture',
              'rootUri': '../',
              'packageUri': 'lib/',
              'languageVersion': '3.11',
            },
            {
              'name': 'flutter',
              'rootUri': '../flutter/',
              'packageUri': 'lib/',
              'languageVersion': '3.11',
            },
          ],
        }),
      );
    analysis = PackageAnalysis.open(package.path);
  });

  tearDownAll(() async {
    await analysis.dispose();
    package.delete();
  });

  /// `original → replacement` of the `RemoveWidget` mutants of [body], in
  /// the order of the source. A mutant that does not compile ends in ` !!`.
  Future<List<String>> removed(String body, {bool collapse = true}) async {
    final source = "import 'package:flutter/widgets.dart';\n\n$body";
    package.write('lib/a.dart', source);
    final mutants = await analysis.typedMutantsOf('lib/a.dart', source);
    final lines = <String>[];
    for (final mutant in mutants) {
      if (mutant.mutator != removeWidget) {
        continue;
      }
      final error = await analysis.compileErrorOf(
        'lib/a.dart',
        mutant.applyTo(source),
      );
      String text(String s) => collapse ? s.replaceAll(RegExp(r'\s+'), ' ') : s;
      lines.add(
        '${text(source.substring(mutant.offset, mutant.end))} → '
        '${text(mutant.replacement)}'
        '${error == null ? '' : ' !!'}',
      );
    }
    await analysis.release('lib/a.dart');
    return lines;
  }

  test('a widget with a child becomes the child', () async {
    expect(
      await removed("Widget f() => Padding(padding: 1, child: Text('a'));"),
      ["Padding(padding: 1, child: Text('a')) → Text('a')"],
    );
  });

  test('a widget with one child in its children becomes that child', () async {
    expect(await removed("Widget f() => Column(children: [Text('a')]);"), [
      "Column(children: [Text('a')]) → Text('a')",
      "Text('a') → ",
    ]);
  });

  test(
    'a widget with more children is replaced by them only in a list',
    () async {
      expect(
        await removed('''
Widget f() => Column(children: [Column(children: [Text('a'), Text('b')])]);
Widget g() => Column(children: [Text('a'), Text('b')]);
'''),
        [
          "Column(children: [Column(children: [Text('a'), Text('b')])]) → "
              "Column(children: [Text('a'), Text('b')])",
          "Column(children: [Text('a'), Text('b')]) → Text('a'), Text('b')",
          "Text('a'),  → ",
          ", Text('b') → ",
          // Not for the Column of g: its children have no list to go to.
          "Text('a'),  → ",
          ", Text('b') → ",
        ],
      );
    },
  );

  test(
    'empty children, and a widget that is not in a list, are left alone',
    () async {
      expect(
        await removed('''
Widget f() => Column(children: []);
Widget g() => Text('a');
'''),
        isEmpty,
      );
    },
  );

  test(
    'a builder that does not use its context becomes what it returns',
    () async {
      expect(
        await removed('''
Widget f() => Builder(builder: (context) => Text('a'));
Widget g() => Builder(builder: (context) {
  return Text('b');
});
Widget h(Widget Function(BuildContext) build) =>
    Builder(builder: (context) => build(context));
Widget i() => Builder(builder: (context) {
  final text = Text('c');
  return text;
});
'''),
        [
          "Builder(builder: (context) => Text('a')) → Text('a')",
          "Builder(builder: (context) { return Text('b'); }) → Text('b')",
        ],
      );
    },
  );

  test('slivers and sliver', () async {
    expect(
      await removed('''
Widget f() => CustomScrollView(slivers: [SliverPadding(sliver: Text('a'))]);
'''),
      [
        "CustomScrollView(slivers: [SliverPadding(sliver: Text('a'))]) → "
            "SliverPadding(sliver: Text('a'))",
        "SliverPadding(sliver: Text('a')) → Text('a')",
      ],
    );
  });

  test('a mutant whose child does not have the type that is expected does '
      'not compile', () async {
    expect(
      await removed('''
Widget f() => AppBarSlot(child: PreferredSize(child: Text('a')));
'''),
      [
        "AppBarSlot(child: PreferredSize(child: Text('a'))) → "
            "PreferredSize(child: Text('a'))",
        "PreferredSize(child: Text('a')) → Text('a') !!",
      ],
    );
  });

  test('a class named Widget that is not the one of Flutter', () async {
    expect(
      await removed('''
class Widget {}
class Padding extends Widget {
  Padding({this.child});
  final Widget? child;
}
Widget f() => Padding(child: Padding());
'''),
      isEmpty,
    );
  });

  test('the child keeps its indentation relative to the widget it replaces, '
      'except inside a string', () async {
    expect(
      await removed('''
Widget f() {
  return Padding(
    padding: 1,
    child: Column(
      children: [
        Text(\'\'\'
    kept\'\'\'),
      ],
    ),
  );
}
''', collapse: false),
      contains(
        'Padding(\n'
        '    padding: 1,\n'
        '    child: Column(\n'
        '      children: [\n'
        "        Text('''\n"
        "    kept'''),\n"
        '      ],\n'
        '    ),\n'
        '  ) → Column(\n'
        '    children: [\n'
        "      Text('''\n"
        "    kept'''),\n"
        '    ],\n'
        '  )',
      ),
    );
  });
}
