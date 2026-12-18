#import "STRootListController.h"
#import <Preferences/PSSpecifier.h>
#import <QuartzCore/QuartzCore.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <spawn.h>

@implementation STRootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

- (void)viewDidLoad {
    [super viewDidLoad];

    UIBarButtonItem *respringBtn = [[UIBarButtonItem alloc] initWithTitle:@"Respring"
                                                                    style:UIBarButtonItemStylePlain
                                                                   target:self
                                                                   action:@selector(respringDevice)];
    self.navigationItem.rightBarButtonItem = respringBtn;

    [self setupPreviewHeader];
    [self updatePreview];
}

- (void)setupPreviewHeader {
    CGFloat width = self.view.bounds.size.width;
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 260)];
    header.backgroundColor = [UIColor clearColor];

    self.previewContainer = [[UIView alloc] initWithFrame:CGRectMake(16, 12, width - 32, 236)];
    self.previewContainer.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.previewContainer.layer.cornerRadius = 24.0;
    self.previewContainer.clipsToBounds = YES;

    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = CGRectMake(0, 0, 1000, 236);
    gradient.colors = @[
        (id)[UIColor colorWithRed:0.07 green:0.11 blue:0.26 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.24 green:0.09 blue:0.38 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.04 green:0.07 blue:0.16 alpha:1.0].CGColor
    ];
    [self.previewContainer.layer insertSublayer:gradient atIndex:0];

    // Мини статус-бар предпросмотра
    self.previewCarrierLabel = [[UILabel alloc] initWithFrame:CGRectMake(16, 10, 150, 16)];
    self.previewCarrierLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
    self.previewCarrierLabel.textColor = [UIColor whiteColor];
    [self.previewContainer addSubview:self.previewCarrierLabel];

    self.previewVpnDot = [[UIView alloc] initWithFrame:CGRectMake(self.previewContainer.bounds.size.width - 68, 14, 8, 8)];
    self.previewVpnDot.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    self.previewVpnDot.layer.cornerRadius = 4.0;
    self.previewVpnDot.backgroundColor = [UIColor colorWithRed:0.20 green:0.88 blue:0.42 alpha:1.0];
    [self.previewContainer addSubview:self.previewVpnDot];

    self.previewBatteryStatusLabel = [[UILabel alloc] initWithFrame:CGRectMake(self.previewContainer.bounds.size.width - 56, 10, 42, 16)];
    self.previewBatteryStatusLabel.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin;
    self.previewBatteryStatusLabel.textAlignment = NSTextAlignmentRight;
    self.previewBatteryStatusLabel.font = [UIFont monospacedDigitSystemFontOfSize:11 weight:UIFontWeightBold];
    self.previewBatteryStatusLabel.textColor = [UIColor colorWithRed:0.20 green:0.88 blue:0.42 alpha:1.0];
    [self.previewContainer addSubview:self.previewBatteryStatusLabel];

    // Дата
    UILabel *dateLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 32, self.previewContainer.bounds.size.width, 18)];
    dateLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    dateLabel.text = @"Пятница, 18 декабря";
    dateLabel.textAlignment = NSTextAlignmentCenter;
    dateLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    dateLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.85];
    [self.previewContainer addSubview:dateLabel];

    // Часы
    self.previewClockLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 74, self.previewContainer.bounds.size.width, 64)];
    self.previewClockLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.previewClockLabel.text = @"09:41";
    self.previewClockLabel.textAlignment = NSTextAlignmentCenter;
    self.previewClockLabel.font = [UIFont systemFontOfSize:50 weight:UIFontWeightBold];
    self.previewClockLabel.textColor = [UIColor whiteColor];
    [self.previewContainer addSubview:self.previewClockLabel];

    // Батарея и ватты под часами
    self.previewBatterySubLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 196, self.previewContainer.bounds.size.width, 20)];
    self.previewBatterySubLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.previewBatterySubLabel.text = @"⚡ 88% • 18.4 Вт • 31.2°C";
    self.previewBatterySubLabel.textAlignment = NSTextAlignmentCenter;
    self.previewBatterySubLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    self.previewBatterySubLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.9];
    [self.previewContainer addSubview:self.previewBatterySubLabel];

    [header addSubview:self.previewContainer];
    self.table.tableHeaderView = header;
}

