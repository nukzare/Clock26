#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreGraphics/CoreGraphics.h>
#import <objc/runtime.h>
#import <dlfcn.h>

// ============================================================================
// Объявления системных классов iOS 16
// ============================================================================
@interface CSProminentTimeView : UIView
@end

@interface CSCoverSheetViewController : UIViewController
@end

@interface CCUIModularControlCenterOverlayViewController : UIViewController
@end

@interface CCUIBaseSliderView : UIControl
@property (nonatomic, assign) float value;
@end

@interface SBLockHardwareButtonActions : NSObject
@end

@interface AVPlayerViewController : UIViewController
@property (nonatomic, assign) BOOL allowsPictureInPicturePlayback;
@end

// ============================================================================
// Настройки S. Tweak (com.shluzow.stweak)
// ============================================================================
static NSString * const kSuiteName = @"com.shluzow.stweak";

static BOOL    kEnabled               = YES;
static BOOL    kLiquidGlass           = YES;
static CGFloat kScaleX                = 1.0;
static CGFloat kStretchY              = 1.45;
static CGFloat kOffsetY               = 0.0;
static CGFloat kGlassAlpha            = 0.88;
static BOOL    kBatteryWattsUnderClock = YES;

static BOOL    kAodEnabled            = YES;
static BOOL    kCcVpnButton           = YES;
static BOOL    kVpnLongPress          = NO;
static BOOL    kVpnDot                = YES;
static BOOL    kCcSliderPercent       = YES;
static BOOL    kMagSafeAnim           = YES;
static BOOL    kForcedPiP             = YES;
static BOOL    kFpsHud                = NO;

static NSHashTable<UIView *> *gClockViews = nil;
static BOOL gApplyingClockTransform = NO;

static BOOL st_boolPref(NSUserDefaults *p, NSArray<NSString *> *keys, BOOL defVal) {
    for (NSString *k in keys) {
        if ([p objectForKey:k] != nil) return [p boolForKey:k];
    }
    return defVal;
}

static CGFloat st_floatPref(NSUserDefaults *p, NSArray<NSString *> *keys, CGFloat defVal) {
    for (NSString *k in keys) {
        if ([p objectForKey:k] != nil) return [p floatForKey:k];
    }
    return defVal;
}

static void st_loadPrefs(void) {
    NSUserDefaults *p = [[NSUserDefaults alloc] initWithSuiteName:kSuiteName];
    kEnabled                = st_boolPref(p,  @[@"enabled"], YES);
    kLiquidGlass            = st_boolPref(p,  @[@"liquidGlass", @"clockGlass"], YES);
    kScaleX                 = st_floatPref(p, @[@"scaleX", @"clockScaleX"], 1.0);
    kStretchY               = st_floatPref(p, @[@"stretchY", @"clockStretchY", @"scaleY"], 1.45);
    kOffsetY                = st_floatPref(p, @[@"offsetY", @"clockOffsetY", @"yOffset"], 0.0);
    kGlassAlpha             = st_floatPref(p, @[@"glassAlpha", @"clockAlpha"], 0.88);
    kBatteryWattsUnderClock = st_boolPref(p,  @[@"batteryWattsUnderClock", @"batteryUnderClock"], YES);

    kAodEnabled             = st_boolPref(p,  @[@"aodEnabled", @"enableAOD", @"aod"], YES);
    kCcVpnButton            = st_boolPref(p,  @[@"ccVpnButton", @"vpnButton"], YES);
    kVpnLongPress           = st_boolPref(p,  @[@"vpnLongPress"], NO);
    kVpnDot                 = st_boolPref(p,  @[@"vpnDot"], YES);
    kCcSliderPercent        = st_boolPref(p,  @[@"ccSliderPercent"], YES);
    kMagSafeAnim            = st_boolPref(p,  @[@"magSafeAnim"], YES);
    kForcedPiP              = st_boolPref(p,  @[@"forcedPiP"], YES);
    kFpsHud                 = st_boolPref(p,  @[@"fpsHud"], NO);

    if (kScaleX < 0.4) kScaleX = 0.4;
    if (kStretchY < 0.4) kStretchY = 0.4;
    if (kGlassAlpha < 0.15) kGlassAlpha = 0.15;
}

