#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreText/CoreText.h>
#import <AVKit/AVKit.h>
#import <AVFoundation/AVFoundation.h>
#import <dlfcn.h>
#import <objc/runtime.h>
#import <mach/mach.h>

// ============================================================================
// Приватные интерфейсы iOS
// ============================================================================
@interface CSProminentTimeView : UIView
- (void)st_applyClockStyle;
@end

@interface VPNConnection : NSObject
@property (readonly) NSString *displayName;
@property (readonly) NSUInteger status;
- (void)connect;
- (void)disconnect;
@end

@interface VPNConnectionStore : NSObject
+ (instancetype)sharedInstance;
- (NSArray *)vpnServicesForCurrentSetWithGrade:(NSUInteger)grade;
- (VPNConnection *)connectionWithServiceID:(NSString *)serviceID withGrade:(NSUInteger)grade;
- (VPNConnection *)currentConnectionWithGrade:(NSUInteger)grade;
@end

@interface CCUIContinuousSliderView : UIView
@property (nonatomic, assign) float value;
@end

@interface CCUIModularControlCenterOverlayViewController : UIViewController
@end

@interface _UIBatteryView : UIView
@property (nonatomic, assign) CGFloat chargePercent;
@property (nonatomic, assign) NSInteger chargingState;
@end

@interface _UIStatusBarStringView : UILabel
@end

@interface SBTelephonyManager : NSObject
@end

@interface SBIconController : UIViewController
@end

@interface CSCoverSheetViewController : UIViewController
@end

@interface UIInputSetHostView : UIView
@end

// ============================================================================
// Настройки S. Tweak
// ============================================================================
static NSString * const kSuiteName = @"com.shluzow.stweak";
static NSString * const kCustomFontPath = @"/var/jb/var/mobile/Library/STweak/custom.ttf";

static BOOL kEnabled = YES;
static BOOL kLiquidGlass = YES;
static CGFloat kScaleX = 1.15;
static CGFloat kStretchY = 2.20;
static CGFloat kOffsetY = 85.0;
static CGFloat kGlassAlpha = 0.78;

static BOOL kBatteryWattsUnderClock = YES; // #9
static BOOL kMagSafeAnim = YES;            // #8
static BOOL kAodEnabled = NO;              // #10
static BOOL kVpnLongPress = YES;           // Кнопка выключения -> Happ VPN
static BOOL kCcVpnButton = YES;            // #23
static BOOL kCcSliderPercent = YES;        // #24
static BOOL kMinimalBattery = NO;          // #36
static BOOL kVpnDot = YES;                 // #38

static BOOL kSpoofDevice = NO;             // #65
static NSString *kCustomModel = @"iPhone 100";
static NSString *kCustomStorage = @"10 ТБ";
static NSString *kCustomCarrier = @"";

static BOOL kClipboardManager = YES;       // #68
static BOOL kFpsHud = NO;                  // #69
static BOOL kFpsHudAppsOnly = YES;
static BOOL kForcedPiP = YES;              // #94
static NSInteger kWeatherMode = 0;         // #95: 0 = Выкл, 1 = Снег, 2 = Дождь
static BOOL kCustomFontEnabled = NO;       // #96
static NSString *kLoadedCustomFontName = nil;

static void st_loadPrefs(void) {
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:kSuiteName];
    kEnabled                = [prefs objectForKey:@"enabled"]                ? [prefs boolForKey:@"enabled"]                : YES;
    kLiquidGlass            = [prefs objectForKey:@"liquidGlass"]            ? [prefs boolForKey:@"liquidGlass"]            : YES;
    kScaleX                 = [prefs objectForKey:@"scaleX"]                 ? [prefs floatForKey:@"scaleX"]                : 1.15;
    kStretchY               = [prefs objectForKey:@"stretchY"]               ? [prefs floatForKey:@"stretchY"]              : 2.20;
    kOffsetY                = [prefs objectForKey:@"offsetY"]                ? [prefs floatForKey:@"offsetY"]               : 85.0;
    kGlassAlpha             = [prefs objectForKey:@"glassAlpha"]             ? [prefs floatForKey:@"glassAlpha"]            : 0.78;

    kBatteryWattsUnderClock = [prefs objectForKey:@"batteryWattsUnderClock"] ? [prefs boolForKey:@"batteryWattsUnderClock"] : YES;
    kMagSafeAnim            = [prefs objectForKey:@"magSafeAnim"]            ? [prefs boolForKey:@"magSafeAnim"]            : YES;
    kAodEnabled             = [prefs objectForKey:@"aodEnabled"]             ? [prefs boolForKey:@"aodEnabled"]             : NO;
    kVpnLongPress           = [prefs objectForKey:@"vpnLongPress"]           ? [prefs boolForKey:@"vpnLongPress"]           : YES;
    kCcVpnButton            = [prefs objectForKey:@"ccVpnButton"]            ? [prefs boolForKey:@"ccVpnButton"]            : YES;
    kCcSliderPercent        = [prefs objectForKey:@"ccSliderPercent"]        ? [prefs boolForKey:@"ccSliderPercent"]        : YES;
    kMinimalBattery         = [prefs objectForKey:@"minimalBattery"]         ? [prefs boolForKey:@"minimalBattery"]         : NO;
    kVpnDot                 = [prefs objectForKey:@"vpnDot"]                 ? [prefs boolForKey:@"vpnDot"]                 : YES;

    kSpoofDevice            = [prefs objectForKey:@"spoofDevice"]            ? [prefs boolForKey:@"spoofDevice"]            : NO;
    NSString *mdl           = [prefs stringForKey:@"customModel"];
    kCustomModel            = (mdl.length > 0) ? mdl : @"iPhone 100";
    NSString *stg           = [prefs stringForKey:@"customStorage"];
    kCustomStorage          = (stg.length > 0) ? stg : @"10 ТБ";
    NSString *car           = [prefs stringForKey:@"customCarrier"];
    kCustomCarrier          = car ?: @"";

    kClipboardManager       = [prefs objectForKey:@"clipboardManager"]       ? [prefs boolForKey:@"clipboardManager"]       : YES;
    kFpsHud                 = [prefs objectForKey:@"fpsHud"]                 ? [prefs boolForKey:@"fpsHud"]                 : NO;
    kFpsHudAppsOnly         = [prefs objectForKey:@"fpsHudAppsOnly"]         ? [prefs boolForKey:@"fpsHudAppsOnly"]         : YES;
    kForcedPiP              = [prefs objectForKey:@"forcedPiP"]              ? [prefs boolForKey:@"forcedPiP"]              : YES;
    kWeatherMode            = [prefs objectForKey:@"weatherMode"]            ? [prefs integerForKey:@"weatherMode"]         : 0;
    kCustomFontEnabled      = [prefs objectForKey:@"customFontEnabled"]      ? [prefs boolForKey:@"customFontEnabled"]      : NO;
}

