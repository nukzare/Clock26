#import "C26RootListController.h"
#import <Preferences/PSSpecifier.h>
#import <QuartzCore/QuartzCore.h>
#import <spawn.h>

@implementation C26RootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

- (void)viewDidLoad {
    [super viewDidLoad];

    // Кнопка Respring в правом верхнем углу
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
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 240)];
    header.backgroundColor = [UIColor clearColor];

    // Карточка «экрана блокировки» для предпросмотра
    self.previewContainer = [[UIView alloc] initWithFrame:CGRectMake(16, 12, width - 32, 216)];
    self.previewContainer.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.previewContainer.layer.cornerRadius = 22.0;
    self.previewContainer.clipsToBounds = YES;

    // Градиентный фон как обои iOS 26
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.frame = CGRectMake(0, 0, 1000, 216);
    gradient.colors = @[
        (id)[UIColor colorWithRed:0.08 green:0.12 blue:0.28 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.22 green:0.10 blue:0.35 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.05 green:0.08 blue:0.18 alpha:1.0].CGColor
    ];
    [self.previewContainer.layer insertSublayer:gradient atIndex:0];

    // Дата сверху
    UILabel *dateLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 14, self.previewContainer.bounds.size.width, 20)];
    dateLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    dateLabel.text = @"Пятница, 18 декабря";
    dateLabel.textAlignment = NSTextAlignmentCenter;
    dateLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    dateLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.85];
    [self.previewContainer addSubview:dateLabel];

    // Часы предпросмотра
    self.previewClockLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 58, self.previewContainer.bounds.size.width, 70)];
    self.previewClockLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.previewClockLabel.text = @"09:41";
    self.previewClockLabel.textAlignment = NSTextAlignmentCenter;
    self.previewClockLabel.font = [UIFont systemFontOfSize:52 weight:UIFontWeightBold];
    self.previewClockLabel.textColor = [UIColor whiteColor];
    [self.previewContainer addSubview:self.previewClockLabel];

    [header addSubview:self.previewContainer];
    self.table.tableHeaderView = header;
}

- (void)updatePreview {
    NSUserDefaults *prefs = [[NSUserDefaults alloc] initWithSuiteName:@"com.shluzow.clock26"];
    BOOL enabled     = [prefs objectForKey:@"enabled"]     ? [prefs boolForKey:@"enabled"]     : YES;
    BOOL liquidGlass = [prefs objectForKey:@"liquidGlass"] ? [prefs boolForKey:@"liquidGlass"] : YES;
    CGFloat scaleX   = [prefs objectForKey:@"scaleX"]      ? [prefs floatForKey:@"scaleX"]     : 1.15;
    CGFloat stretchY = [prefs objectForKey:@"stretchY"]    ? [prefs floatForKey:@"stretchY"]   : 2.20;
    CGFloat glassAlpha = [prefs objectForKey:@"glassAlpha"] ? [prefs floatForKey:@"glassAlpha"] : 0.78;

    [UIView animateWithDuration:0.15 animations:^{
        if (!enabled) {
            self.previewClockLabel.transform = CGAffineTransformIdentity;
            self.previewClockLabel.alpha = 1.0;
            self.previewClockLabel.layer.shadowOpacity = 0.0;
            return;
        }

        // Масштабируем пропорционально, чтобы красиво влезало в мини-превью
        CGFloat previewScaleX = scaleX * 0.85;
        CGFloat previewStretchY = stretchY * 0.75;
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
        CFSTR("com.shluzow.clock26/ReloadPrefs"),
        NULL,
        NULL,
        YES
    );
}

- (void)respringDevice {
    pid_t pid;
    const char *args[] = {"sbreload", NULL};
    posix_spawn(&pid, "/var/jb/usr/bin/sbreload", NULL, NULL, (char *const *)args, NULL);
}

@end