// ============================================================================
// Хелперы VPN (Happ URL-схемы и проверка активного туннеля)
// ============================================================================
static BOOL st_isVPNConnected(void) {
    static CFDictionaryRef (*fnCopyProxy)(void) = NULL;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        void *handle = dlopen("/System/Library/Frameworks/CFNetwork.framework/CFNetwork", RTLD_LAZY);
        if (handle) {
            fnCopyProxy = (CFDictionaryRef (*)(void))dlsym(handle, "CFNetworkCopySystemProxySettings");
        }
    });
    if (!fnCopyProxy) return NO;

    CFDictionaryRef ref = fnCopyProxy();
    if (!ref) return NO;
    NSDictionary *dict = (__bridge_transfer NSDictionary *)ref;
    NSDictionary *scoped = dict[@"__SCOPED__"];
    if (![scoped isKindOfClass:[NSDictionary class]]) return NO;

    for (NSString *key in scoped.allKeys) {
        if ([key hasPrefix:@"tap"] || [key hasPrefix:@"tun"] ||
            [key hasPrefix:@"ppp"] || [key hasPrefix:@"ipsec"] ||
            [key hasPrefix:@"utun"]) {
            NSDictionary *iface = scoped[key];
            if ([iface isKindOfClass:[NSDictionary class]] && iface.count > 0) {
                return YES;
            }
        }
    }
    return NO;
}

static void st_openHappScheme(NSString *schemeURL) {
    NSURL *url = [NSURL URLWithString:schemeURL];
    if (!url) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        UIImpactFeedbackGenerator *haptic = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
        [haptic impactOccurred];

        // 1. Основной способ для SpringBoard на iOS 16: LSApplicationWorkspace
        Class wsClass = NSClassFromString(@"LSApplicationWorkspace");
        SEL defaultSel = NSSelectorFromString(@"defaultWorkspace");
        if (wsClass && [wsClass respondsToSelector:defaultSel]) {
            id (*getWs)(id, SEL) = (id (*)(id, SEL))[wsClass methodForSelector:defaultSel];
            id ws = getWs(wsClass, defaultSel);
            if (ws) {
                SEL openOptsSel = NSSelectorFromString(@"openURL:withOptions:");
                if ([ws respondsToSelector:openOptsSel]) {
                    BOOL (*openOpts)(id, SEL, NSURL *, NSDictionary *) =
                        (BOOL (*)(id, SEL, NSURL *, NSDictionary *))[ws methodForSelector:openOptsSel];
                    NSDictionary *opts = @{
                        @"FBSOpenApplicationOptionKeyUnlockDevice": @YES,
                        @"FBSOpenApplicationOptionKeyPromptUnlockDevice": @YES
                    };
                    if (openOpts(ws, openOptsSel, url, opts)) {
                        return;
                    }
                }
                SEL openSimpleSel = NSSelectorFromString(@"openURL:");
                if ([ws respondsToSelector:openSimpleSel]) {
                    BOOL (*openSimple)(id, SEL, NSURL *) =
                        (BOOL (*)(id, SEL, NSURL *))[ws methodForSelector:openSimpleSel];
                    if (openSimple(ws, openSimpleSel, url)) {
                        return;
                    }
                }
            }
        }

        // 2. Запасной способ: SpringBoard applicationOpenURL:
        UIApplication *app = [UIApplication sharedApplication];
        SEL sbOpenSel = NSSelectorFromString(@"applicationOpenURL:");
        if ([app respondsToSelector:sbOpenSel]) {
            void (*sbOpen)(id, SEL, NSURL *) = (void (*)(id, SEL, NSURL *))[app methodForSelector:sbOpenSel];
            sbOpen(app, sbOpenSel, url);
            return;
        }

        // 3. Стандартный UIApplication fallback
        [app openURL:url options:@{} completionHandler:nil];
    });
}

static void st_toggleHappVPN(void) {
    st_openHappScheme(@"happ://toggle");
}

// ============================================================================
// Чистый AOD 1в1 как на iPhone 15+ (только дата и время на чёрном OLED)
// ============================================================================
@interface STAODViewController : UIViewController
@property (nonatomic, strong) UIView *clockContainer;
@property (nonatomic, strong) UILabel *dateLabel;
@property (nonatomic, strong) UILabel *timeLabel;
@property (nonatomic, strong) NSTimer *clockTimer;
@property (nonatomic, assign) NSInteger driftTick;
@property (nonatomic, copy) void (^onDismiss)(void);
@end

@implementation STAODViewController

