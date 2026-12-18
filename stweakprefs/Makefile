TARGET := iphone:clang:16.5:16.0
THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = STweakPrefs

STweakPrefs_FILES = STRootListController.m
STweakPrefs_FRAMEWORKS = UIKit QuartzCore UniformTypeIdentifiers
STweakPrefs_PRIVATE_FRAMEWORKS = Preferences
STweakPrefs_INSTALL_PATH = /Library/PreferenceBundles
STweakPrefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk
