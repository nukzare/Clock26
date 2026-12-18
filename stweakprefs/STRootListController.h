#import <Preferences/PSListController.h>
#import <UIKit/UIKit.h>

@interface STRootListController : PSListController <UIDocumentPickerDelegate>
@property (nonatomic, strong) UILabel *previewClockLabel;
@property (nonatomic, strong) UILabel *previewBatterySubLabel;
@property (nonatomic, strong) UILabel *previewCarrierLabel;
@property (nonatomic, strong) UIView *previewVpnDot;
@property (nonatomic, strong) UILabel *previewBatteryStatusLabel;
@property (nonatomic, strong) UIView *previewContainer;
@end
