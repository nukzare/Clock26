#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

@interface CSProminentTimeView : UIView
- (void)c26_applyStyle;
@end

static BOOL kEnabled = YES;
static BOOL kLiquidGlass = YES;
static CGFloat kScaleX = 1.15;
static CGFloat kStretchY = 2.20;
static CGFloat kOffsetY = 85.0;
static CGFloat kGlassAlpha = 0.78;

static void loadPrefs() {
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.shluzow.clock26"];
    kEnabled     = [prefs objectForKey:@"enabled"]     ? [prefs boolForKey:@"enabled"]     : YES;
    kLiquidGlass = [prefs objectForKey:@"liquidGlass"] ? [prefs boolForKey:@"liquidGlass"] : YES;
    kScaleX      = [prefs objectForKey:@"scaleX"]      ? [prefs floatForKey:@"scaleX"]     : 1.15;
    kStretchY    = [prefs objectForKey:@"stretchY"]    ? [prefs floatForKey:@"stretchY"]   : 2.20;
    kOffsetY     = [prefs objectForKey:@"offsetY"]     ? [prefs floatForKey:@"offsetY"]    : 85.0;
    kGlassAlpha  = [prefs objectForKey:@"glassAlpha"]  ? [prefs floatForKey:@"glassAlpha"] : 0.78;
}

static void prefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    loadPrefs();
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
