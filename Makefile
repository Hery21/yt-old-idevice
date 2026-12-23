BUILD := build

CORE_SOURCES := $(wildcard Sources/Core/*.m)
TEST_SOURCES := $(wildcard Tests/*.m)
HEADERS      := $(wildcard Sources/*/*.h Tests/*.h)

WARNINGS := -Wall -Wextra -Werror -Wno-unused-parameter

.PHONY: test clean

# The core is plain Foundation code, so GNUstep can run it on Linux. GNUstep has no ARC here:
# the core sticks to functions returning autoreleased objects, which work with and without it.
GCC_INCLUDE = $(shell gcc -print-file-name=include)

$(BUILD)/tests: $(CORE_SOURCES) $(TEST_SOURCES) $(HEADERS) Makefile
	@mkdir -p $(BUILD)
	clang $(shell gnustep-config --objc-flags | sed 's/-MMD -MP//') $(WARNINGS) \
	  -isystem $(GCC_INCLUDE) -ISources/Core -ITests $(CORE_SOURCES) $(TEST_SOURCES) \
	  $(shell gnustep-config --base-libs) -o $@

test: $(BUILD)/tests
	$<

clean:
	rm -rf $(BUILD)