// ============================================================================
// Вспомогательные функции (Окна, IOKit Батарея/Ватты, Happ VPN, Шрифты)
// ============================================================================
static UIWindowScene *st_activeWindowScene(void) {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] &&
            (scene.activationState == UISceneActivationStateForegroundActive ||
             scene.activationState == UISceneActivationStateForegroundInactive)) {
            return (UIWindowScene *)scene;
        }
    }
    return nil;
}

static UIWindow *st_activeKeyWindow(void) {
    UIWindowScene *scene = st_activeWindowScene();
    for (UIWindow *win in scene.windows) {
        if (win.isKeyWindow) return win;
    }
    return scene.windows.firstObject;
}

static void st_getBatteryStats(double *outWatts, double *outTempC, NSInteger *outPercent, BOOL *outCharging) {
    UIDevice *dev = [UIDevice currentDevice];
    dev.batteryMonitoringEnabled = YES;
    NSInteger pct = (NSInteger)round(dev.batteryLevel * 100.0);
    if (pct < 0) pct = 0;
    BOOL charging = (dev.batteryState == UIDeviceBatteryStateCharging || dev.batteryState == UIDeviceBatteryStateFull);

    double watts = 0.0;
    double tempC = 0.0;

    static void *iokit = NULL;
    static CFMutableDictionaryRef (*pIOServiceMatching)(const char *) = NULL;
    static unsigned int (*pIOServiceGetMatchingService)(unsigned int, CFDictionaryRef) = NULL;
    static int (*pIORegistryEntryCreateCFProperties)(unsigned int, CFMutableDictionaryRef *, CFAllocatorRef, uint32_t) = NULL;
    static int (*pIOObjectRelease)(unsigned int) = NULL;

    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        iokit = dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_LAZY);
        if (iokit) {
            pIOServiceMatching = dlsym(iokit, "IOServiceMatching");
            pIOServiceGetMatchingService = dlsym(iokit, "IOServiceGetMatchingService");
            pIORegistryEntryCreateCFProperties = dlsym(iokit, "IORegistryEntryCreateCFProperties");
            pIOObjectRelease = dlsym(iokit, "IOObjectRelease");
        }
    });

    if (pIOServiceMatching && pIOServiceGetMatchingService && pIORegistryEntryCreateCFProperties && pIOObjectRelease) {
        CFMutableDictionaryRef matching = pIOServiceMatching("IOPMPowerSource");
        unsigned int service = pIOServiceGetMatchingService(0, matching);
        if (service) {
            CFMutableDictionaryRef props = NULL;
            if (pIORegistryEntryCreateCFProperties(service, &props, kCFAllocatorDefault, 0) == 0 && props) {
                NSDictionary *dict = (__bridge_transfer NSDictionary *)props;
                NSNumber *amp = dict[@"InstantAmperage"] ?: dict[@"Amperage"];
                NSNumber *volt = dict[@"Voltage"];
                NSNumber *temp = dict[@"Temperature"];
                if (amp && volt) {
                    long long a = [amp longLongValue];
                    long long v = [volt longLongValue];
                    watts = fabs((double)a * (double)v) / 1000000.0;
                    if (watts > 150.0) watts = 0.0; // Защита от некорректных signed значений
                }
                if (temp) {
                    tempC = [temp doubleValue] / 100.0;
                }
            }
            pIOObjectRelease(service);
        }
    }

    if (outWatts) *outWatts = watts;
    if (outTempC) *outTempC = tempC;
    if (outPercent) *outPercent = pct;
    if (outCharging) *outCharging = charging;
}

static VPNConnection *st_findHappConnection(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        dlopen("/System/Library/PrivateFrameworks/VPNPreferences.framework/VPNPreferences", RTLD_LAZY);
    });
    Class storeClass = objc_getClass("VPNConnectionStore");
    if (!storeClass) return nil;
    VPNConnectionStore *store = [storeClass sharedInstance];
    if (!store) return nil;

    VPNConnection *target = nil;
    if ([store respondsToSelector:@selector(vpnServicesForCurrentSetWithGrade:)]) {
        NSArray *services = [store vpnServicesForCurrentSetWithGrade:0];
        for (NSString *serviceID in services) {
            VPNConnection *conn = [store connectionWithServiceID:serviceID withGrade:0];
            if (conn && conn.displayName &&
                [conn.displayName rangeOfString:@"Happ" options:NSCaseInsensitiveSearch].location != NSNotFound) {
                target = conn;
                break;
            }
        }
    }
    if (!target && [store respondsToSelector:@selector(currentConnectionWithGrade:)]) {
        target = [store currentConnectionWithGrade:0];
    }
    return target;
}

static BOOL st_isHappVPNConnected(void) {
    VPNConnection *conn = st_findHappConnection();
    return (conn && (conn.status == 3 || conn.status == 2));
}

static BOOL st_toggleHappVPN(void) {
    VPNConnection *conn = st_findHappConnection();
    if (!conn) return NO;
    BOOL newState = NO;
    if (conn.status == 3 || conn.status == 2) {
        [conn disconnect];
        newState = NO;
    } else {
        [conn connect];
        newState = YES;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        UIImpactFeedbackGenerator *haptic = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
        [haptic prepare];
        [haptic impactOccurred];
    });
    return newState;
}