- (BOOL)_canShowWhileLocked {
    return YES;
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (BOOL)prefersHomeIndicatorAutoHidden {
    return YES;
}

- (UIRectEdge)preferredScreenEdgesDeferringSystemGestures {
    return UIRectEdgeAll;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];

    self.clockContainer = [[UIView alloc] init];
    self.clockContainer.backgroundColor = [UIColor clearColor];
    [self.view addSubview:self.clockContainer];

    // Дата (как на iPhone 15+ AOD)
    self.dateLabel = [[UILabel alloc] init];
    self.dateLabel.textAlignment = NSTextAlignmentCenter;
    self.dateLabel.font = [UIFont systemFontOfSize:20.0 weight:UIFontWeightMedium];
    self.dateLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.52];
    [self.clockContainer addSubview:self.dateLabel];

    // Время (крупное, тонко-приглушённое, без лишних элементов)
    UIFont *baseTimeFont = [UIFont systemFontOfSize:92.0 weight:UIFontWeightBold];
    UIFontDescriptor *roundedDesc = [baseTimeFont.fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignRounded];
    self.timeLabel = [[UILabel alloc] init];
    self.timeLabel.textAlignment = NSTextAlignmentCenter;
    self.timeLabel.font = roundedDesc ? [UIFont fontWithDescriptor:roundedDesc size:92.0] : baseTimeFont;
    self.timeLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.68];
    [self.clockContainer addSubview:self.timeLabel];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleWakeTap)];
    [self.view addGestureRecognizer:tap];

    [self updateTimeText];
    __weak typeof(self) weakSelf = self;
    self.clockTimer = [NSTimer scheduledTimerWithTimeInterval:15.0 repeats:YES block:^(NSTimer *timer) {
        [weakSelf updateTimeText];
        weakSelf.driftTick++;
        if (weakSelf.driftTick % 4 == 0) {
            [weakSelf applyBurnInDrift];
        }
    }];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect b = self.view.bounds;
    CGFloat topY = MAX(68.0, self.view.safeAreaInsets.top + 38.0);
    self.clockContainer.bounds = CGRectMake(0, 0, b.size.width, 150.0);
    self.clockContainer.center = CGPointMake(b.size.width / 2.0, topY + 75.0);

    self.dateLabel.frame = CGRectMake(16.0, 0.0, b.size.width - 32.0, 28.0);
    self.timeLabel.frame = CGRectMake(12.0, 26.0, b.size.width - 24.0, 108.0);
}

- (void)updateTimeText {
    NSDate *now = [NSDate date];
    NSLocale *ru = [NSLocale localeWithLocaleIdentifier:@"ru_RU"];

    NSDateFormatter *timeFmt = [[NSDateFormatter alloc] init];
    timeFmt.locale = ru;
    timeFmt.dateFormat = @"HH:mm";
    self.timeLabel.text = [timeFmt stringFromDate:now];

    NSDateFormatter *dateFmt = [[NSDateFormatter alloc] init];
    dateFmt.locale = ru;
    dateFmt.dateFormat = @"EEEE, d MMMM";
    self.dateLabel.text = [dateFmt stringFromDate:now];
}

- (void)applyBurnInDrift {
    static const CGFloat offsets[4][2] = {{0, 0}, {3, 2}, {-3, 4}, {2, -2}};
    NSInteger idx = (self.driftTick / 4) % 4;
    [UIView animateWithDuration:1.2 animations:^{
        self.clockContainer.transform = CGAffineTransformMakeTranslation(offsets[idx][0], offsets[idx][1]);
    }];
}

- (void)handleWakeTap {
    if (self.onDismiss) {
        self.onDismiss();
    }
}

- (void)dealloc {
    [self.clockTimer invalidate];
    self.clockTimer = nil;
}

@end

@interface STAODManager : NSObject
@property (nonatomic, strong) UIWindow *aodWindow;
@property (nonatomic, strong) STAODViewController *aodVC;
@property (nonatomic, assign) CGFloat savedBrightness;
@property (nonatomic, assign) BOOL isActive;
+ (instancetype)shared;
- (void)showAOD;
- (void)hideAOD;
@end

@implementation STAODManager

+ (instancetype)shared {
    static STAODManager *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[STAODManager alloc] init];
    });
    return inst;
}

- (UIWindowScene *)activeWindowScene {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] &&
            scene.activationState == UISceneActivationStateForegroundActive) {
            return (UIWindowScene *)scene;
        }
    }
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            return (UIWindowScene *)scene;
        }
    }
    return nil;
}

