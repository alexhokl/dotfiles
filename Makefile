SHELL := bash

.PHONY: all
all: bin usr dotfiles etc ## Installs the bin and etc directory files and the dotfiles.

.PHONY: bin
bin: ## Installs the bin directory files.
	# add aliases for things in bin
	for file in $(shell find $(CURDIR)/bin -type f -not -name "*-backlight" -not -name ".*.swp"); do \
		f=$$(basename $$file); \
		sudo ln -sf $$file /usr/local/bin/$$f; \
	done

.PHONY: dotfiles
dotfiles: ## Installs the dotfiles.
	# add aliases for dotfiles
	for file in $(shell find $(CURDIR) -mindepth 1 -maxdepth 1 -name ".*" -not -name ".gitignore" -not -name ".git" -not -name "config" -not -name ".github" -not -name ".*.swp" -not -name ".gnupg" -not -name ".claude" -not -name ".DS_Store"); do \
		f=$$(basename $$file); \
		ln -sfn $$file $(HOME)/$$f; \
	done;
	for file in $(shell find $(CURDIR) -maxdepth 1 -name "functions_*"); do \
		f=$$(basename $$file); \
		ln -sfn $$file $(HOME)/.$$f; \
	done;
	gpg --list-keys || true;
	mkdir -p $(HOME)/.gnupg
	for file in $(shell find $(CURDIR)/.gnupg -mindepth 1 -type f); do \
		f=$$(basename $$file); \
		ln -sfn $$file $(HOME)/.gnupg/$$f; \
	done; \
	ln -sfn $(CURDIR)/gitignore $(HOME)/.gitignore;
	# git update-index --skip-worktree $(CURDIR)/.gitconfig;
	mkdir -p $(HOME)/.config $(HOME)/.config/zed $(HOME)/.config/opencode $(HOME)/.claude $(HOME)/.config/agento11y ${HOME}/.config/mddog;
	ln -snf $(CURDIR)/.i3 $(HOME)/.config/sway;
	ln -snf $(CURDIR)/config/kdiff3rc $(HOME)/.config/kdiff3rc;
	ln -snf $(CURDIR)/config/atuin $(HOME)/.config/atuin;
	ln -snf $(CURDIR)/config/ghostty $(HOME)/.config/ghostty;
	ln -snf $(CURDIR)/config/rex $(HOME)/.config/rex;
	ln -snf $(CURDIR)/config/zed/settings.json $(HOME)/.config/zed/settings.json;
	ln -snf $(CURDIR)/config/zed/keymap.json $(HOME)/.config/zed/keymap.json;
	ln -snf $(CURDIR)/config/yamlfmt $(HOME)/.config/yamlfmt;
	ln -snf $(CURDIR)/config/fontconfig $(HOME)/.config/fontconfig;
	ln -snf $(CURDIR)/config/opencode/opencode.json $(HOME)/.config/opencode/opencode.json;
	ln -snf $(CURDIR)/config/claude/settings.json $(HOME)/.claude/settings.json;
	ln -snf $(CURDIR)/config/agento11y/config.env $(HOME)/.config/agento11y/config.env;
	ln -snf $(CURDIR)/config/mddog/config.toml $(HOME)/.config/mddog/config.toml;
	if [[ "$$OSTYPE" == "darwin"* ]]; then \
		mkdir -p "$(HOME)/Library/Application Support"; \
		ln -snf $(CURDIR)/config/weathr "$(HOME)/Library/Application Support/weathr"; \
	else \
		ln -snf $(CURDIR)/config/weathr $(HOME)/.config/weathr; \
	fi;
	# if [[ "$$OSTYPE" == "darwin"* ]]; then \
	# 	ln -snf $(CURDIR)/config/confluence-cli "$(HOME)/Library/Application Support/confluence-cli"; \
	# else \
	# 	ln -snf $(CURDIR)/config/confluence-cli $(HOME)/.config/confluence-cli; \
	# fi;
	mkdir -p $(HOME)/.local/share;
	ln -snf $(CURDIR)/config/bash_completion $(HOME)/.config/bash_completion;
	ln -snf $(CURDIR)/config/bash_completion.d $(HOME)/.config/bash_completion.d;
	ln -snf $(CURDIR)/.fonts $(HOME)/.local/share/fonts;
	ln -snf $(CURDIR)/.bash_profile $(HOME)/.profile;
	if [ ! -e /usr/local/bin/pinentry ]; then \
		if [[ "$$OSTYPE" == "darwin"* ]]; then \
			sudo ln -snf /opt/homebrew/bin/pinentry-mac /usr/local/bin/pinentry; \
		else \
			sudo ln -snf /usr/bin/pinentry-curses /usr/local/bin/pinentry; \
		fi; \
	fi;
	# mkdir -p $(HOME)/Pictures;
	# ln -snf $(CURDIR)/central-park.jpg $(HOME)/Pictures/central-park.jpg;

	# if [[ "$$OSTYPE" != "darwin"* ]]; then \
	# 	xrdb -merge $(HOME)/.Xdefaults || true \
	# 	xrdb -merge $(HOME)/.Xresources || true \
	# 	fc-cache -f -v || true \
	# fi;