static void st_registerCustomFontIfNeeded(void) {
    if (!kCustomFontEnabled) return;
    if (![[NSFileManager defaultManager] fileExistsAtPath:kCustomFontPath]) return;
    NSURL *fontURL = [NSURL fileURLWithPath:kCustomFontPath];
    CFErrorRef error = NULL;
    CTFontManagerRegisterFontsForURL((__bridge CFURLRef)fontURL, kCTFontManagerScopeProcess, &error);
    if (error) CFRelease(error);

    NSArray *descs = (__bridge_transfer NSArray *)CTFontManagerCreateFontDescriptorsFromURL((__bridge CFURLRef)fontURL);
    if (descs.count > 0) {
        UIFontDescriptor *desc = descs.firstObject;
        kLoadedCustomFontName = [desc objectForKey:UIFontDescriptorNameAttribute];
    }
}

// ============================================================================
// #8 Анимация зарядки MagSafe
// ============================================================================
@interface STMagSafePresenter : NSObject
+ (void)showMagSafeAnimation;
@end

@implementation STMagSafePresenter
static UIWindow *gMagSafeWindow = nil;

+ (void)showMagSafeAnimation {
    if (!kEnabled || !kMagSafeAnim) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (gMagSafeWindow) {
            gMagSafeWindow.hidden = YES;
            gMagSafeWindow = nil;
        }
        UIWindowScene *scene = st_activeWindowScene();
        if (!scene) return;

        double watts = 0, tempC = 0;
        NSInteger pct = 0;
        BOOL charging = NO;
        st_getBatteryStats(&watts, &tempC, &pct, &charging);

        UIWindow *win = [[UIWindow alloc] initWithWindowScene:scene];
        win.frame = scene.coordinateSpace.bounds;
        win.windowLevel = UIWindowLevelAlert + 50;
        win.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.55];
        win.alpha = 0.0;

        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissMagSafe)];
        [win addGestureRecognizer:tap];

        CGFloat size = 230.0;
        UIView *card = [[UIView alloc] initWithFrame:CGRectMake((win.bounds.size.width - size) / 2.0,
                                                                (win.bounds.size.height - size) / 2.0,
                                                                size, size)];
        card.layer.cornerRadius = size / 2.0;
        card.clipsToBounds = YES;
        card.transform = CGAffineTransformMakeScale(0.72, 0.72);

        UIVisualEffectView *blur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark]];
        blur.frame = card.bounds;
        [card addSubview:blur];

        // Кольцо MagSafe
        CGFloat ringPad = 16.0;
        UIBezierPath *ringPath = [UIBezierPath bezierPathWithArcCenter:CGPointMake(size / 2.0, size / 2.0)
                                                                radius:(size / 2.0 - ringPad)
                                                            startAngle:-M_PI_2
                                                              endAngle:(3.0 * M_PI_2)
                                                             clockwise:YES];
        CAShapeLayer *trackLayer = [CAShapeLayer layer];
        trackLayer.path = ringPath.CGPath;
        trackLayer.fillColor = [UIColor clearColor].CGColor;
        trackLayer.strokeColor = [UIColor colorWithWhite:1.0 alpha:0.15].CGColor;
        trackLayer.lineWidth = 12.0;
        [card.layer addSublayer:trackLayer];

        CAShapeLayer *progressLayer = [CAShapeLayer layer];
        progressLayer.path = ringPath.CGPath;
        progressLayer.fillColor = [UIColor clearColor].CGColor;
        progressLayer.strokeColor = [UIColor colorWithRed:0.19 green:0.82 blue:0.35 alpha:1.0].CGColor;
        progressLayer.lineWidth = 12.0;
        progressLayer.lineCap = kCALineCapRound;
        progressLayer.strokeEnd = MAX(0.06, pct / 100.0);
        progressLayer.shadowColor = [UIColor colorWithRed:0.19 green:0.82 blue:0.35 alpha:1.0].CGColor;
        progressLayer.shadowRadius = 10.0;
        progressLayer.shadowOpacity = 0.85;
        progressLayer.shadowOffset = CGSizeZero;
        [card.layer addSublayer:progressLayer];

        CABasicAnimation *strokeAnim = [CABasicAnimation animationWithKeyPath:@"strokeEnd"];
        strokeAnim.fromValue = @0.0;
        strokeAnim.toValue = @(MAX(0.06, pct / 100.0));
        strokeAnim.duration = 0.65;
        strokeAnim.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
        [progressLayer addAnimation:strokeAnim forKey:@"magsafeRing"];

        UIImageView *bolt = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"bolt.fill"]];
        bolt.tintColor = [UIColor colorWithRed:0.19 green:0.82 blue:0.35 alpha:1.0];
        bolt.contentMode = UIViewContentModeScaleAspectFit;
        bolt.frame = CGRectMake((size - 32) / 2.0, 44, 32, 32);
        [card addSubview:bolt];

        UILabel *pctLabel = [[UILabel alloc] initWithFrame:CGRectMake(12, 82, size - 24, 52)];
        pctLabel.text = [NSString stringWithFormat:@"%ld%%", (long)pct];
        pctLabel.textAlignment = NSTextAlignmentCenter;
        pctLabel.font = [UIFont systemFontOfSize:44 weight:UIFontWeightBold];
        pctLabel.textColor = [UIColor whiteColor];
        [card addSubview:pctLabel];

        UILabel *subLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 138, size - 32, 24)];
        subLabel.text = (watts > 0.2) ? [NSString stringWithFormat:@"MagSafe • %.1f Вт", watts] : @"MagSafe Зарядка";
        subLabel.textAlignment = NSTextAlignmentCenter;
        subLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
        subLabel.textColor = [UIColor colorWithRed:0.35 green:0.92 blue:0.48 alpha:1.0];
        [card addSubview:subLabel];

        [win addSubview:card];
        [win makeKeyAndVisible];
        gMagSafeWindow = win;

        UIImpactFeedbackGenerator *haptic = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleHeavy];
        [haptic prepare];
        [haptic impactOccurred];

        [UIView animateWithDuration:0.35 delay:0 usingSpringWithDamping:0.72 initialSpringVelocity:0.6 options:0 animations:^{
            win.alpha = 1.0;
            card.transform = CGAffineTransformIdentity;
        } completion:nil];

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self dismissMagSafe];
        });
    });
}