- (void)showAOD {
    if (self.isActive || !kEnabled || !kAodEnabled) return;
    self.isActive = YES;

    dispatch_async(dispatch_get_main_queue(), ^{
        self.savedBrightness = [UIScreen mainScreen].brightness;
        [UIScreen mainScreen].brightness = 0.10;
        [UIApplication sharedApplication].idleTimerDisabled = YES;

        UIWindowScene *scene = [self activeWindowScene];
        if (scene) {
            self.aodWindow = [[UIWindow alloc] initWithWindowScene:scene];
            self.aodWindow.frame = scene.coordinateSpace.bounds;
        } else {
            self.aodWindow = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
        }

        // Окно выше статус-бара, кнопок фонарика/камеры, уведомлений и полоски Home Bar
        self.aodWindow.windowLevel = UIWindowLevelAlert + 5000.0;
        self.aodWindow.backgroundColor = [UIColor blackColor];
        self.aodWindow.alpha = 0.0;

        self.aodVC = [[STAODViewController alloc] init];
        __weak typeof(self) weakSelf = self;
        self.aodVC.onDismiss = ^{
            [weakSelf hideAOD];
        };

        self.aodWindow.rootViewController = self.aodVC;
        self.aodWindow.hidden = NO;

        [UIView animateWithDuration:0.25 animations:^{
            self.aodWindow.alpha = 1.0;
        }];
    });
}

- (void)hideAOD {
    if (!self.isActive) return;
    self.isActive = NO;

    dispatch_async(dispatch_get_main_queue(), ^{
        [UIScreen mainScreen].brightness = MAX(0.05, self.savedBrightness);
        [UIApplication sharedApplication].idleTimerDisabled = NO;

        UIWindow *win = self.aodWindow;
        [self.aodVC.clockTimer invalidate];
        self.aodVC.clockTimer = nil;

        [UIView animateWithDuration:0.18 animations:^{
            win.alpha = 0.0;
        } completion:^(BOOL finished) {
            win.hidden = YES;
            win.rootViewController = nil;
            if (self.aodWindow == win) {
                self.aodWindow = nil;
                self.aodVC = nil;
            }
        }];
    });
}

@end

// ============================================================================
// Хелперы растянутых часов (исправленное смещение offsetY + Liquid Glass)
// ============================================================================
static CGAffineTransform st_makeClockTransform(void) {
    // Сначала масштабирование, затем чистый перенос по Y в координатах экрана
    CGAffineTransform scale = CGAffineTransformMakeScale(kScaleX, kStretchY);
    CGAffineTransform trans = CGAffineTransformMakeTranslation(0.0, kOffsetY);
    return CGAffineTransformConcat(scale, trans);
}

static void st_updateBatteryLabelForClock(UIView *clockView) {
    UIView *parent = clockView.superview;
    if (!parent) return;

    static const NSInteger kBatTag = 88421;
    UILabel *batLbl = [parent viewWithTag:kBatTag];

    if (!kEnabled || !kBatteryWattsUnderClock) {
        batLbl.hidden = YES;
        return;
    }

    if (!batLbl) {
        batLbl = [[UILabel alloc] init];
        batLbl.tag = kBatTag;
        batLbl.textAlignment = NSTextAlignmentCenter;
        batLbl.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightSemibold];
        batLbl.textColor = [UIColor colorWithWhite:1.0 alpha:0.86];
        batLbl.layer.shadowColor = [UIColor blackColor].CGColor;
        batLbl.layer.shadowOpacity = 0.35;
        batLbl.layer.shadowRadius = 4.0;
        batLbl.layer.shadowOffset = CGSizeZero;
        [parent addSubview:batLbl];
    }

    [UIDevice currentDevice].batteryMonitoringEnabled = YES;
    int pct = (int)roundf([UIDevice currentDevice].batteryLevel * 100.0f);
    if (pct < 0) pct = 0;
    UIDeviceBatteryState st = [UIDevice currentDevice].batteryState;
    if (st == UIDeviceBatteryStateCharging) {
        batLbl.text = [NSString stringWithFormat:@"⚡ %d%% • Зарядка", pct];
    } else if (st == UIDeviceBatteryStateFull) {
        batLbl.text = @"⚡ 100% • Заряжено";
    } else {
        batLbl.text = [NSString stringWithFormat:@"%d%%", pct];
    }

    batLbl.hidden = NO;
    CGRect cf = clockView.frame;
    batLbl.frame = CGRectMake(0.0, CGRectGetMaxY(cf) + 6.0, parent.bounds.size.width, 20.0);
}

