//
//  IOS16Lock — iOS 16 style lock screen for iOS 12
//
//  Hooks SBFLockScreenDateView (SpringBoardFoundation.framework), which owns
//  the clock and the date line on the iOS 12 lock screen.
//
//  What it does:
//    1. Makes the clock heavier (iOS 16 uses a semibold clock, iOS 12 a thin one).
//    2. Makes the date line semibold.
//    3. Adds a widget row (date + battery) directly under the clock.
//

#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <substrate.h>
#import <math.h>
#import <dispatch/dispatch.h>

#import "IOS16LockWidgetRow.h"

#pragma mark - Tunables

/// Clock size multiplier. 1.0 keeps the stock iOS 12 size.
static const CGFloat kClockScale = 1.06;

/// Gap between the bottom of the clock block and the widget row.
static const CGFloat kWidgetRowGap = 6.0;

/// Horizontal breathing room reserved around the widget row.
static const CGFloat kWidgetRowSidePadding = 24.0;

static const void *kWidgetRowKey = &kWidgetRowKey;

#pragma mark - Hooks

%group IOS16Lock

%hook SBFLockScreenDateView

/// iOS 12 asks the class for the clock font, so restyling here keeps all of
/// SpringBoardFoundation's own layout math intact.
+ (UIFont *)timeFont {
    UIFont *base = %orig;
    if (!base) {
        return base;
    }

    const CGFloat size = base.pointSize * kClockScale;

    static NSMutableDictionary<NSNumber *, UIFont *> *cache = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        cache = [NSMutableDictionary dictionary];
    });

    NSNumber *key = @((NSInteger)lround(size * 10.0));
    UIFont *font = cache[key];
    if (!font) {
        font = [UIFont systemFontOfSize:size weight:UIFontWeightSemibold];
        cache[key] = font;
    }
    return font;
}

- (void)layoutSubviews {
    %orig;

    IOS16LockWidgetRow *row = objc_getAssociatedObject(self, kWidgetRowKey);
    if (!row) {
        row = [[IOS16LockWidgetRow alloc] initWithFrame:CGRectZero];
        objc_setAssociatedObject(self, kWidgetRowKey, row, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

        // The row is drawn just outside the clock block, so clipping must go.
        self.clipsToBounds = NO;
        [self addSubview:row];
    }

    const CGFloat availableWidth = MAX(0.0, CGRectGetWidth(self.bounds) - kWidgetRowSidePadding * 2.0);
    CGSize rowSize = [row sizeThatFits:CGSizeMake(availableWidth, CGFLOAT_MAX)];

    const CGFloat x = (CGRectGetWidth(self.bounds) - rowSize.width) / 2.0;
    const CGFloat y = CGRectGetHeight(self.bounds) + kWidgetRowGap;

    row.frame = CGRectMake(round(x), round(y), ceil(rowSize.width), ceil(rowSize.height));
}

%end

%hook SBFLockScreenDateSubtitleView

/// The date line. Only restyle the actual date view; this class is also used
/// for the charging / "slide to unlock" subtitles.
+ (UIFont *)labelFont {
    UIFont *base = %orig;
    Class dateClass = objc_getClass("SBFLockScreenDateSubtitleDateView");
    if (!base || !dateClass || self != dateClass) {
        return base;
    }
    return [UIFont systemFontOfSize:base.pointSize weight:UIFontWeightSemibold];
}

/// Safety net: if the date view assigns its font directly instead of going
/// through +labelFont, catch that path too.
- (void)setFont:(UIFont *)font {
    Class dateClass = objc_getClass("SBFLockScreenDateSubtitleDateView");
    if (font && dateClass && [self isKindOfClass:dateClass]) {
        font = [UIFont systemFontOfSize:font.pointSize weight:UIFontWeightSemibold];
    }
    %orig(font);
}

%end

%end

#pragma mark - Bootstrap

%ctor {
    @autoreleasepool {
        // Bail out quietly on anything that is not iOS 12 SpringBoard.
        if (objc_getClass("SBFLockScreenDateView")) {
            %init(IOS16Lock);
        }
    }
}