+ (void)dismissMagSafe {
    if (!gMagSafeWindow) return;
    UIWindow *win = gMagSafeWindow;
    gMagSafeWindow = nil;
    [UIView animateWithDuration:0.3 animations:^{
        win.alpha = 0.0;
    } completion:^(BOOL finished) {
        win.hidden = YES;
    }];
}
@end

// ============================================================================
// #69 Плавающий FPS / CPU / RAM Монитор
// ============================================================================
@interface STPerfHUD : NSObject
+ (void)updateState;
@end

@implementation STPerfHUD
static UIWindow *gHudWindow = nil;
static UILabel *gHudLabel = nil;
static CADisplayLink *gDisplayLink = nil;
static NSInteger gFrameCount = 0;
static CFTimeInterval gLastTimestamp = 0;

+ (void)updateState {
    dispatch_async(dispatch_get_main_queue(), ^{
        BOOL isSB = [[NSBundle mainBundle].bundleIdentifier isEqualToString:@"com.apple.springboard"];
        BOOL shouldShow = kEnabled && kFpsHud && (!kFpsHudAppsOnly || !isSB);

        if (!shouldShow) {
            [gDisplayLink invalidate];
            gDisplayLink = nil;
            if (gHudWindow) {
                gHudWindow.hidden = YES;
                gHudWindow = nil;
                gHudLabel = nil;
            }
            return;
        }

        if (gHudWindow) return;
        UIWindowScene *scene = st_activeWindowScene();
        if (!scene) return;

        UIWindow *win = [[UIWindow alloc] initWithWindowScene:scene];
        win.frame = CGRectMake(14, 48, 178, 26);
        win.windowLevel = UIWindowLevelStatusBar + 100;
        win.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.75];
        win.layer.cornerRadius = 13.0;
        win.layer.borderWidth = 0.6;
        win.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
        win.clipsToBounds = YES;

        UILabel *lbl = [[UILabel alloc] initWithFrame:win.bounds];
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.font = [UIFont monospacedDigitSystemFontOfSize:11 weight:UIFontWeightBold];
        lbl.textColor = [UIColor colorWithRed:0.35 green:0.95 blue:0.55 alpha:1.0];
        lbl.text = @"60 FPS • --% • --M";
        [win addSubview:lbl];

        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        [win addGestureRecognizer:pan];

        win.hidden = NO;
        gHudWindow = win;
        gHudLabel = lbl;
        gFrameCount = 0;
        gLastTimestamp = 0;

        gDisplayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick:)];
        [gDisplayLink addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
    });
}

+ (void)handlePan:(UIPanGestureRecognizer *)pan {
    UIView *v = pan.view;
    CGPoint t = [pan translationInView:v.superview];
    v.center = CGPointMake(v.center.x + t.x, v.center.y + t.y);
    [pan setTranslation:CGPointZero inView:v.superview];
}

+ (void)tick:(CADisplayLink *)link {
    if (gLastTimestamp == 0) {
        gLastTimestamp = link.timestamp;
        return;
    }
    gFrameCount++;
    CFTimeInterval delta = link.timestamp - gLastTimestamp;
    if (delta >= 0.5) {
        NSInteger fps = (NSInteger)round(gFrameCount / delta);
        gFrameCount = 0;
        gLastTimestamp = link.timestamp;

        // RAM процесса
        task_vm_info_data_t vmInfo;
        mach_msg_type_number_t count = TASK_VM_INFO_COUNT;
        double ramMB = 0;
        if (task_info(mach_task_self(), TASK_VM_INFO, (task_info_t)&vmInfo, &count) == KERN_SUCCESS) {
            ramMB = (double)vmInfo.phys_footprint / (1024.0 * 1024.0);
        }

        // CPU потока
        thread_act_array_t threads;
        mach_msg_type_number_t threadCount = 0;
        double totalCpu = 0;
        if (task_threads(mach_task_self(), &threads, &threadCount) == KERN_SUCCESS) {
            for (mach_msg_type_number_t i = 0; i < threadCount; i++) {
                thread_basic_info_data_t tInfo;
                mach_msg_type_number_t tCount = THREAD_BASIC_INFO_COUNT;
                if (thread_info(threads[i], THREAD_BASIC_INFO, (thread_info_t)&tInfo, &tCount) == KERN_SUCCESS) {
                    if (!(tInfo.flags & TH_FLAGS_IDLE)) {
                        totalCpu += (tInfo.cpu_usage / (double)TH_USAGE_SCALE) * 100.0;
                    }
                }
                mach_port_deallocate(mach_task_self(), threads[i]);
            }
            vm_deallocate(mach_task_self(), (vm_address_t)threads, threadCount * sizeof(thread_t));
        }

        gHudLabel.text = [NSString stringWithFormat:@"%ld FPS • %.0f%% • %.0fM", (long)fps, totalCpu, ramMB];
    }
}
@end

// ============================================================================
// #68 Менеджер буфера обмена (Последние 20 записей на клавиатуре)
// ============================================================================
@interface STClipboardOverlay : NSObject
+ (void)toggleOverlay;
@end

@implementation STClipboardOverlay
static UIView *gClipView = nil;

+ (void)saveString:(NSString *)str {
    if (!kClipboardManager || str.length == 0) return;
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:kSuiteName];
    NSMutableArray *hist = [[prefs arrayForKey:@"clipboardHistory"] mutableCopy] ?: [NSMutableArray array];
    [hist removeObject:str];
    [hist insertObject:str atIndex:0];
    if (hist.count > 20) {
        [hist removeObjectsInRange:NSMakeRange(20, hist.count - 20)];
    }
    [prefs setObject:hist forKey:@"clipboardHistory"];
}

