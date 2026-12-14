//
//  IOS16LockPill.h
//  Rounded translucent "widget" capsule with an optional leading accessory view.
//

#import <UIKit/UIKit.h>

@interface IOS16LockPill : UIView

/// Text shown inside the capsule.
@property (nonatomic, copy) NSString *text;

/// Optional view drawn to the left of the text (e.g. a battery indicator).
@property (nonatomic, strong) UIView *accessoryView;

@end
