# Runs the core's tests on Linux. The core is plain Foundation code, so GNUstep can run it.
# GNUstep has no ARC here: the core sticks to functions returning autoreleased objects,
# which work with and without it.
SOURCES := $(wildcard *.m ../Sources/Core/*.m)
HEADERS := $(wildcard *.h ../Sources/Core/*.h)
FLAGS   := $(filter-out -MMD -MP,$(shell gnustep-config --objc-flags)) \
           -isystem $(shell gcc -print-file-name=include) \
           -I../Sources/Core -Wall -Wextra -Werror -Wno-unused-parameter

.PHONY: test
test: build/tests
	$<

build/tests: $(SOURCES) $(HEADERS) Makefile
	@mkdir -p build
	clang $(FLAGS) $(SOURCES) $(shell gnustep-config --base-libs) -o $@