static void st_applyClockStyle(UIView *clockView) {
    if (!clockView) return;

    // Отключаем обрезку у контейнеров, чтобы часы свободно двигались вверх и вниз
    UIView *p = clockView;
    for (int i = 0; i < 4 && p; i++) {
        p.clipsToBounds = NO;
        p.layer.masksToBounds = NO;
        p = p.superview;
    }

    gApplyingClockTransform = YES;
    if (kEnabled) {
        clockView.transform = st_makeClockTransform();
        clockView.alpha = kLiquidGlass ? kGlassAlpha : 1.0;
        if (kLiquidGlass) {
            clockView.layer.shadowColor = [UIColor whiteColor].CGColor;
            clockView.layer.shadowOpacity = 0.42;
            clockView.layer.shadowRadius = 9.0;
            clockView.layer.shadowOffset = CGSizeZero;
        } else {
            clockView.layer.shadowOpacity = 0.0;
        }
    } else {
        clockView.transform = CGAffineTransformIdentity;
        clockView.alpha = 1.0;
        clockView.layer.shadowOpacity = 0.0;
    }
    gApplyingClockTransform = NO;

    st_updateBatteryLabelForClock(clockView);
}

// ============================================================================
// Хелпер плитки VPN в Пункте управления (совместима с CC26 и CCAster)
// ============================================================================
@interface STCCVPNButton : UIButton
@property (nonatomic, strong) UIView *statusDot;
@property (nonatomic, strong) UILabel *titleLbl;
- (void)refreshStatus;
@end

@implementation STCCVPNButton

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor colorWithWhite:0.12 alpha:0.65];
        self.layer.cornerRadius = 15.0;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 0.8;
        self.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.22].CGColor;
        self.layer.zPosition = 999.0;

        self.statusDot = [[UIView alloc] initWithFrame:CGRectMake(12.0, 10.5, 9.0, 9.0)];
        self.statusDot.layer.cornerRadius = 4.5;
        self.statusDot.userInteractionEnabled = NO;
        [self addSubview:self.statusDot];

        self.titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(26.0, 0.0, frame.size.width - 34.0, frame.size.height)];
        self.titleLbl.text = @"VPN";
        self.titleLbl.textColor = [UIColor whiteColor];
        self.titleLbl.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightBold];
        self.titleLbl.textAlignment = NSTextAlignmentCenter;
        self.titleLbl.userInteractionEnabled = NO;
        [self addSubview:self.titleLbl];

        [self addTarget:self action:@selector(handleTap) forControlEvents:UIControlEventTouchUpInside];

        UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
        lp.minimumPressDuration = 0.55;
        [self addGestureRecognizer:lp];

        [self refreshStatus];
    }
    return self;
}

- (void)refreshStatus {
    BOOL on = st_isVPNConnected();
    if (on) {
        self.statusDot.backgroundColor = [UIColor colorWithRed:0.18 green:0.88 blue:0.46 alpha:1.0];
        self.layer.borderColor = [UIColor colorWithRed:0.18 green:0.88 blue:0.46 alpha:0.65].CGColor;
    } else {
        self.statusDot.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.35];
        self.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.22].CGColor;
    }
}

- (void)handleTap {
    [UIView animateWithDuration:0.08 animations:^{
        self.transform = CGAffineTransformMakeScale(0.92, 0.92);
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.14 animations:^{
            self.transform = CGAffineTransformIdentity;
        }];
    }];

    st_toggleHappVPN();

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self refreshStatus];
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self refreshStatus];
    });
}

- (void)handleLongPress:(UILongPressGestureRecognizer *)gr {
    if (gr.state == UIGestureRecognizerStateBegan) {
        st_openHappScheme(@"happ://open");
    }
}

@end

// ============================================================================
// ХУКИ SPRINGBOARD
// ============================================================================
%group SpringBoardHooks

// 1. Растянутые часы + рабочее смещение вверх/вниз (offsetY)
%hook CSProminentTimeView

- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        if (!gClockViews) gClockViews = [NSHashTable weakObjectsHashTable];
        [gClockViews addObject:self];
        st_applyClockStyle(self);
    }
}

- (void)layoutSubviews {
    %orig;
    st_applyClockStyle(self);
}

- (void)setTransform:(CGAffineTransform)transform {
    if (kEnabled && !gApplyingClockTransform) {
        %orig(st_makeClockTransform());
        return;
    }
    %orig;
}

%end

// 2. Активация чистого iPhone 15+ AOD двойным тапом на экране блокировки
%hook CSCoverSheetViewController

