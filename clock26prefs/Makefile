TARGET := iphone:clang:16.5:16.0
THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = Clock26Prefs

Clock26Prefs_FILES = C26RootListController.m
Clock26Prefs_FRAMEWORKS = UIKit QuartzCore
Clock26Prefs_PRIVATE_FRAMEWORKS = Preferences
Clock26Prefs_INSTALL_PATH = /Library/PreferenceBundles
Clock26Prefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk
