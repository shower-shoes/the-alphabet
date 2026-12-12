.DEFAULT_GOAL := open

PREFIX ?= $(HOME)/.global
prefix := $(DESTDIR)$(PREFIX)

LATEXMK ?= latexmk
OPEN ?= xdg-open
ROOT_PDF := $(CURDIR)/the-alphabet.pdf
BOOK_RELEASE ?= $(or $(firstword $(wildcard $(ROOT)/src/thedynamiclinker/logos-demos/bin/book-release ../../thedynamiclinker/logos-demos/bin/book-release)),src/logos-demos/bin/book-release)
PUBLISH_EBOOK ?= 1
EBOOK_SIGN_PICTURES := $(patsubst assets/%.pdf,build/ebook/%.png,$(wildcard assets/early-*.pdf))

.PHONY: open open-pdf pdf build publish ebook

open open-pdf: pdf

pdf: build
	cp -- "$(book)" "$(ROOT_PDF)"
	$(OPEN) "$(ROOT_PDF)"

build:
	$(LATEXMK) -lualatex -halt-on-error -interaction=nonstopmode -outdir=build the-alphabet.tex

book := build/the-alphabet.pdf

src/logos-demos/bin/book-release:
	git clone --depth=1 --branch master https://github.com/logos-demos/logos-demos.git src/logos-demos

publish: build $(BOOK_RELEASE) $(if $(filter-out 0,$(PUBLISH_EBOOK)),ebook)
	"$(BOOK_RELEASE)" vectorize "$(book)" build/publish/the-alphabet.pdf

ebook: $(BOOK_RELEASE) build/ebook/manuscript.tex $(EBOOK_SIGN_PICTURES)
	"$(BOOK_RELEASE)" ebook build/ebook/manuscript.tex build/publish/the-alphabet.epub \
	  --from=latex --resource-path=.:assets:build/ebook \
	  --metadata "title=Don’t Finish the Pyramids" --metadata lang=en

build/ebook/manuscript.tex: format/ebook.tex $(wildcard chapters/*.tex)
	@mkdir -p $(@D)
	{ cat format/ebook.tex; sed -E 's/\\begin\{letter\}\{/\\subsection\{/; s/\\end\{letter\}//; s/(early-[0-9]+)\.pdf/\1.png/g' chapters/*.tex; } > "$@"

build/ebook/%.png: assets/%.pdf
	@mkdir -p $(@D)
	pdftoppm -scale-to 280 -png -singlefile "$<" "$(@:.png=)"

install_book_dir := $(prefix)/share/the-alphabet
install_book := $(install_book_dir)/$(notdir $(book))
install_data := $(prefix)/lib/the-alphabet
data := $(wildcard chapters/*.tex)

.PHONY: install develop clean uninstall
install develop: build
	$(if $(filter develop,$@),install -d "$(install_book_dir)"; ln -sfnT "$(abspath $(book))",install -DT -m 644 "$(book)") "$(install_book)"
	@set -e; for file in $(data); do \
		$(if $(filter develop,$@),install -d "$(install_data)/$$(dirname "$$file")"; ln -sfnT "$(CURDIR)/$$file",install -DT -m 644 "$$file") "$(install_data)/$$file"; \
	done

clean:
	rm -rf -- build

uninstall:
	rm -f -- "$(install_book)"
	@set -e; for file in $(data); do rm -f -- "$(install_data)/$$file"; done
