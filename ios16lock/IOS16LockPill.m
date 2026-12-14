//
//  IOS16LockPill.m
//

#import "IOS16LockPill.h"

static const CGFloat kHorizontalPadding = 10.0;
static const CGFloat kVerticalPadding = 5.0;
static const CGFloat kAccessoryGap = 6.0;
static const CGFloat kMinimumHeight = 26.0;

@interface IOS16LockPill ()
@property (nonatomic, strong) UILabel *label;
@end

@implementation IOS16LockPill

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.25];
        self.clipsToBounds = YES;
        self.layer.cornerRadius = kMinimumHeight / 2.0;
        self.layer.borderWidth = 0.5;
        self.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.14].CGColor;

        _label = [[UILabel alloc] initWithFrame:CGRectZero];
        _label.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightSemibold];
        _label.textColor = UIColor.whiteColor;
        _label.backgroundColor = UIColor.clearColor;
        [self addSubview:_label];
    }
    return self;
}

- (void)setText:(NSString *)text {
    _text = [text copy];
    self.label.text = _text;
    [self setNeedsLayout];
}

- (void)setAccessoryView:(UIView *)accessoryView {
    [_accessoryView removeFromSuperview];
    _accessoryView = accessoryView;
    if (accessoryView) {
        [self addSubview:accessoryView];
    }
    [self setNeedsLayout];
}

- (CGSize)sizeThatFits:(CGSize)size {
    CGSize labelSize = [self.label sizeThatFits:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX)];
    CGFloat width = labelSize.width + kHorizontalPadding * 2.0;
    CGFloat height = labelSize.height + kVerticalPadding * 2.0;

    if (self.accessoryView) {
        CGSize accessorySize = self.accessoryView.intrinsicContentSize;
        width += accessorySize.width + kAccessoryGap;
        height = MAX(height, accessorySize.height + kVerticalPadding * 2.0);
    }

    height = MAX(height, kMinimumHeight);
    return CGSizeMake(ceil(width), ceil(height));
}

- (void)layoutSubviews {
    [super layoutSubviews];

    const CGFloat height = CGRectGetHeight(self.bounds);
    self.layer.cornerRadius = height / 2.0;

    CGFloat x = kHorizontalPadding;
    if (self.accessoryView) {
        CGSize accessorySize = self.accessoryView.intrinsicContentSize;
        self.accessoryView.frame = CGRectMake(x,
                                              (height - accessorySize.height) / 2.0,
                                              accessorySize.width,
                                              accessorySize.height);
        x += accessorySize.width + kAccessoryGap;
    }

    CGSize labelSize = [self.label sizeThatFits:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX)];
    self.label.frame = CGRectMake(x,
                                  (height - labelSize.height) / 2.0,
                                  labelSize.width,
                                  labelSize.height);
}

@end
