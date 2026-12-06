.DEFAULT_GOAL := open

PREFIX ?= $(HOME)/.global
prefix := $(DESTDIR)$(PREFIX)

LATEXMK ?= latexmk
OPEN ?= xdg-open
ROOT_PDF := $(CURDIR)/the-alphabet.pdf

.PHONY: open open-pdf pdf build

open open-pdf: pdf

pdf: build
	cp -- "$(book)" "$(ROOT_PDF)"
	$(OPEN) "$(ROOT_PDF)"

build:
	$(LATEXMK) -lualatex -halt-on-error -interaction=nonstopmode -outdir=build the-alphabet.tex

book := build/the-alphabet.pdf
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
