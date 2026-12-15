SOURCE_FOLDER := source

SHELL := bash

ASCIIDOC_FILES := book.adoc $(wildcard $(SOURCE_FOLDER)/*.adoc)

EXAMPLES := $(wildcard examples/*/main.go examples/*/main.exs)
FIGURES := $(filter-out figures/stem-%.png,$(wildcard figures/*))
FRONT_COVER := $(wildcard backgrounds/cover.png)
BACK_COVER := $(wildcard backgrounds/back-cover.png)
# Track the directory so removing a cover also triggers a rebuild.
BOOK_INPUTS := $(ASCIIDOC_FILES) $(EXAMPLES) $(FIGURES) $(wildcard backgrounds) $(FRONT_COVER) Makefile

PDF_NAME := book.pdf
PDF_PATH := output/$(PDF_NAME)

EPUB_NAME := book.epub
EPUB_PATH := output/$(EPUB_NAME)

# EXTRA_ASCIIDOC_FLAGS lets callers (e.g. the Nix build) add attributes
# without clobbering the required extensions.
ASCIIDOC_FLAGS := \
  -r asciidoctor-diagram \
  -r asciidoctor-mathematical \
  --failure-level ERROR \
  $(EXTRA_ASCIIDOC_FLAGS)

BOOK_FLAGS := $(ASCIIDOC_FLAGS) $(if $(FRONT_COVER),-a front-cover-image=$(FRONT_COVER))

.PHONY: all guide examples count clean lint epubcheck gemset

all: $(PDF_PATH) $(EPUB_PATH)

$(PDF_PATH): $(BOOK_INPUTS) $(BACK_COVER) | output
	asciidoctor-pdf book.adoc $(BOOK_FLAGS) $(if $(BACK_COVER),-a back-cover-image=$(BACK_COVER)) -o $@

$(EPUB_PATH): $(BOOK_INPUTS) | output
	asciidoctor-epub3 book.adoc $(BOOK_FLAGS) -o $@

guide: | output
	asciidoctor-pdf guide/book.adoc $(ASCIIDOC_FLAGS) -o output/guide.pdf
	asciidoctor-epub3 guide/book.adoc $(ASCIIDOC_FLAGS) -o output/guide.epub
	epubcheck output/guide.epub
	ruby guide/check.rb output/guide.epub

examples: | output
	mkdir -p output/{elixir,go}
	cd output/elixir && elixir ../../examples/mandelbrot/main.exs
	cd output/elixir && elixir ../../examples/sierpinski/main.exs
	cd output/go && go run ../../examples/mandelbrot/main.go
	cd output/go && go run ../../examples/sierpinski/main.go
	cmp output/{elixir,go}/mandelbrot.pgm
	cmp output/{elixir,go}/sierpinski.svg

count:
	@dir="$(SOURCE_FOLDER)"; \
	total=0; \
	while read -r file; do \
		words=$$(wc -w < "$$file"); \
		total=$$((total + words)); \
		printf "%6d %s\n" "$$words" "$$file"; \
	done < <(find "$$dir" -type f -name "*.adoc" | sort); \
	printf "%6d total\n" "$$total"

epubcheck: $(EPUB_PATH)
	epubcheck $(EPUB_PATH)

output:
	mkdir output

# Regenerate gemset.nix (used by the Nix gem environment) from Gemfile.lock.
# bundix reuses hashes already in gemset.nix, so start from scratch.
gemset:
	rm -f gemset.nix
	bundix

clean:
	rm -vrf output

lint:
	vale source/
