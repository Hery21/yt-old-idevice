TARGET := iphone:clang:9.3:9.0
ARCHS := armv7
PACKAGE_FORMAT := ipa
FINALPACKAGE := 1
# The SDK's private frameworks have a WebKit without headers, which Theos would find first. We use none of them.
TARGET_PRIVATE_FRAMEWORK_PATH = $(SYSROOT)/System/Library/Frameworks

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = OldTube
OldTube_FILES = $(wildcard Sources/Core/*.m Sources/App/*.m)
OldTube_FRAMEWORKS = AVFoundation CFNetwork CoreGraphics CoreMedia MediaPlayer QuartzCore UIKit WebKit
# Newer clang versions cannot build the iOS 9.3 SDK's modules.
OldTube_USE_MODULES = 0
OldTube_CFLAGS = -fobjc-arc -ISources/Core -Wall -Wextra -Werror -Wno-unused-parameter

include $(THEOS_MAKE_PATH)/application.mk
