export TARGET = iphone:clang:latest:12.0
export ARCHS = arm64 arm64e
export DEBUG = 0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = IOS16Lock

IOS16Lock_FILES = Tweak.xm \
                  IOS16LockWidgetRow.m \
                  IOS16LockPill.m \
                  IOS16LockBatteryView.m

IOS16Lock_CFLAGS = -fobjc-arc -Wall
IOS16Lock_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 SpringBoard"