# Get the laptop's model number so we can generate xorg specific files.
LAPTOP_XORG_FILE=/etc/X11/xorg.conf.d/10-dell-xps-display.conf

.PHONY: etc
etc: ## Installs the etc directory files.
	sudo mkdir -p /etc/docker/seccomp
	for file in $(shell find $(CURDIR)/etc -type f -not -name ".*.swp"); do \
		f=$$(echo $$file | sed -e 's|$(CURDIR)||'); \
		sudo mkdir -p $$(dirname $$f); \
		sudo ln -f $$file $$f; \
	done
	# systemctl --user daemon-reload || true
	# sudo systemctl daemon-reload
	# sudo systemctl enable systemd-networkd systemd-resolved
	# sudo systemctl start systemd-networkd systemd-resolved
	# sudo ln -snf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
	LAPTOP_MODEL_NUMBER=$$(sudo dmidecode | grep "Product Name: XPS 13" | sed "s/Product Name: XPS 13 //" | xargs echo -n); \
	if [[ "$$LAPTOP_MODEL_NUMBER" == "9300" ]]; then \
		sudo ln -snf "$(CURDIR)/etc/X11/xorg.conf.d/dell-xps-display-9300" "$(LAPTOP_XORG_FILE)"; \
	else \
		sudo ln -snf "$(CURDIR)/etc/X11/xorg.conf.d/dell-xps-display" "$(LAPTOP_XORG_FILE)"; \
	fi

.PHONY: usr
usr: ## Installs the usr directory files.
	for file in $(shell find $(CURDIR)/usr -type f -not -name ".*.swp"); do \
		f=$$(echo $$file | sed -e 's|$(CURDIR)||'); \
		sudo mkdir -p $$(dirname $$f); \
		sudo ln -f $$file $$f; \
	done

.PHONY: test
test: shellcheck ## Runs all the tests on the files in the repository.

# if this session isn't interactive, then we don't want to allocate a
# TTY, which would fail, but if it is interactive, we do want to attach
# so that the user can send e.g. ^C through.
INTERACTIVE := $(shell [ -t 0 ] && echo 1 || echo 0)
ifeq ($(INTERACTIVE), 1)
	DOCKER_FLAGS += -t
endif

.PHONY: shellcheck
shellcheck: ## Runs the shellcheck tests on the scripts.
	docker run --rm -i $(DOCKER_FLAGS) \
		--name df-shellcheck \
		-v $(CURDIR):/usr/src:ro \
		--workdir /usr/src \
		jess/shellcheck ./test.sh

.PHONY: help
help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
