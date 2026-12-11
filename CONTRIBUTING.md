## Contributing to Riverpod

So you want to contribute? Awesome! Contributions are welcomed.  
Before we get started on setting up the development environment, check out
our [Code of conduct](./CODE_OF_CONDUCT.md).  
You will also want to join our [Discord](https://discord.gg/GSt793j6eT) to chat.  
Feel free to ping @rrousselGit there for questions related to contributing.

With that out of the way, the way to contribute may vary depending on what you
want to contribute to.  
There are a few ways to contribute to the Riverpod ecosystem:

- Documentation work (adding new articles, fixing typos, translations).  
  This is the easiest and recommended way of contributing.
  There is generally a low barrier to entry with such contributions.

- Tooling work.
  You could work on side-tools for Riverpod, such as adding new lint rules
  or working on a migration CLI or devtool, etc...
  This is more technical, but code quality won't matter too much.

- Contributing to Riverpod itself.
  This is the hardest part. Adding new APIs will be generally very difficult,
  as we'll need to have an extensive discussion about that new API first.  
  If you want to contribute to Riverpod itself, it is recommended to work
  on bug fixes instead.

**It is highly encouraged to make an issue before creating your PR**  
This is especially crucial for larger work.  
You do not need to spend a lot of time making that issue. The important is:

- Mention that you want to contribute
- Explain a bit what you want to do.

Making an issue is important to discuss what needs to be done.  
You wouldn't want to spend tens of hours working on something, only to
have your PR rejected because we disagree on the direction taken.
A discussion may slow down the work initially, but it can save you from a lot
of frustration.

## Documentation work

Riverpod's documentation uses [Docusaurus](https://docusaurus.io/fr/docs).  
This framework is responsible for various features of the website. Check out
its documentation, as it may have the answer to your questions.

Documentation is written in "mdx", which is a combination of Markdown and JSX.  
If you are familiar with Markdown, this should be reasonably easy to pick up.
Feel free to look at existing pages to see how they work.

### Installing the website locally

The docs uses [node](https://nodejs.org/fr) and [yarn](https://yarnpkg.com/).  
You will need to install both and run:

```sh
yarn install
```

Then, you can start the documentation locally with:

```sh
yarn dev
```

Finally, head to `localhost:3000`

### Adding new language

Riverpod supports multiple languages.  
To add new languages, it is recommended to follow the [i18n](https://docusaurus.io/docs/i18n/introduction)
documentation of Docusaurus.

The English documentation is hosted in [`/website/docs`](https://github.com/rrousselGit/riverpod/tree/master/website/docs).  
Translations are hosted in [`/website/i18n`](https://github.com/rrousselGit/riverpod/tree/master/website/i18n).

Note that [you can only host one locale at a time](https://tutorial.docusaurus.io/docs/tutorial-extras/translate-your-site#start-your-localized-site) when hosting the website locally with `yarn dev`.

```sh
yarn dev -l ja # When you are checking the Japanese docs locally
```

### Working on packages

`scripts/check.sh` runs every check CI runs (`scripts/check.sh --help` lists
them), so a local pass means a CI pass.

#### Every lib file has a test

Each `lib/` file is tested by the file at the same path in `test/`, suffixed
with `_test`:

```
lib/src/core/provider_container.dart
test/src/core/provider_container_test.dart
```

`scripts/check.sh tested` (part of CI) fails when a `lib/**/x.dart` file has
no `test/**/x_test.dart`. Example packages, generated files and files with only
directives (such as barrel files re-exporting `lib/src`) are exempt, as are the
files listed in `baselines/untested.txt`, which had no test when this check was
added. Do not add to that list; remove an entry once its file has a test.

It also fails when a `lib/**/x.dart` file changes without a change to its
`test/**/x_test.dart`. Changes that only touch comments or whitespace are
exempt, as are generated files and deleted files.

#### Every changed line is covered

`scripts/check.sh test` fails when a changed line of a package's
`lib/` folder is not run by the test of its file, listing the lines: the
`test/**/x_test.dart` of `lib/**/x.dart`, as `scripts/check.sh tested`
requires. A line that only other tests run does not count, as going through
code to test something else does not test it. Codecov reports coverage the
same way. Lines that run no code, such as comments and declarations, are
exempt, as are example packages, generated files, packages tested in a
browser, and the lints and assists of `riverpod_lint`, which the fixtures of
`riverpod_lint_flutter_test` test. Pass
`--no-coverage` to skip collecting coverage, and with it this check. CI does
not run this check (`--no-coverage-check`), as Codecov checks coverage there.

#### Every ignore and TODO links an open issue

`scripts/check.sh issues` (part of CI) fails when an `// ignore` or
`// ignore_for_file` comment does not link, on its line, the GitHub issue that
requires it. It does the same for TODOs, as the analyzer reports them, which
may continue on the next lines when they are indented by one more space:

```dart
// ignore: unused_element, https://github.com/dart-lang/sdk/issues/123
// TODO(https://github.com/rrousselGit/riverpod/issues/123): Support families
```

It also fails once that issue is closed: remove the ignore or do the TODO
then. Generated files, the fixtures of the lint tests and the docs' snippets
are exempt, as are the comments counted in the baselines of
`baselines/issues.yaml`, which predate this check. Do not add to those baselines;
lower an entry once its file has fewer unlinked comments. Locally, checking
that the issues are open needs `GITHUB_TOKEN` or `gh auth login`, and is
skipped otherwise.

#### Links are valid

`scripts/check.sh links` (part of CI) fails when a link of a Markdown or MDX
file, or a URL in a comment of a Dart file, is broken:

- A path must be a file of the repository or, in the docs of the website, one
  of its pages or static files.
- `<Link documentID="concepts2/providers" hash="heading" />` must name a page
  of the website and one of its headings, and `<DartPad id="..." />` a gist.
- A `#fragment` must be a heading of the Markdown file it links.
- A reference link, `[text][label]`, must be defined.
- A URL of `riverpod.dev`, or of a file of this repository on GitHub, is
  checked against your working copy. So it can link what your change adds.
- Any other URL is requested, and fails when its server answers 404 or 410, or
  when its host does not exist. A URL that cannot be verified, as its server
  is down or refuses scripts, is only listed. `scripts/links.sh --offline`
  skips those requests.

Code has no links, so write the URLs that an example makes up in backticks or
in a code block. Generated files and the translations of the docs are exempt,
as is what `baselines/links.yaml` ignores.

#### Code snippets are analyzed

`scripts/check.sh snippets` (part of CI) extracts every `dart` snippet of the
doc comments, and of the Markdown and MDX files, into a Dart file of
`tools/doc_snippets/snippets`. Those files are committed and analyzed like any
other code, so a snippet that no longer compiles fails CI. The n-th snippet of
`packages/riverpod/README.md` is extracted to
`tools/doc_snippets/snippets/packages/riverpod/README_md/snippet_n.dart`. Run
`scripts/snippets.sh` after changing a snippet.

A snippet need not be a whole library:

- It imports the main library of its package, such as
  `package:riverpod/riverpod.dart`. Its own imports work too.
- Statements and expressions are placed in an `async` function.
- It can use what its file declares in an "Examples can assume" comment. In a
  Dart file, that is a `//` comment:

  ```dart no-analyze
  // Examples can assume:
  // import 'dart:async';
  // late Ref ref;
  ```

  In a Markdown file, an HTML comment:

  ```md
  <!-- Examples can assume:
  import 'dart:async';
  late Ref ref;
  -->
  ```

The text after `dart` on the opening fence changes how a snippet is extracted:

- `dart continued`: the snippet follows the code of the one before it, and
  can use its declarations.
- `dart name=counter`: the snippet is extracted to `counter.dart` instead of
  `snippet_n.dart`. Name the snippets that a test of `tools/doc_snippets`
  imports, so that their path does not change with the snippets around them.
- `dart no-analyze`: the snippet is not extracted. Only use it for code that
  is not meant to compile. For an omission, prefer a comment such as
  `/* ... */`, which is valid code.

A file cannot let its snippets assume a name that one of them declares, as
that snippet would declare it twice. Name that snippet instead, and import it
in the "Examples can assume" comment, with `import 'counter.dart';`: the
other snippets of the file then see its declarations.

The files listed under `unchecked` in `baselines/snippets.yaml` are not
extracted. Do not add to that list: every snippet must be valid, or tagged
`dart no-analyze`. Changelogs, tests and translations are never extracted.

### Updating English docs

English docs are the source of truth for Riverpod docs. As such, translations
may get "out of date" for a period of time.  
To make it obvious for users that a translated page may be out of date, Riverpod's
website supports showing a warning banner at the top of the translation pages.

To support in a maintainable way, when editing English docs in a way that requires
translations to be updated, the English's "version number" needs to be bumped.  
**This does not need to be done when fixing typos**

To bump the version number of a page, you should either add or update
a `version: nbr` at the very top of the file.

For example:

```md
---
title: This is an example
version: 2
# ^ This number needs to be incremented.
# Doing so will show an outdated banner on all translations of this page.
---

Some content
```

#### Adding code snippets

Unless agree otherwise, all code snippets inside docs need to be placed in a `.dart` file
and then imported in `.mdx` files.  
This is important to enable static analysis of the code snippets, such that when
a breaking change happens, all associated snippets in the documentation that
need updating will be highlighted.

You can check out the [Getting Started] source for an example on how to do this.

At the same time, if you are working on a branch of the documentation
where the toggles for enabling/disabling code-generation and hooks are supported; then
your code snippets should support those.  
This is done by having a separate `.dart` file for each possible scenario.  
Again, look at the [Getting Started] for an example.

[Getting Started]: https://github.com/rrousselGit/riverpod/blob/master/website/docs/introduction/getting_started.mdx
