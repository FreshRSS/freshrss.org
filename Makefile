.DEFAULT_GOAL := help

LOCALE=en_GB.utf8

# SERVER_DEST is defined in a `.env` file and follow this format: user@server.url:/path/to/website
-include .env
export SERVER_DEST := $(strip $(SERVER_DEST))

.PHONY: build
build: ## Build the website with Boop! generator
	env LC_ALL=$(LOCALE) boop.py --development

.PHONY: clean
clean: ## Clean site files
	rm -rf ./_site ./_cache

.PHONY: open
open: build  ## Open the built site in a web browser
	xdg-open _site/index.html

.PHONY: build-production
build-production: clean  ## Build the website to be published
	env LC_ALL=$(LOCALE) boop.py
	rm -rf ./_cache

.PHONY: upload
upload:  ## Copy the website already built to the server (rsync)
	@# --delete removes everything else from the destination, so check it and the build first
	@echo "$$SERVER_DEST" | grep -Eqx '[A-Za-z0-9_.@-]+:~?(/[A-Za-z0-9_][A-Za-z0-9_.-]*)+/?' || { echo "SERVER_DEST must be set to the directory of the website (user@server.url:/path/to/website)"; exit 1; }
	@# The canonical link starts with file:/// in a development build
	@grep -qs 'rel="canonical" href="https://' ./_site/index.html || { echo "There is no production build: run make build-production"; exit 1; }
	rsync -P -rvzc --cvs-exclude --delete ./_site/ "$$SERVER_DEST"

.PHONY: publish
publish: build-production  ## Build the website and publish it online
	$(MAKE) upload

.PHONY: tree
tree:  ## Display the structure of the website
	tree -I '_site|_cache' --dirsfirst -CA

.PHONY: help
help:
	@grep -h -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
