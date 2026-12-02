PASDOC := $(HOME)/apps/pasdoc/1_0_4/bin/pasdoc
DIR := html-doc

export BLAISE_TREE ?= 0.16.1
PC := blaise
PFLAGS := --dynamic

ifdef BITASM
PFLAGS += --define BITASM
endif

.PHONY: all doc clean distclean

all: alouette

alouette: alouette.pas $(filter-out alouette.pas,$(wildcard *.pas))
	$(PC) --source $< --output $@ $(PFLAGS)

doc: files.txt $(DIR)
	$(PASDOC) --output=$(DIR) --language=fr.utf8 --staronly --source=$<

$(DIR):
	mkdir -p $@

clean:
	@rm -fv *.o *.s *.ssa

distclean: clean
	@rm -fv alouette
	@rm -rfv $(DIR)
