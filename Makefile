TARGET := iphone:clang:16.5:16.0
THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64 arm64e

INSTALL_TARGET_PROCESSES = SpringBoard Preferences

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = STweak

STweak_FILES = Tweak.x
STweak_CFLAGS = -fobjc-arc
STweak_FRAMEWORKS = UIKit QuartzCore CoreGraphics CoreText AVKit AVFoundation

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += stweakprefs
include $(THEOS_MAKE_PATH)/aggregate.mk