+ (void)toggleOverlay {
    UIWindow *win = st_activeKeyWindow();
    if (!win) return;
    if (gClipView) {
        [gClipView removeFromSuperview];
        gClipView = nil;
        return;
    }

    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:kSuiteName];
    NSArray *hist = [prefs arrayForKey:@"clipboardHistory"] ?: @[];

    CGFloat w = MIN(330.0, win.bounds.size.width - 32.0);
    CGFloat h = 290.0;
    UIView *box = [[UIView alloc] initWithFrame:CGRectMake((win.bounds.size.width - w) / 2.0, 90, w, h)];
    box.layer.cornerRadius = 18.0;
    box.clipsToBounds = YES;
    box.layer.borderWidth = 0.8;
    box.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.3].CGColor;

    UIVisualEffectView *blur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterialDark]];
    blur.frame = box.bounds;
    [box addSubview:blur];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(14, 10, w - 90, 24)];
    title.text = @"Буфер обмена (20)";
    title.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    title.textColor = [UIColor whiteColor];
    [box addSubview:title];

    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    closeBtn.frame = CGRectMake(w - 74, 8, 64, 28);
    [closeBtn setTitle:@"Закрыть" forState:UIControlStateNormal];
    closeBtn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    [closeBtn addTarget:self action:@selector(toggleOverlay) forControlEvents:UIControlEventTouchUpInside];
    [box addSubview:closeBtn];

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(10, 42, w - 20, h - 50)];
    CGFloat y = 0;
    if (hist.count == 0) {
        UILabel *empty = [[UILabel alloc] initWithFrame:CGRectMake(0, 60, w - 20, 30)];
        empty.text = @"История пока пуста";
        empty.textAlignment = NSTextAlignmentCenter;
        empty.textColor = [UIColor lightGrayColor];
        [scroll addSubview:empty];
    } else {
        for (NSUInteger i = 0; i < hist.count; i++) {
            NSString *item = hist[i];
            UIButton *row = [UIButton buttonWithType:UIButtonTypeSystem];
            row.frame = CGRectMake(0, y, w - 20, 38);
            row.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.08];
            row.layer.cornerRadius = 10.0;
            row.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
            NSString *clean = [item stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
            [row setTitle:[NSString stringWithFormat:@"  %@", clean] forState:UIControlStateNormal];
            [row setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            row.titleLabel.font = [UIFont systemFontOfSize:13];
            row.titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
            row.tag = (NSInteger)i;
            [row addTarget:self action:@selector(selectClipItem:) forControlEvents:UIControlEventTouchUpInside];
            [scroll addSubview:row];
            y += 44;
        }
    }
    scroll.contentSize = CGSizeMake(w - 20, y);
    [box addSubview:scroll];

    [win addSubview:box];
    gClipView = box;
}

+ (void)selectClipItem:(UIButton *)sender {
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:kSuiteName];
    NSArray *hist = [prefs arrayForKey:@"clipboardHistory"];
    if (sender.tag < (NSInteger)hist.count) {
        NSString *text = hist[sender.tag];
        [UIPasteboard generalPasteboard].string = text;
        UIWindow *win = st_activeKeyWindow();
        UIResponder *resp = [win performSelector:@selector(firstResponder)];
        if ([resp conformsToProtocol:@protocol(UITextInput)]) {
            [(id<UITextInput>)resp insertText:text];
        }
    }
    [self toggleOverlay];
}
@end

// ============================================================================
// ГРУППА 1: SpringBoard (Clock26, Ватты, AOD, CC26/CCAster VPN & %, Погода)
// ============================================================================
%group SpringBoardHooks

%hook CSProminentTimeView

- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        st_loadPrefs();
        [self st_applyClockStyle];
    }
}

- (void)layoutSubviews {
    %orig;
    [self st_applyClockStyle];
}

%new
- (void)st_applyClockStyle {
    UILabel *batLabel = [self viewWithTag:2609];

    if (!kEnabled) {
        self.transform = CGAffineTransformIdentity;
        self.alpha = 1.0;
        self.layer.shadowOpacity = 0.0;
        [batLabel removeFromSuperview];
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

    // #9 Батарея, ватты и температура прямо под часами
    if (kBatteryWattsUnderClock) {
        if (!batLabel) {
            batLabel = [[UILabel alloc] init];
            batLabel.tag = 2609;
            batLabel.textAlignment = NSTextAlignmentCenter;
            batLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
            batLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.92];
            batLabel.layer.shadowColor = [UIColor blackColor].CGColor;
            batLabel.layer.shadowRadius = 3.0;
            batLabel.layer.shadowOpacity = 0.6;
            batLabel.layer.shadowOffset = CGSizeMake(0, 1);
            [self addSubview:batLabel];
        }
        double watts = 0, tempC = 0;
        NSInteger pct = 0;
        BOOL charging = NO;
        st_getBatteryStats(&watts, &tempC, &pct, &charging);

        NSMutableArray *parts = [NSMutableArray array];
        [parts addObject:[NSString stringWithFormat:@"%@ %ld%%", charging ? @"⚡" : @"🔋", (long)pct]];
        if (watts > 0.1) {
            [parts addObject:[NSString stringWithFormat:@"%.1f Вт", watts]];
        }
        if (tempC > 1.0) {
            [parts addObject:[NSString stringWithFormat:@"%.1f°C", tempC]];
        }
        batLabel.text = [parts componentsJoinedByString:@" • "];

        // Компенсируем растяжение часов, чтобы текст под ними оставался ровным
        CGFloat invX = (kScaleX > 0.1) ? (1.0 / kScaleX) : 1.0;
        CGFloat invY = (kStretchY > 0.1) ? (1.0 / kStretchY) : 1.0;
        batLabel.transform = CGAffineTransformIdentity;
        batLabel.frame = CGRectMake(-40, self.bounds.size.height + 4.0, self.bounds.size.width + 80, 22.0);
        batLabel.transform = CGAffineTransformMakeScale(invX, invY);
    } else {
        [batLabel removeFromSuperview];
    }
}

