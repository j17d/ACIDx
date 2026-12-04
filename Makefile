DEST = $(HOME)/.local/bin/

.PHONY: install

install:
	fpm install
	cp scripts/* "$(DEST)"
