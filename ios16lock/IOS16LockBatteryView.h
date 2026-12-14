//
//  IOS16LockBatteryView.h
//  Small outline battery indicator used inside the lock screen widget row.
//

#import <UIKit/UIKit.h>

@interface IOS16LockBatteryView : UIView

/// Fill level, clamped to 0.0 ... 1.0.
@property (nonatomic) CGFloat level;

/// When charging, the fill turns green.
@property (nonatomic, getter=isCharging) BOOL charging;

@end
