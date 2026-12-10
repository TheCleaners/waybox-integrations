# waybox-integrations: install and check the integration files.
PREFIX ?= /usr/local
DATADIR ?= $(PREFIX)/share
DEST = $(DESTDIR)$(DATADIR)/waybox/integrations
# Agent integration files: the fallback folder, read only for agents that
# describe themselves nowhere (their own file, once they ship one, wins).
AGENTS_DEST = $(DESTDIR)$(DATADIR)/agents/clients/fallback
CHECKER ?= waybox-check-integration
WBCONF_LUA ?=
PYTHON ?= python3

all:
	@echo "make install [PREFIX=~/.local] | make uninstall | make check [WBCONF_LUA=...]"

install:
	install -d "$(DEST)" "$(AGENTS_DEST)"
	install -m 644 integrations/* "$(DEST)/"
	install -m 644 agents/*.ini "$(AGENTS_DEST)/"

# Only the files this repository installs, by name.
uninstall:
	for f in integrations/*; do rm -f "$(DEST)/$${f##*/}"; done
	for f in agents/*.ini; do rm -f "$(AGENTS_DEST)/$${f##*/}"; done

# Every file as wbconf reads it (--strict); with WBCONF_LUA, its page run
# too, and the page tests. A test exiting 77 is skipped.
check:
	"$(CHECKER)" --strict $(if $(WBCONF_LUA),--runner "$(WBCONF_LUA)") integrations/*.integration
	"$(CHECKER)" --strict agents/*.ini
	@if [ -z "$(WBCONF_LUA)" ]; then echo "page tests skipped: no WBCONF_LUA"; exit 0; fi; \
	for t in tests/*_test.py; do \
		"$(PYTHON)" "$$t" - "$(WBCONF_LUA)" integrations; rc=$$?; \
		if [ $$rc -eq 77 ]; then echo "$$t: skipped"; elif [ $$rc -ne 0 ]; then echo "$$t: FAIL"; exit 1; \
		else echo "$$t: ok"; fi; \
	done

.PHONY: all install uninstall check
