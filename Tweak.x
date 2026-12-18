#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <dlfcn.h>
#import <objc/runtime.h>

@interface CSProminentTimeView : UIView
- (void)c26_applyStyle;
@end

// Приватные классы системного управления VPN (как в Настройках iOS)
@interface VPNConnection : NSObject
@property (readonly) NSString *displayName;
@property (readonly) NSUInteger status; // 1 = Disconnected, 2 = Connecting, 3 = Connected
- (void)connect;
- (void)disconnect;
@end

@interface VPNConnectionStore : NSObject
+ (instancetype)sharedInstance;
- (NSArray *)vpnServicesForCurrentSetWithGrade:(NSUInteger)grade;
- (VPNConnection *)connectionWithServiceID:(NSString *)serviceID withGrade:(NSUInteger)grade;
- (VPNConnection *)currentConnectionWithGrade:(NSUInteger)grade;
@end

static BOOL kEnabled = YES;
static BOOL kLiquidGlass = YES;
static BOOL kVpnLongPress = YES;
static CGFloat kScaleX = 1.15;
static CGFloat kStretchY = 2.20;
static CGFloat kOffsetY = 85.0;
static CGFloat kGlassAlpha = 0.78;

static void loadPrefs() {
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.shluzow.clock26"];
    kEnabled      = [prefs objectForKey:@"enabled"]      ? [prefs boolForKey:@"enabled"]      : YES;
    kLiquidGlass  = [prefs objectForKey:@"liquidGlass"]  ? [prefs boolForKey:@"liquidGlass"]  : YES;
    kVpnLongPress = [prefs objectForKey:@"vpnLongPress"] ? [prefs boolForKey:@"vpnLongPress"] : YES;
    kScaleX       = [prefs objectForKey:@"scaleX"]       ? [prefs floatForKey:@"scaleX"]      : 1.15;
    kStretchY     = [prefs objectForKey:@"stretchY"]     ? [prefs floatForKey:@"stretchY"]    : 2.20;
    kOffsetY      = [prefs objectForKey:@"offsetY"]      ? [prefs floatForKey:@"offsetY"]     : 85.0;
    kGlassAlpha   = [prefs objectForKey:@"glassAlpha"]   ? [prefs floatForKey:@"glassAlpha"]  : 0.78;
}

static void prefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    loadPrefs();
}

static void toggleHappVPN() {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        dlopen("/System/Library/PrivateFrameworks/VPNPreferences.framework/VPNPreferences", RTLD_LAZY);
    });

    Class storeClass = objc_getClass("VPNConnectionStore");
    if (!storeClass) return;

    VPNConnectionStore *store = [storeClass sharedInstance];
    if (!store) return;

    VPNConnection *targetConn = nil;

    // Ищем профиль с названием "Happ" среди всех VPN-конфигураций
    if ([store respondsToSelector:@selector(vpnServicesForCurrentSetWithGrade:)]) {
        NSArray *services = [store vpnServicesForCurrentSetWithGrade:0];
        for (NSString *serviceID in services) {
            VPNConnection *conn = [store connectionWithServiceID:serviceID withGrade:0];
            if (conn && conn.displayName && [conn.displayName rangeOfString:@"Happ" options:NSCaseInsensitiveSearch].location != NSNotFound) {
                targetConn = conn;
                break;
            }
        }
    }

    // Если профиль именно с именем "Happ" не найден — берём текущий выбранный VPN в системе
    if (!targetConn && [store respondsToSelector:@selector(currentConnectionWithGrade:)]) {
        targetConn = [store currentConnectionWithGrade:0];
    }

    if (!targetConn) return;

    // Переключаем состояние: если подключён (3) или подключается (2) — выключаем, иначе включаем
    if (targetConn.status == 3 || targetConn.status == 2) {
        [targetConn disconnect];
    } else {
        [targetConn connect];
    }

    // Короткий виброотклик, чтобы чувствовать переключение
    dispatch_async(dispatch_get_main_queue(), ^{
        UIImpactFeedbackGenerator *haptic = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
        [haptic prepare];
        [haptic impactOccurred];
    });
}

%hook CSProminentTimeView

- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        loadPrefs();
        [self c26_applyStyle];
    }
}

- (void)layoutSubviews {
    %orig;
    [self c26_applyStyle];
}

%new
- (void)c26_applyStyle {
    if (!kEnabled) {
        self.transform = CGAffineTransformIdentity;
        self.alpha = 1.0;
        self.layer.shadowOpacity = 0.0;
        return;
    }

    self.clipsToBounds = NO;
    if (self.superview) {
        self.superview.clipsToBounds = NO;
    }

    CGAffineTransform scale = CGAffineTransformMakeScale(kScaleX, kStretchY);
    CGAffineTransform translate = CGAffineTransformMakeTranslation(0, kOffsetY);
    CGAffineTransform finalTransform = CGAffineTransformConcat(scale, translate);

    if (!CGAffineTransformEqualToTransform(self.transform, finalTransform)) {
        self.transform = finalTransform;
    }

    if (kLiquidGlass) {
        self.alpha = kGlassAlpha;
        self.layer.shadowColor = [UIColor whiteColor].CGColor;
        self.layer.shadowOffset = CGSizeMake(0, 0);
        self.layer.shadowRadius = 10.0;
        self.layer.shadowOpacity = 0.55;
        self.layer.masksToBounds = NO;
    } else {
        self.alpha = 1.0;
        self.layer.shadowOpacity = 0.0;
    }
}

%end

// Перехват зажатия боковой кнопки (кнопки выключения)
%hook SBLockHardwareButtonActions

- (void)performLongPressActions {
    if (kVpnLongPress) {
        toggleHappVPN();
        return;
    }
    %orig;
}

%end

%ctor {
    loadPrefs();
    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        prefsChanged,
        CFSTR("com.shluzow.clock26/ReloadPrefs"),
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );
}
