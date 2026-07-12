SHELL := /bin/bash
ROOT_DIR := $(realpath $(dir $(lastword $(MAKEFILE_LIST)))/..)
BUILD_DIR := $(ROOT_DIR)/build

.PHONY: all chroot clean iso packages stages help

all: packages repo stages iso
	@echo "==> Alinix build complete!"

# ============================================================
# Packages: Build .deb files
# ============================================================
packages:
	@echo ">> Building Alinix packages..."
	@cd $(ROOT_DIR) && ./make-package.sh all

# ============================================================
# Repository: Setup reprepro
# ============================================================
repo:
	@echo ">> Setting up repository..."
	@cd $(ROOT_DIR) && bash build-repo.sh

# ============================================================
# Stages: Build chroot
# ============================================================
stages:
	@echo ">> Running build stages..."
	@cd $(BUILD_DIR) && bash setup.sh all

chroot:
	@cd $(BUILD_DIR) && bash setup.sh --chroot

clean:
	@cd $(BUILD_DIR) && bash setup.sh --clean

iso:
	@cd $(BUILD_DIR) && bash setup.sh --make-iso

help:
	@echo "Alinix Build System"
	@echo ""
	@echo "Targets:"
	@echo "  all       - Build packages, repo, stages, and ISO"
	@echo "  packages  - Build .deb packages only"
	@echo "  repo      - Setup reprepro repository only"
	@echo "  stages    - Run build stages (chroot) only"
	@echo "  chroot    - Enter the chroot interactively"
	@echo "  clean     - Remove chroot"
	@echo "  iso       - Generate ISO from chroot"
	@echo ""
