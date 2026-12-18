TARGET := iphone:clang:latest:16.0
THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64 arm64e

INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Clock26

Clock26_FILES = Tweak.x
Clock26_CFLAGS = -fobjc-arc
Clock26_FRAMEWORKS = UIKit QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += clock26prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
