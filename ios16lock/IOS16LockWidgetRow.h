//
//  IOS16LockWidgetRow.h
//  The iOS 16 style widget row that sits right under the lock screen clock.
//

#import <UIKit/UIKit.h>

@interface IOS16LockWidgetRow : UIView

/// Re-reads the date and battery state and updates the capsules.
- (void)refresh;

@end
