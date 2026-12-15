# Letterpress

Write a technical book in AsciiDoc and publish it as **PDF and EPUB** from the same manuscript.
Letterpress is a GitHub template with built-in support for diagrams, LaTeX equations and syntax-highlighted code.

[![Use this template](.github/use-template.svg)](https://github.com/dunyakirkali/letterpress/generate)

**Download the sample book:** [PDF · 30 pages](https://github.com/dunyakirkali/letterpress/releases/download/v0.3.0/book.pdf) · [EPUB](https://github.com/dunyakirkali/letterpress/releases/download/v0.3.0/book.epub) · [v0.3.0 release notes](https://github.com/dunyakirkali/letterpress/releases/tag/v0.3.0)

[![Three pages from the sample PDF: a mountain photograph, a fractal diagram and a Mandelbrot equation with Elixir code](.github/book-preview.jpg)](https://github.com/dunyakirkali/letterpress/releases/download/v0.3.0/book.pdf)

**[Writing Books with Letterpress](guide/book.adoc)** walks you through a field guide, from the first paragraph to a published edition. [Build the manual](#build-the-manual) to see each example next to its source.

## Quick start

1. [Create a repository from this template](https://github.com/dunyakirkali/letterpress/generate).
2. In your copy of [book.adoc](book.adoc), replace the title, author, publisher and copyright.
3. In [source/body.adoc](source/body.adoc), keep only `include::chapter1.adoc[]`.
4. Replace [source/chapter1.adoc](source/chapter1.adoc) with your first chapter. Start with a level-two heading:

   ```asciidoc
   == The first trail

   The path starts at the edge of the forest.
   ```

**Build on GitHub** without installing anything. Commit your edits, then choose
**Actions → Continuous Delivery → Run workflow** in your repository.
When the run finishes, download the `pdf` and `epub` artifacts. Manual runs never publish a release.

**Or build locally** with [Nix](https://nixos.org/download/) and flakes enabled.
From the root of your cloned repository, run:

```bash
nix build
```

Open `result/book.pdf` or `result/book.epub`. Nix only sees files tracked by Git,
so add new chapters and images to Git before building.

## Structure

[book.adoc](book.adoc) assembles the book in three parts:

| File | What to edit |
| --- | --- |
| [source/front_matter.adoc](source/front_matter.adoc) | Colophon, dedication and preface |
| [source/body.adoc](source/body.adoc) | Chapter order |
| [source/back_matter.adoc](source/back_matter.adoc) | Author biography and index |

To add a chapter, create `source/forests.adoc` with a heading such as `== Forests`.
Add this line to `source/body.adoc` where the chapter should appear:

```asciidoc
include::forests.adoc[]
```

For working examples, see [PlantUML and Mermaid diagrams](source/chapter3.adoc),
[LaTeX equations](source/chapter4.adoc) and [code listings](source/chapter5.adoc).

### Images and covers

Put illustrations in [figures/](figures/) and refer to them by filename, for example
`image::mountains.jpg[Mountains]`. Both covers are optional:

- `backgrounds/cover.png` — front cover for PDF and EPUB
- `backgrounds/back-cover.png` — back cover for PDF only

Rebuild after adding, replacing or removing a cover. No edits to `book.adoc` are needed.

## Publish on GitHub

To publish, push a new tag in the form `vMAJOR.MINOR.PATCH` (for example,
`v1.2.3`) on the commit you want to release. Continuous Delivery builds the
tagged book and runs EPUBCheck. If both succeed, it creates a GitHub Release
with generated notes, `book.pdf` and `book.epub`. Branch pushes and prerelease
tags such as `v1.2.3-rc.1` don't publish.

## Development environment

The [Nix flake](flake.nix) pins Asciidoctor, the diagram and math renderers,
Vale and EPUBCheck. To use the same tools as CI, run:

```bash
nix develop
```

If you use [direnv](https://direnv.net/), review [.envrc](.envrc) and run
`direnv allow` to load the shell automatically. The included
[Dev Container](.devcontainer/devcontainer.json) also provides Nix.

## Commands

Run these commands in the dev shell. Unlike `nix build`, Make writes to `output/`.

| Command | Result |
| --- | --- |
| `make` | Build both formats |
| `make output/book.pdf` | Build only the PDF |
| `make output/book.epub` | Build only the EPUB |
| `make epubcheck` | Build the EPUB if needed and validate it with [EPUBCheck](https://www.w3.org/publishing/epubcheck/) |
| `make count` | Count words per source file, including markup and code in the AsciiDoc files |
| `make lint` | Check prose with [Vale](https://vale.sh/) |
| `make clean` | Remove `output/` |

Vale uses the [bundled styles](.github/styles/) without `vale sync`. Only errors fail the check.
To see warnings too, run `vale --minAlertLevel=warning source/`.

### Build the manual

```bash
nix develop --command make guide
```

Open `output/guide.pdf` or `output/guide.epub`. This command validates the EPUB and
checks the examples without changing your book or using its covers. For an isolated build, run
`nix build .#guide --out-link result-guide`.

1. [Your first book](guide/first-book.adoc)
2. [Organize your manuscript](guide/structure.adoc)
3. [Images, tables and diagrams](guide/illustrations.adoc)
4. [Mathematics and code](guide/math-and-code.adoc)
5. [Style your book](guide/style.adoc)
6. [Publish your book](guide/publish.adoc)

To add a demonstration, put one AsciiDoc fragment in [guide/examples/](guide/examples/).
Include it inside a source block, then include it again outside the block to
render it. See [the diagram example](guide/illustrations.adoc).
Letterpress releases include the manual. Repositories created from the template
publish only their own `book.pdf` and `book.epub`.

### Run the Chapter 5 examples

The book includes the Go and Elixir files in [examples/](examples/) directly.
To run all four programs and compare each pair of drawings byte for byte:

```bash
nix develop .#examples --command make examples
```

The drawings are in `output/go/` and `output/elixir/`. If Go and Elixir are
already installed, run `make examples` directly. Neither is needed to build the book.

### Update gems

After changing `Gemfile` or `Gemfile.lock`, regenerate `gemset.nix` and commit
it with the lockfile. This shell doesn't need the book's gems to build first:

```bash
nix develop .#gemset --command make gemset
```

CI still fails on a stale gemset. For same-repository Dependabot Bundler PRs
that change only `Gemfile.lock`, **Sync Dependabot gemset** takes the file
generated by the failed run, commits it to the PR branch and starts CI again.
It never merges the PR. Review the checks on the new commit. GitHub may
ask for approval for the automatic PR run; the separately dispatched CI run
doesn't need that approval.

For PRs opened before this workflow was added, ask Dependabot to rebase
before retrying. Other dependency changes need the manual command above.

## Contributing

[Open an issue](https://github.com/dunyakirkali/letterpress/issues) or submit a pull request.
For changes to the sample book, run `make lint`, `make` and `make epubcheck` before submitting.

[![CI](https://github.com/dunyakirkali/letterpress/actions/workflows/continuous_integration.yaml/badge.svg)](https://github.com/dunyakirkali/letterpress/actions/workflows/continuous_integration.yaml)
[![CD](https://github.com/dunyakirkali/letterpress/actions/workflows/continuous_delivery.yaml/badge.svg)](https://github.com/dunyakirkali/letterpress/actions/workflows/continuous_delivery.yaml)

[Gutenberg the 💩 out of it!](figures/gutenberg.jpg)