%end

// Зажатие кнопки выключения -> Happ VPN
%hook SBLockHardwareButtonActions

- (void)performLongPressActions {
    if (kEnabled && kVpnLongPress) {
        st_toggleHappVPN();
        return;
    }
    %orig;
}

%end

// #24 Проценты на ползунках Пункта управления (совместимо с CC26 и CCAster)
%hook CCUIContinuousSliderView

- (void)layoutSubviews {
    %orig;
    UILabel *pctLbl = [self viewWithTag:2624];
    if (!kEnabled || !kCcSliderPercent) {
        [pctLbl removeFromSuperview];
        return;
    }
    if (!pctLbl) {
        pctLbl = [[UILabel alloc] init];
        pctLbl.tag = 2624;
        pctLbl.textAlignment = NSTextAlignmentCenter;
        pctLbl.font = [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightBold];
        pctLbl.textColor = [UIColor whiteColor];
        pctLbl.userInteractionEnabled = NO;
        pctLbl.layer.zPosition = 999;
        pctLbl.layer.shadowColor = [UIColor blackColor].CGColor;
        pctLbl.layer.shadowRadius = 2.5;
        pctLbl.layer.shadowOpacity = 0.75;
        pctLbl.layer.shadowOffset = CGSizeMake(0, 1);
        [self addSubview:pctLbl];
    }
    NSInteger val = (NSInteger)round(self.value * 100.0);
    if (val < 0) val = 0;
    if (val > 100) val = 100;
    pctLbl.text = [NSString stringWithFormat:@"%ld%%", (long)val];
    pctLbl.frame = CGRectMake(0, self.bounds.size.height - 26.0, self.bounds.size.width, 18.0);
}

%end

// #23 Плитка-капсула переключения Happ VPN в Пункте управления (поверх CC26 и CCAster)
%hook CCUIModularControlCenterOverlayViewController

- (void)viewWillAppear:(BOOL)animated {
    %orig;
    UIButton *vpnBtn = [self.view viewWithTag:2623];
    if (!kEnabled || !kCcVpnButton) {
        [vpnBtn removeFromSuperview];
        return;
    }
    if (!vpnBtn) {
        vpnBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        vpnBtn.tag = 2623;
        vpnBtn.layer.cornerRadius = 15.0;
        vpnBtn.layer.borderWidth = 0.8;
        vpnBtn.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.35].CGColor;
        vpnBtn.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightBold];
        [vpnBtn addTarget:self action:@selector(st_ccVpnTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:vpnBtn];
    }
    vpnBtn.frame = CGRectMake((self.view.bounds.size.width - 134.0) / 2.0, 44.0, 134.0, 30.0);
    BOOL active = st_isHappVPNConnected();
    [vpnBtn setTitle:(active ? @"● Happ VPN: ON" : @"○ Happ VPN: OFF") forState:UIControlStateNormal];
    [vpnBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    vpnBtn.backgroundColor = active
        ? [UIColor colorWithRed:0.18 green:0.78 blue:0.36 alpha:0.85]
        : [UIColor colorWithWhite:0.15 alpha:0.65];
}

%new
- (void)st_ccVpnTapped:(UIButton *)sender {
    BOOL nowActive = st_toggleHappVPN();
    [sender setTitle:(nowActive ? @"● Happ VPN: ON" : @"○ Happ VPN: OFF") forState:UIControlStateNormal];
    sender.backgroundColor = nowActive
        ? [UIColor colorWithRed:0.18 green:0.78 blue:0.36 alpha:0.85]
        : [UIColor colorWithWhite:0.15 alpha:0.65];
}

%end

// #10 Always-On Display (OLED AOD по двойному тапу на экран блокировки)
%hook CSCoverSheetViewController

- (void)viewDidLoad {
    %orig;
    UITapGestureRecognizer *dblTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(st_toggleAOD)];
    dblTap.numberOfTapsRequired = 2;
    [self.view addGestureRecognizer:dblTap];
}

- (void)viewWillDisappear:(BOOL)animated {
    %orig;
    UIView *aod = [self.view viewWithTag:2610];
    [aod removeFromSuperview];
}

%new
- (void)st_toggleAOD {
    if (!kEnabled || !kAodEnabled) return;
    UIView *existing = [self.view viewWithTag:2610];
    if (existing) {
        [UIView animateWithDuration:0.2 animations:^{ existing.alpha = 0.0; } completion:^(BOOL f) { [existing removeFromSuperview]; }];
        return;
    }

    UIView *aod = [[UIView alloc] initWithFrame:self.view.bounds];
    aod.tag = 2610;
    aod.backgroundColor = [UIColor blackColor]; // Чистый OLED чёрный
    aod.alpha = 0.0;

    UITapGestureRecognizer *wakeTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(st_toggleAOD)];
    [aod addGestureRecognizer:wakeTap];

    NSDateFormatter *tf = [[NSDateFormatter alloc] init];
    tf.dateFormat = @"HH:mm";
    UILabel *timeLbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 140, aod.bounds.size.width, 74)];
    timeLbl.text = [tf stringFromDate:[NSDate date]];
    timeLbl.textAlignment = NSTextAlignmentCenter;
    timeLbl.font = [UIFont systemFontOfSize:64 weight:UIFontWeightThin];
    timeLbl.textColor = [UIColor colorWithWhite:0.55 alpha:1.0];
    [aod addSubview:timeLbl];

    double watts = 0, tempC = 0;
    NSInteger pct = 0;
    BOOL charging = NO;
    st_getBatteryStats(&watts, &tempC, &pct, &charging);

    UILabel *batLbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 218, aod.bounds.size.width, 24)];
    batLbl.text = [NSString stringWithFormat:@"%@ %ld%%", charging ? @"⚡" : @"🔋", (long)pct];
    batLbl.textAlignment = NSTextAlignmentCenter;
    batLbl.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    batLbl.textColor = [UIColor colorWithWhite:0.42 alpha:1.0];
    [aod addSubview:batLbl];

    [self.view addSubview:aod];
    [UIView animateWithDuration:0.3 animations:^{ aod.alpha = 1.0; }];
}

