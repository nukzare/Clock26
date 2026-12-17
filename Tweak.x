#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

@interface CSProminentTimeView : UIView
@property (nonatomic, strong) UILabel *textLabel;
- (void)c26_applyStyle;
@end

// Настройки внешнего вида (можно менять и пересобирать)
static const CGFloat kStretchY = 2.15;      // Коэффициент растяжения по вертикали
static const CGFloat kScaleX   = 1.05;      // Лёгкое расширение по ширине
static const CGFloat kOffsetY  = 85.0;      // Смещение вниз, чтобы не налезать на дату
static const CGFloat kGlassAlpha = 0.78;    // Прозрачность «стекла» (0.0 - 1.0)

%hook CSProminentTimeView

- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        [self c26_applyStyle];
    }
}

- (void)layoutSubviews {
    %orig;
    [self c26_applyStyle];
}

%new
- (void)c26_applyStyle {
    // Отключаем обрезку границ, чтобы растянутые цифры не срезались сверху и снизу
    self.clipsToBounds = NO;
    if (self.superview) {
        self.superview.clipsToBounds = NO;
    }

    // Собираем трансформацию: сдвиг вниз + вертикальное растяжение
    CGAffineTransform scale = CGAffineTransformMakeScale(kScaleX, kStretchY);
    CGAffineTransform translate = CGAffineTransformMakeTranslation(0, kOffsetY);
    CGAffineTransform finalTransform = CGAffineTransformConcat(scale, translate);

    // Проверяем, чтобы не вызывать лишний цикл перерисовки
    if (!CGAffineTransformEqualToTransform(self.transform, finalTransform)) {
        self.transform = finalTransform;
    }

    // Эффект Liquid Glass: полупрозрачность + мягкий световой контур
    self.alpha = kGlassAlpha;
    self.layer.shadowColor = [UIColor whiteColor].CGColor;
    self.layer.shadowOffset = CGSizeMake(0, 0);
    self.layer.shadowRadius = 10.0;
    self.layer.shadowOpacity = 0.55;
    self.layer.masksToBounds = NO;
}

%end
