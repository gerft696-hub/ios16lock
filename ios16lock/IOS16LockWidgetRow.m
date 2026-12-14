//
//  IOS16LockWidgetRow.m
//

#import "IOS16LockWidgetRow.h"
#import "IOS16LockPill.h"
#import "IOS16LockBatteryView.h"
#import <math.h>

static const CGFloat kRowGap = 8.0;
static const NSTimeInterval kRefreshInterval = 20.0;

@interface IOS16LockWidgetRow ()
@property (nonatomic, strong) IOS16LockPill *datePill;
@property (nonatomic, strong) IOS16LockPill *batteryPill;
@property (nonatomic, strong) IOS16LockBatteryView *batteryView;
@property (nonatomic, strong) NSTimer *refreshTimer;
@property (nonatomic, strong) NSDateFormatter *dateFormatter;
@end

@implementation IOS16LockWidgetRow

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = UIColor.clearColor;
        self.userInteractionEnabled = NO;

        _datePill = [[IOS16LockPill alloc] initWithFrame:CGRectZero];
        _batteryPill = [[IOS16LockPill alloc] initWithFrame:CGRectZero];
        _batteryView = [[IOS16LockBatteryView alloc] initWithFrame:CGRectZero];
        _batteryPill.accessoryView = _batteryView;

        [self addSubview:_datePill];
        [self addSubview:_batteryPill];

        UIDevice.currentDevice.batteryMonitoringEnabled = YES;

        NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
        [center addObserver:self
                   selector:@selector(refresh)
                       name:UIDeviceBatteryLevelDidChangeNotification
                     object:nil];
        [center addObserver:self
                   selector:@selector(refresh)
                       name:UIDeviceBatteryStateDidChangeNotification
                     object:nil];

        [self refresh];
    }
    return self;
}

- (void)dealloc {
    [_refreshTimer invalidate];
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (NSDateFormatter *)dateFormatter {
    if (!_dateFormatter) {
        _dateFormatter = [NSDateFormatter new];
        NSString *format = [NSDateFormatter dateFormatFromTemplate:@"EEE d MMM"
                                                           options:0
                                                            locale:NSLocale.currentLocale];
        _dateFormatter.dateFormat = format ?: @"EEE d MMM";
    }
    return _dateFormatter;
}

- (void)willMoveToWindow:(UIWindow *)newWindow {
    [super willMoveToWindow:newWindow];

    if (newWindow) {
        if (!_refreshTimer) {
            __weak typeof(self) weakSelf = self;
            _refreshTimer = [NSTimer scheduledTimerWithTimeInterval:kRefreshInterval
                                                             repeats:YES
                                                               block:^(NSTimer *timer) {
                [weakSelf refresh];
            }];
        }
        [self refresh];
    } else {
        [_refreshTimer invalidate];
        _refreshTimer = nil;
    }
}

- (void)refresh {
    self.datePill.text = [self.dateFormatter stringFromDate:NSDate.date];

    UIDevice *device = UIDevice.currentDevice;
    CGFloat level = device.batteryLevel;
    if (level < 0.0) {
        level = 0.0;
    }
    BOOL charging = (device.batteryState == UIDeviceBatteryStateCharging ||
                     device.batteryState == UIDeviceBatteryStateFull);

    self.batteryView.level = level;
    self.batteryView.charging = charging;
    self.batteryPill.text = [NSString stringWithFormat:@"%ld%%", (long)lround(level * 100.0)];

    [self setNeedsLayout];
}

- (CGSize)sizeThatFits:(CGSize)size {
    CGSize dateSize = [self.datePill sizeThatFits:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX)];
    CGSize batterySize = [self.batteryPill sizeThatFits:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX)];
    return CGSizeMake(dateSize.width + kRowGap + batterySize.width,
                      MAX(dateSize.height, batterySize.height));
}

- (void)layoutSubviews {
    [super layoutSubviews];

    CGSize dateSize = [self.datePill sizeThatFits:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX)];
    CGSize batterySize = [self.batteryPill sizeThatFits:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX)];

    const CGFloat height = MAX(dateSize.height, batterySize.height);
    const CGFloat totalWidth = dateSize.width + kRowGap + batterySize.width;
    const CGFloat x = MAX(0.0, (CGRectGetWidth(self.bounds) - totalWidth) / 2.0);
    const CGFloat y = (CGRectGetHeight(self.bounds) - height) / 2.0;

    self.datePill.frame = CGRectMake(x, y, dateSize.width, height);
    self.batteryPill.frame = CGRectMake(CGRectGetMaxX(self.datePill.frame) + kRowGap,
                                        y,
                                        batterySize.width,
                                        height);
}

@end
