DEST = $(HOME)/.local/bin/
LOCL = ./bin/

.PHONY: install local

local:
	fpm install --prefix .
	cp scripts/* "$(LOCL)"

install:
	fpm install
	cp scripts/* "$(DEST)"
