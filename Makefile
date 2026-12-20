NAME  = beamercolorthemenus
SHELL = bash

SRC   = src
BUILD = build

export TEXINPUTS := $(SRC):$(TEXINPUTS)

VERS  = $(shell cd $(BUILD) && ltxfileinfo -v $(NAME).sty | sed -e 's/^v//')
LOCAL = $(shell kpsewhich --var-value TEXMFLOCAL)
UTREE = $(shell kpsewhich --var-value TEXMFHOME)

V ?= 0
ifeq ($(V),1)
    LATEX_MODE := nonstopmode
    LATEXMK_FLAGS :=
else
    LATEX_MODE := batchmode
    LATEXMK_FLAGS := -silent
endif

.PHONY: all clean distclean buildclean inst install version zipper zip

all: $(BUILD)/$(NAME).pdf

$(BUILD):
	mkdir -p $(BUILD)

$(BUILD)/$(NAME).pdf: $(SRC)/$(NAME).dtx .latexmkrc | $(BUILD)
	latexmk -pdf -shell-escape -recorder \
		-interaction=$(LATEX_MODE) \
		-outdir=$(BUILD) \
		$(LATEXMK_FLAGS) $<

clean:
	rm -f $(BUILD)/$(NAME).{aux,fls,glo,gls,hd,idx,ilg,ind,ins,log,out}

distclean: clean
	rm -f $(BUILD)/$(NAME).{pdf,sty}

buildclean:
	rm -rf $(BUILD)

inst: all
	mkdir -p $(UTREE)/{tex,source,doc}/latex/$(NAME)
	cp $(SRC)/$(NAME).dtx $(UTREE)/source/latex/$(NAME)
	cp $(BUILD)/$(NAME).sty $(UTREE)/tex/latex/$(NAME)
	cp $(BUILD)/$(NAME).pdf $(UTREE)/doc/latex/$(NAME)

install: all
	sudo mkdir -p $(LOCAL)/{tex,source,doc}/latex/$(NAME)
	sudo cp $(SRC)/$(NAME).dtx $(LOCAL)/source/latex/$(NAME)
	sudo cp $(BUILD)/$(NAME).sty $(LOCAL)/tex/latex/$(NAME)
	sudo cp $(BUILD)/$(NAME).pdf $(LOCAL)/doc/latex/$(NAME)

version: all
	@echo v$(VERS)

zipper: all clean
	zip -jq $(BUILD)/$(NAME)-$(VERS).zip \
		$(SRC)/$(NAME).dtx \
		$(BUILD)/$(NAME).{pdf,sty} \
		$(BUILD)/README.txt

zip: zipper
