VERSION   := 0.1.0
BUILD     := build
TOOLCHAIN ?= $(HOME)/.yt-old-idevice

SDK  := $(TOOLCHAIN)/iPhoneOS9.3.sdk
LD   := $(TOOLCHAIN)/ld64/bin/x86_64-apple-darwin13.4.0-ld
LDID := $(TOOLCHAIN)/ldid

CORE_SOURCES := $(wildcard Sources/Core/*.m)
APP_SOURCES  := $(wildcard Sources/App/*.m)
TEST_SOURCES := $(wildcard Tests/*.m)
HEADERS      := $(wildcard Sources/*/*.h Tests/*.h)

WARNINGS   := -Wall -Wextra -Werror -Wno-unused-parameter
FRAMEWORKS := AVFoundation AVKit CFNetwork CoreFoundation CoreGraphics CoreMedia Foundation UIKit

STAGE   := $(BUILD)/stage
APP     := $(STAGE)/Applications/OldTube.app
DEB     := $(BUILD)/oldtube_$(VERSION)_iphoneos-arm.deb
OBJECTS := $(patsubst Sources/%.m,$(BUILD)/%.o,$(CORE_SOURCES) $(APP_SOURCES))

.PHONY: all test clean

all: $(DEB)

$(BUILD)/%.o: Sources/%.m $(HEADERS) Makefile
	@mkdir -p $(@D)
	clang -target armv7-apple-ios9.0 -isysroot $(SDK) -fobjc-arc -Os $(WARNINGS) -ISources/Core -c $< -o $@

# iOS 9 cannot read dpkg's newer compression formats, hence gzip.
$(DEB): $(OBJECTS) $(wildcard Package/*)
	rm -rf $(STAGE)
	mkdir -p $(APP) $(STAGE)/DEBIAN
	$(LD) -arch armv7 -ios_version_min 9.0 -syslibroot $(SDK) -dead_strip -o $(APP)/OldTube \
	  $(OBJECTS) -lSystem -lobjc $(addprefix -framework ,$(FRAMEWORKS))
	sed 's/@VERSION@/$(VERSION)/' Package/Info.plist > $(APP)/Info.plist
	$(LDID) -S $(APP)/OldTube
	sed 's/@VERSION@/$(VERSION)/' Package/control > $(STAGE)/DEBIAN/control
	install -m 755 Package/postinst Package/postrm $(STAGE)/DEBIAN
	dpkg-deb --root-owner-group -Zgzip --build $(STAGE) $@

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
