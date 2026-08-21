PREFIX := /Users/anton/nolabels/toolchain/usr/bin/

TARGET := iphone:clang:3.0:3.0
INSTALL_TARGET_PROCESSES = SpringBoard
ARCHS := armv6

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = OldDockEnabler
OldDockEnabler_FILES = Tweak.x

OldDockEnabler_FRAMEWORKS += UIKit CoreFoundation
OldDockEnabler_LDFLAGS += $(CURDIR)/lib/CydiaSubstrate

include $(THEOS_MAKE_PATH)/tweak.mk