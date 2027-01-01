PREFIX ?= /usr/local
BINDIR  = $(PREFIX)/bin

.PHONY: install uninstall

install:
	install -Dm755 ped $(DESTDIR)$(BINDIR)/ped

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/ped