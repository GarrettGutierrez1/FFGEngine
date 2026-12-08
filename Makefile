ifeq ($(OS),Windows_NT)
	# WINDOWS
    GENERATOR := "Unix Makefiles"
	EXE       := .exe
	OPEN      := start
else
	# NON-WINDOWS
	GENERATOR := "Unix Makefiles"
	EXE       :=
	UNAME_S := $(shell uname -s)
    ifeq ($(UNAME_S),Darwin)
		# MACOS
		OPEN := open
    else
		# NON-WINDOWS, NON-MACOS
        OPEN := xdg-open
	endif
endif

HELLO_WORLD_TARGET_NAME  := hello_world
           
BUILD_DIR    := build
DOCS_DIR     := docs
HEADER_DIR   := include
EXAMPLES_DIR := examples
SOURCE_DIR   := src

CMAKE_DEFINES := -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DCMAKE_EXPORT_COMPILE_COMMANDS=ON

HEADER_FILES  := $(shell find $(HEADER_DIR) -type f \( -iname '*.hpp' -o -iname '*.h' \))
SOURCE_FILES  := $(shell find $(SOURCE_DIR) -type f \( -iname '*.cpp' -o -iname '*.c' \))

HELLO_WORLD_TARGET       := $(BUILD_DIR)/$(HELLO_WORLD_TARGET_NAME)$(EXE)
COMPILE_COMMANDS_TARGET  := $(BUILD_DIR)/compile_commands.json
DOCS_TARGET              := $(DOCS_DIR)/html/index.html
TODO_TARGET              := $(DOCS_DIR)/html/todo.html

.PHONY: all
.PHONY: generate
.PHONY: build
.PHONY: install
.PHONY: uninstall
.PHONY: list
.PHONY: docs
.PHONY: docs-read
.PHONY: docs-todo
.PHONY: clang-tidy
.PHONY: clang-format
.PHONY: checks
.PHONY: run
.PHONY: clean
.PHONY: help

all: generate build

generate:
	cmake -B $(BUILD_DIR) $(CMAKE_DEFINES)

build:
	cmake --build $(BUILD_DIR) -- --no-print-directory

install:
	cmake --install $(BUILD_DIR)

uninstall:
	tr -d '\r' < $(BUILD_DIR)/install_manifest.txt | tr '\n' '\0' | xargs -0 rm -vf

list:
	cmake -LH $(BUILD_DIR)

docs:
	doxygen

docs-read: docs
	$(OPEN) $(DOCS_TARGET)

docs-todo: docs
	$(OPEN) $(TODO_TARGET)

clang-tidy: $(COMPILE_COMMANDS_TARGET)
	clang-tidy -p $(BUILD_DIR)/ --quiet --warnings-as-errors='*' $(SOURCE_FILES) $(EXAMPLE_FILES)

clang-format:
	clang-format --dry-run --Werror $(HEADER_FILES) $(SOURCE_FILES) $(EXAMPLE_FILES)

checks: clang-tidy clang-format docs

run: $(HELLO_WORLD_TARGET)
	./$(HELLO_WORLD_TARGET)

clean:
	rm -rf $(BUILD_DIR) $(DOCS_DIR)

help:
	@echo "    all"
	@echo "    generate"
	@echo "    build"
	@echo "    docs"
	@echo "    docs-read"
	@echo "    docs-todo"
	@echo "    clang-tidy"
	@echo "    clang-format"
	@echo "    checks"
	@echo "    run"
	@echo "    clean"
