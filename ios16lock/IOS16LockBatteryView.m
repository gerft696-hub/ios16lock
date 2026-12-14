//
//  IOS16LockBatteryView.m
//

#import "IOS16LockBatteryView.h"

static const CGFloat kBodyCornerRadius = 3.0;
static const CGFloat kCapWidth = 2.0;
static const CGFloat kCapInset = 1.5;

@implementation IOS16LockBatteryView

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = UIColor.clearColor;
        self.opaque = NO;
        self.contentMode = UIViewContentModeRedraw;
        self.tintColor = UIColor.whiteColor;
        _level = 1.0;
    }
    return self;
}

- (CGSize)intrinsicContentSize {
    return CGSizeMake(24.0, 12.0);
}

- (void)setLevel:(CGFloat)level {
    _level = MAX(0.0, MIN(1.0, level));
    [self setNeedsDisplay];
}

- (void)setCharging:(BOOL)charging {
    _charging = charging;
    [self setNeedsDisplay];
}

- (void)tintColorDidChange {
    [super tintColorDidChange];
    [self setNeedsDisplay];
}

- (void)drawRect:(CGRect)rect {
    CGContextRef context = UIGraphicsGetCurrentContext();
    if (!context) {
        return;
    }

    const CGFloat height = CGRectGetHeight(rect);
    const CGFloat bodyWidth = CGRectGetWidth(rect) - kCapWidth - kCapInset;
    if (bodyWidth <= 0.0 || height <= 0.0) {
        return;
    }

    // Outline
    CGRect body = CGRectMake(0.5, 0.5, bodyWidth, height - 1.0);
    UIBezierPath *outline = [UIBezierPath bezierPathWithRoundedRect:body
                                                      cornerRadius:kBodyCornerRadius];
    outline.lineWidth = 1.0;
    [self.tintColor setStroke];
    [outline stroke];

    // Positive terminal cap
    CGRect cap = CGRectMake(CGRectGetMaxX(body) + kCapInset,
                            height * 0.30,
                            kCapWidth,
                            height * 0.40);
    [self.tintColor setFill];
    [[UIBezierPath bezierPathWithRoundedRect:cap cornerRadius:1.0] fill];

    // Fill
    if (self.level > 0.005) {
        CGRect fill = CGRectInset(body, 2.0, 2.0);
        fill.size.width *= self.level;
        UIColor *fillColor = self.isCharging
            ? [UIColor colorWithRed:0.20 green:0.85 blue:0.40 alpha:1.0]
            : self.tintColor;
        [fillColor setFill];
        [[UIBezierPath bezierPathWithRoundedRect:fill cornerRadius:1.5] fill];
    }
}

@end