%end

// #95 Снег или Дождь на рабочем столе
%hook SBIconController

- (void)viewDidLayoutSubviews {
    %orig;
    CAEmitterLayer *oldLayer = nil;
    for (CALayer *sub in self.view.layer.sublayers) {
        if ([sub.name isEqualToString:@"STWeatherEmitter"]) {
            oldLayer = (CAEmitterLayer *)sub;
            break;
        }
    }

    BOOL lowPower = [NSProcessInfo processInfo].isLowPowerModeEnabled;
    if (!kEnabled || kWeatherMode == 0 || lowPower) {
        [oldLayer removeFromSuperlayer];
        return;
    }

    if (!oldLayer) {
        CAEmitterLayer *emitter = [CAEmitterLayer layer];
        emitter.name = @"STWeatherEmitter";
        emitter.emitterPosition = CGPointMake(self.view.bounds.size.width / 2.0, -10.0);
        emitter.emitterSize = CGSizeMake(self.view.bounds.size.width, 1.0);
        emitter.emitterShape = kCAEmitterLayerLine;

        CAEmitterCell *cell = [CAEmitterCell emitterCell];
        if (kWeatherMode == 1) {
            // Снег
            UIGraphicsBeginImageContextWithOptions(CGSizeMake(8, 8), NO, 0);
            [[UIColor whiteColor] setFill];
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(0, 0, 8, 8)] fill];
            UIImage *snowImg = UIGraphicsGetImageFromCurrentImageContext();
            UIGraphicsEndImageContext();

            cell.contents = (id)snowImg.CGImage;
            cell.birthRate = 18.0;
            cell.lifetime = 14.0;
            cell.velocity = 55.0;
            cell.velocityRange = 25.0;
            cell.yAcceleration = 8.0;
            cell.xAcceleration = 6.0;
            cell.scale = 0.45;
            cell.scaleRange = 0.25;
            cell.alphaSpeed = -0.05;
        } else {
            // Дождь
            UIGraphicsBeginImageContextWithOptions(CGSizeMake(2, 16), NO, 0);
            [[UIColor colorWithRed:0.75 green:0.88 blue:1.0 alpha:0.65] setFill];
            UIRectFill(CGRectMake(0, 0, 2, 16));
            UIImage *rainImg = UIGraphicsGetImageFromCurrentImageContext();
            UIGraphicsEndImageContext();

            cell.contents = (id)rainImg.CGImage;
            cell.birthRate = 55.0;
            cell.lifetime = 2.5;
            cell.velocity = 480.0;
            cell.velocityRange = 120.0;
            cell.yAcceleration = 220.0;
            cell.emissionLongitude = M_PI_2;
        }

        emitter.emitterCells = @[cell];
        [self.view.layer insertSublayer:emitter atIndex:1];
    } else {
        oldLayer.emitterPosition = CGPointMake(self.view.bounds.size.width / 2.0, -10.0);
        oldLayer.emitterSize = CGSizeMake(self.view.bounds.size.width, 1.0);
    }
}

%end

// #65 Свой оператор связи
%hook SBTelephonyManager

- (NSString *)operatorName {
    if (kEnabled && kSpoofDevice && kCustomCarrier.length > 0) {
        return kCustomCarrier;
    }
    return %orig;
}

%end

%end // SpringBoardHooks

// ============================================================================
// ГРУППА 2: Настройки (Подмена модели e.g. iPhone 100 и памяти e.g. 10 ТБ)
// ============================================================================
%group PreferencesHooks

%hook UITableViewCell

- (void)layoutSubviews {
    %orig;
    if (!kEnabled || !kSpoofDevice) return;
    NSString *title = self.textLabel.text;
    if (!title) return;

    if ([title isEqualToString:@"Название модели"] || [title isEqualToString:@"Model Name"]) {
        self.detailTextLabel.text = kCustomModel;
    } else if ([title isEqualToString:@"Ёмкость"] || [title isEqualToString:@"Capacity"]) {
        self.detailTextLabel.text = kCustomStorage;
    }
}

%end

%end // PreferencesHooks

// ============================================================================
// ГРУППА 3: Общие UIKit хуки (Статус-бар, Клавиатура, PiP, Шрифты, Устройство)
// ============================================================================
%group CommonHooks

// #36 Минималистичная батарея в статус-баре
%hook _UIBatteryView

- (void)layoutSubviews {
    %orig;
    UILabel *minLbl = [self viewWithTag:2636];
    if (!kEnabled || !kMinimalBattery) {
        [minLbl removeFromSuperview];
        for (CALayer *l in self.layer.sublayers) l.hidden = NO;
        return;
    }
    for (CALayer *l in self.layer.sublayers) {
        l.hidden = YES;
    }
    if (!minLbl) {
        minLbl = [[UILabel alloc] init];
        minLbl.tag = 2636;
        minLbl.textAlignment = NSTextAlignmentCenter;
        minLbl.font = [UIFont monospacedDigitSystemFontOfSize:13 weight:UIFontWeightHeavy];
        [self addSubview:minLbl];
    }
    minLbl.frame = CGRectInset(self.bounds, -4, 0);
    NSInteger pct = (NSInteger)round(self.chargePercent * 100.0);
    minLbl.text = [NSString stringWithFormat:@"%ld%%", (long)pct];

    if (self.chargingState == 1) {
        minLbl.textColor = [UIColor colorWithRed:0.20 green:0.85 blue:0.38 alpha:1.0];
    } else if ([NSProcessInfo processInfo].isLowPowerModeEnabled) {
        minLbl.textColor = [UIColor systemYellowColor];
    } else if (pct <= 20) {
        minLbl.textColor = [UIColor systemRedColor];
    } else {
        minLbl.textColor = [UIColor labelColor];
    }
}

%end

// #38 Зелёная точка вместо надписи VPN + #65 Оператор в статус-баре
%hook _UIStatusBarStringView

