.PHONY: help install build run preview lint update-packages upgrade-package-ranges bump-patch bump-minor codex-commit clean

# Default target
help:
	@printf "Bins - Makefile targets\n"
	@printf "\n"
	@printf "  Dev server: http://$(HOST):$(PORT)\n"
	@printf "\n"
	@printf "  \033[1;94m%s\033[0m\n" "Application"
	@printf "    %-31s %s\n" "install" "Install npm dependencies from package-lock.json"
	@printf "    %-31s %s\n" "run" "Run the Vite development server"
	@printf "    %-31s %s\n" "build" "Build the production bundle"
	@printf "    %-31s %s\n" "preview" "Preview the production bundle"
	@printf "    %-31s %s\n" "lint" "Run ESLint"
	@printf "    %-31s %s\n" "update-packages" "Update npm dependencies within package.json ranges"
	@printf "    %-31s %s\n" "upgrade-package-ranges" "Update package.json ranges to latest versions"
	@printf "    %-31s %s\n" "clean" "Remove build artifacts"
	@printf "\n"
	@printf "  \033[1;94m%s\033[0m\n" "Versioning"
	@printf "    %-31s %s\n" "bump-patch" "Auto-increment package patch version"
	@printf "    %-31s %s\n" "bump-minor" "Auto-increment package minor version"
	@printf "\n"
	@printf "  \033[1;94m%s\033[0m\n" "Repository"
	@printf "    %-31s %s\n" "codex-commit" "Bump version if needed, stage, commit with Codex, and optionally push"
	@printf "\n"

HOST ?= localhost
PORT ?= 5173
PREVIEW_PORT ?= 4173

node_modules/.package-lock.json: package.json package-lock.json
	npm ci --legacy-peer-deps
	@test -f node_modules/.package-lock.json || touch node_modules/.package-lock.json

install: node_modules/.package-lock.json

# Run Vite development server
run: install
	npm run dev -- --host $(HOST) --port $(PORT)

# Build production bundle
build: install
	npm run build

# Preview production bundle
preview: build
	npm run preview -- --host $(HOST) --port $(PREVIEW_PORT)

# Run ESLint
lint: install
	npm run lint

# Update npm dependencies within the ranges declared in package.json
update-packages:
	npm update --legacy-peer-deps

# Update package.json dependency ranges to latest versions. This may require manual peer dependency fixes.
upgrade-package-ranges:
	npx npm-check-updates@latest -u
	npm install --legacy-peer-deps

# Auto-bump package patch version, e.g. 0.0.2 -> 0.0.3
bump-patch:
	node utilities/bump-package-version.mjs patch

# Auto-bump package minor version, e.g. 0.0.2 -> 0.1.0
bump-minor:
	node utilities/bump-package-version.mjs minor

# Stage all changes, ask Codex for a commit message, commit, and optionally push.
codex-commit:
	utilities/codex-commit.sh

# Clean build artifacts
clean:
	rm -rf dist
