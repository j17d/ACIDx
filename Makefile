DEST = $(HOME)/.local/bin/
LOCL = ./bin/

.PHONY: install local

local:
	fpm install --prefix .
	cp tools/* "$(LOCL)"

install:
	fpm install
	cp tools/* "$(DEST)"