- (void)setText:(NSString *)text {
    if (kEnabled && text) {
        if (kVpnDot && [text isEqualToString:@"VPN"]) {
            %orig(@"●");
            self.textColor = [UIColor colorWithRed:0.20 green:0.88 blue:0.42 alpha:1.0];
            return;
        }
        if (kSpoofDevice && kCustomCarrier.length > 0 &&
            ([text containsString:@"MTS"] || [text containsString:@"МТС"] ||
             [text containsString:@"MegaFon"] || [text containsString:@"МегаФон"] ||
             [text containsString:@"Beeline"] || [text containsString:@"билайн"] ||
             [text containsString:@"Tele2"] || [text containsString:@"t2"])) {
            %orig(kCustomCarrier);
            return;
        }
    }
    %orig;
}

%end

// #65 Подмена UIDevice (iPhone 100)
%hook UIDevice

- (NSString *)model {
    if (kEnabled && kSpoofDevice && kCustomModel.length > 0) return kCustomModel;
    return %orig;
}

- (NSString *)localizedModel {
    if (kEnabled && kSpoofDevice && kCustomModel.length > 0) return kCustomModel;
    return %orig;
}

%end

// #68 Запись в буфер обмена и кнопка на клавиатуре
%hook UIPasteboard

- (void)setString:(NSString *)string {
    %orig;
    if (kEnabled && kClipboardManager && string.length > 0) {
        [STClipboardOverlay saveString:string];
    }
}

%end

%hook UIInputSetHostView

- (void)layoutSubviews {
    %orig;
    UIButton *clipBtn = [self viewWithTag:2668];
    if (!kEnabled || !kClipboardManager || self.bounds.size.height < 120) {
        [clipBtn removeFromSuperview];
        return;
    }
    if (!clipBtn) {
        clipBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        clipBtn.tag = 2668;
        [clipBtn setTitle:@"📋" forState:UIControlStateNormal];
        clipBtn.backgroundColor = [UIColor colorWithWhite:0.15 alpha:0.75];
        clipBtn.layer.cornerRadius = 14.0;
        clipBtn.layer.borderWidth = 0.6;
        clipBtn.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
        [clipBtn addTarget:[STClipboardOverlay class] action:@selector(toggleOverlay) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:clipBtn];
    }
    clipBtn.frame = CGRectMake(self.bounds.size.width - 42.0, 4.0, 34.0, 28.0);
}

%end

// #94 Принудительный режим Картинка в картинке (PiP)
%hook AVPlayerViewController

- (void)viewDidLoad {
    %orig;
    if (kEnabled && kForcedPiP) {
        self.allowsPictureInPicturePlayback = YES;
        if ([self respondsToSelector:@selector(setCanStartPictureInPictureAutomaticallyFromInline:)]) {
            self.canStartPictureInPictureAutomaticallyFromInline = YES;
        }
        [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:nil];
    }
}

- (void)setAllowsPictureInPicturePlayback:(BOOL)allows {
    if (kEnabled && kForcedPiP) {
        %orig(YES);
        return;
    }
    %orig;
}

%end

// #96 Кастомный шрифт (.ttf)
%hook UIFont

+ (UIFont *)systemFontOfSize:(CGFloat)fontSize {
    if (kEnabled && kCustomFontEnabled && kLoadedCustomFontName.length > 0) {
        UIFont *f = [UIFont fontWithName:kLoadedCustomFontName size:fontSize];
        if (f) return f;
    }
    return %orig;
}

+ (UIFont *)systemFontOfSize:(CGFloat)fontSize weight:(UIFontWeight)weight {
    if (kEnabled && kCustomFontEnabled && kLoadedCustomFontName.length > 0) {
        UIFont *f = [UIFont fontWithName:kLoadedCustomFontName size:fontSize];
        if (f) return f;
    }
    return %orig;
}

+ (UIFont *)boldSystemFontOfSize:(CGFloat)fontSize {
    if (kEnabled && kCustomFontEnabled && kLoadedCustomFontName.length > 0) {
        UIFont *f = [UIFont fontWithName:kLoadedCustomFontName size:fontSize];
        if (f) return f;
    }
    return %orig;
}

%end

%end // CommonHooks

// ============================================================================
// Уведомления и инициализация
// ============================================================================
static void st_prefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    st_loadPrefs();
    st_registerCustomFontIfNeeded();
    [STPerfHUD updateState];
}

static void st_testMagSafeNotification(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    [STMagSafePresenter showMagSafeAnimation];
}

%ctor {
    st_loadPrefs();
    st_registerCustomFontIfNeeded();

    NSString *bundleID = [NSBundle mainBundle].bundleIdentifier ?: @"";
    %init(CommonHooks);

    if ([bundleID isEqualToString:@"com.apple.springboard"]) {
        %init(SpringBoardHooks);

        [UIDevice currentDevice].batteryMonitoringEnabled = YES;
        __block UIDeviceBatteryState lastState = [UIDevice currentDevice].batteryState;
        [[NSNotificationCenter defaultCenter] addObserverForName:UIDeviceBatteryStateDidChangeNotification
                                                          object:nil
                                                           queue:[NSOperationQueue mainQueue]
                                                      usingBlock:^(NSNotification *note) {
            UIDeviceBatteryState current = [UIDevice currentDevice].batteryState;
            if (current == UIDeviceBatteryStateCharging && lastState != UIDeviceBatteryStateCharging) {
                [STMagSafePresenter showMagSafeAnimation];
            }
            lastState = current;
        }];

        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            NULL,
            st_testMagSafeNotification,
            CFSTR("com.shluzow.stweak/TestMagSafe"),
            NULL,
            CFNotificationSuspensionBehaviorDeliverImmediately
        );
    } else if ([bundleID isEqualToString:@"com.apple.Preferences"]) {
        %init(PreferencesHooks);
    }

    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        st_prefsChanged,
        CFSTR("com.shluzow.stweak/ReloadPrefs"),
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [STPerfHUD updateState];
    });
}
