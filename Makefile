ARCHS = arm64
TARGET = iphone:clang:latest:14.0
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = StandRiseCheat
StandRiseCheat_FILES = main.mm cheat.cpp il2cpp_bridge.cpp overlay.mm menu.mm
StandRiseCheat_CFLAGS = -fobjc-arc -std=c++17 -O2 -fvisibility=hidden -Wno-deprecated-declarations
StandRiseCheat_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics
StandRiseCheat_LIBRARIES = substrate
include $(THEOS_MAKE_PATH)/tweak.mk
