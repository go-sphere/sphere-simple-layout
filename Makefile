# ---------- Makefile for Sphere Project ----------
# The targets in scripts/make are the same in every Sphere layout. Targets and
# settings of this project belong here; set a variable above the include lines to
# replace its default.

include scripts/make/common.mk
include scripts/make/build.mk
include scripts/make/codegen.mk
include scripts/make/dev.mk

.PHONY: clean gen/proto gen/all

# ---------- Generate Tools ----------
clean: ## Clean gen code and build files
	rm -rf ./api/*
	rm -rf ./build/*

gen/proto: ## Generate proto files and run protoc plugins
	$(BUF_CLI) generate
	$(BUF_CLI) generate --template buf.binding.yaml

gen/all: clean gen/proto gen/wire fmt ## Generate all code
	$(MAKE) tidy