- (void)updatePreview {
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.shluzow.stweak"];
    BOOL enabled     = [prefs objectForKey:@"enabled"]     ? [prefs boolForKey:@"enabled"]     : YES;
    BOOL liquidGlass = [prefs objectForKey:@"liquidGlass"] ? [prefs boolForKey:@"liquidGlass"] : YES;
    CGFloat scaleX   = [prefs objectForKey:@"scaleX"]      ? [prefs floatForKey:@"scaleX"]     : 1.15;
    CGFloat stretchY = [prefs objectForKey:@"stretchY"]    ? [prefs floatForKey:@"stretchY"]   : 2.20;
    CGFloat glassAlpha = [prefs objectForKey:@"glassAlpha"] ? [prefs floatForKey:@"glassAlpha"] : 0.78;
    BOOL batUnder    = [prefs objectForKey:@"batteryWattsUnderClock"] ? [prefs boolForKey:@"batteryWattsUnderClock"] : YES;
    BOOL minBat      = [prefs objectForKey:@"minimalBattery"] ? [prefs boolForKey:@"minimalBattery"] : NO;
    BOOL vpnDot      = [prefs objectForKey:@"vpnDot"]      ? [prefs boolForKey:@"vpnDot"]      : YES;
    BOOL spoof       = [prefs objectForKey:@"spoofDevice"] ? [prefs boolForKey:@"spoofDevice"] : NO;
    NSString *car    = [prefs stringForKey:@"customCarrier"];

    self.previewCarrierLabel.text = (spoof && car.length > 0) ? car : @"S. Tweak";
    self.previewVpnDot.hidden = !vpnDot;
    self.previewBatteryStatusLabel.text = minBat ? @"88%" : @"🔋88%";
    self.previewBatterySubLabel.hidden = !(enabled && batUnder);

    [UIView animateWithDuration:0.15 animations:^{
        if (!enabled) {
            self.previewClockLabel.transform = CGAffineTransformIdentity;
            self.previewClockLabel.alpha = 1.0;
            self.previewClockLabel.layer.shadowOpacity = 0.0;
            return;
        }
        CGFloat previewScaleX = scaleX * 0.85;
        CGFloat previewStretchY = MIN(stretchY * 0.65, 2.3);
        self.previewClockLabel.transform = CGAffineTransformMakeScale(previewScaleX, previewStretchY);

        if (liquidGlass) {
            self.previewClockLabel.alpha = glassAlpha;
            self.previewClockLabel.layer.shadowColor = [UIColor whiteColor].CGColor;
            self.previewClockLabel.layer.shadowOffset = CGSizeMake(0, 0);
            self.previewClockLabel.layer.shadowRadius = 8.0;
            self.previewClockLabel.layer.shadowOpacity = 0.6;
        } else {
            self.previewClockLabel.alpha = 1.0;
            self.previewClockLabel.layer.shadowOpacity = 0.0;
        }
    }];
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    [super setPreferenceValue:value specifier:specifier];
    [self updatePreview];
    CFNotificationCenterPostNotification(
        CFNotificationCenterGetDarwinNotifyCenter(),
        CFSTR("com.shluzow.stweak/ReloadPrefs"),
        NULL,
        NULL,
        YES
    );
}

- (void)testMagSafeAnimation {
    CFNotificationCenterPostNotification(
        CFNotificationCenterGetDarwinNotifyCenter(),
        CFSTR("com.shluzow.stweak/TestMagSafe"),
        NULL,
        NULL,
        YES
    );
}

- (void)pickCustomFont {
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[UTTypeItem] asCopy:YES];
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSURL *src = urls.firstObject;
    if (!src) return;

    NSString *dir = @"/var/jb/var/mobile/Library/STweak";
    NSString *dst = [dir stringByAppendingPathComponent:@"custom.ttf"];
    NSFileManager *fm = [NSFileManager defaultManager];
    [fm createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    [fm removeItemAtPath:dst error:nil];
    [fm copyItemAtURL:src toURL:[NSURL fileURLWithPath:dst] error:nil];

    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.shluzow.stweak"];
    [prefs setBool:YES forKey:@"customFontEnabled"];
    [self reloadSpecifiers];

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Шрифт установлен"
                                                                   message:@"Шрифт скопирован! Сделайте Respring, чтобы применить его ко всей системе."
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Respring сейчас" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        [self respringDevice];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Позже" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)respringDevice {
    pid_t pid;
    const char *args[] = {"sbreload", NULL};
    posix_spawn(&pid, "/var/jb/usr/bin/sbreload", NULL, NULL, (char *const *)args, NULL);
}

@end