- (void)viewDidLoad {
    %orig;
    UITapGestureRecognizer *aodTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(st_handleAODDoubleTap:)];
    aodTap.numberOfTapsRequired = 2;
    aodTap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:aodTap];
}

- (void)viewWillDisappear:(BOOL)animated {
    %orig;
    [[STAODManager shared] hideAOD];
}

%new
- (void)st_handleAODDoubleTap:(UITapGestureRecognizer *)gr {
    if (!kEnabled || !kAodEnabled) return;
    [[STAODManager shared] showAOD];
}

%end

// 3. Рабочая кнопка VPN (happ://toggle) в Пункте управления
%hook CCUIModularControlCenterOverlayViewController

- (void)viewDidLayoutSubviews {
    %orig;
    static const NSInteger kVpnBtnTag = 992601;
    STCCVPNButton *btn = (STCCVPNButton *)[self.view viewWithTag:kVpnBtnTag];

    if (!kEnabled || !kCcVpnButton) {
        [btn removeFromSuperview];
        return;
    }

    if (!btn) {
        btn = [[STCCVPNButton alloc] initWithFrame:CGRectMake(0, 0, 86.0, 30.0)];
        btn.tag = kVpnBtnTag;
        [self.view addSubview:btn];
    }

    CGFloat topInset = MAX(42.0, self.view.safeAreaInsets.top + 4.0);
    btn.frame = CGRectMake((self.view.bounds.size.width - 86.0) / 2.0, topInset, 86.0, 30.0);
    [self.view bringSubviewToFront:btn];
    [btn refreshStatus];
}

- (void)viewWillAppear:(BOOL)animated {
    %orig;
    STCCVPNButton *btn = (STCCVPNButton *)[self.view viewWithTag:992601];
    [btn refreshStatus];
}

%end

// 4. Удержание кнопки питания для переключения VPN (если включено в настройках)
%hook SBLockHardwareButtonActions

- (void)performLongPressActions {
    if (kEnabled && kVpnLongPress) {
        st_toggleHappVPN();
        return;
    }
    %orig;
}

%end

// 5. Проценты на слайдерах яркости и громкости в Пункте управления
%hook CCUIBaseSliderView

- (void)layoutSubviews {
    %orig;
    static const NSInteger kPctTag = 992610;
    UILabel *lbl = (UILabel *)[self viewWithTag:kPctTag];

    if (!kEnabled || !kCcSliderPercent) {
        [lbl removeFromSuperview];
        return;
    }

    if (!lbl) {
        lbl = [[UILabel alloc] init];
        lbl.tag = kPctTag;
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.font = [UIFont systemFontOfSize:13.0 weight:UIFontWeightBold];
        lbl.textColor = [UIColor colorWithWhite:1.0 alpha:0.92];
        lbl.userInteractionEnabled = NO;
        lbl.layer.shadowColor = [UIColor blackColor].CGColor;
        lbl.layer.shadowOpacity = 0.4;
        lbl.layer.shadowRadius = 3.0;
        lbl.layer.shadowOffset = CGSizeZero;
        [self addSubview:lbl];
    }

    int pct = (int)roundf(MAX(0.0f, MIN(1.0f, self.value)) * 100.0f);
    lbl.text = [NSString stringWithFormat:@"%d%%", pct];
    lbl.frame = CGRectMake(0.0, 12.0, self.bounds.size.width, 20.0);
    [self bringSubviewToFront:lbl];
}

%end

%end // SpringBoardHooks

// ============================================================================
// ХУКИ ПРИЛОЖЕНИЙ (Принудительный PiP)
// ============================================================================
%group AppHooks

%hook AVPlayerViewController

- (BOOL)allowsPictureInPicturePlayback {
    if (kEnabled && kForcedPiP) return YES;
    return %orig;
}

%end

%end // AppHooks

// ============================================================================
// Инициализация и живое обновление настроек
// ============================================================================
static void st_prefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    st_loadPrefs();
    dispatch_async(dispatch_get_main_queue(), ^{
        for (UIView *cv in gClockViews) {
            st_applyClockStyle(cv);
        }
    });
}

%ctor {
    st_loadPrefs();

    NSString *bundleID = [NSBundle mainBundle].bundleIdentifier ?: @"";
    if ([bundleID isEqualToString:@"com.apple.springboard"]) {
        %init(SpringBoardHooks);
    } else {
        %init(AppHooks);
    }

    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        st_prefsChanged,
        CFSTR("com.shluzow.stweak/ReloadPrefs"),
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );
}
