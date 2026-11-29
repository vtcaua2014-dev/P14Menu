//
//  P14Menu.m
//  SurfVT14
//
//  Versão reorganizada e mais robusta do menu original.
//  4 módulos:
//    - LiveSplit  (código embutido, ex-LiveTimer.m)
//    - Chrono     (código embutido, ex-P14Chrono.m / FZxc)
//    - Floating Clock (código embutido, ex-FloatingTimer.m)
//    - IOSTimer      (código embutido, ex-IOSTimer.m; fonte DS-Digital embutida via DSDigital.h)
//    - FPS Counter   (novo módulo embutido: contador de FPS arrastável, independente dos outros)
//    - PiP Float     (código embutido, ex-PiPFloat.m; não liga sozinho — só via Ativar/Desativar)
//    - VTimer        (novo módulo embutido: cronômetro com botões + toques, menu de
//                      cor de fundo/cor da fonte/8 fontes/foto de fundo; não liga sozinho)
//    - Satella    (botão "Instalar": abre o link do Satella_Jailed.dylib)
//
//  Ícone SurfVT14 embutido em Base64 (P14IconBase64). Se o Base64 ficar vazio,
//  usa um SF Symbol como fallback.
//
//  Exemplo de compilação:
//  clang -arch arm64 -isysroot $(xcrun --sdk iphoneos --show-sdk-path) \
//    -miphoneos-version-min=13.0 -fobjc-arc -dynamiclib \
//    -framework UIKit -framework Foundation \
//    -framework CoreGraphics -framework QuartzCore \
//    -install_name @rpath/P14Menu.dylib -o P14Menu.dylib P14Menu.m
//

#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <mach-o/dyld.h>
#import <PhotosUI/PhotosUI.h>
#import <Photos/Photos.h>
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

#pragma mark - Configuração

static NSString *const P14IconBase64 = @"/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAsICAoIBwsKCQoNDAsNERwSEQ8PESIZGhQcKSQrKigkJyctMkA3LTA9MCcnOEw5PUNFSElIKzZPVU5GVEBHSEX/2wBDAQwNDREPESESEiFFLicuRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUVFRUX/wAARCABAAEADASIAAhEBAxEB/8QAHAAAAgIDAQEAAAAAAAAAAAAABgcABQEDBAII/8QAMRAAAQMDAgQEBAYDAAAAAAAAAQIDBAAFEQYSEyExUSJBcYEHYZGxFCNCUqHBJVNi/8QAFwEBAQEBAAAAAAAAAAAAAAAAAAECA//EAB4RAAMAAgMAAwAAAAAAAAAAAAABAhExAyFBQlGB/9oADAMBAAIRAxEAPwBW1KlZrYIKzir/AE3pC46kc3MJDMUHCpDg8PoB5mmnZfhxYLclKn2DPeHVcg+H2SOX1zUAjcVivpOW5Y7BD40pMKEwOhLaU5+QAGSfSga7aysNx3NxtOJnt/7X0JaB9ORV9q1M1bxKyVJvQpaxRFebbGeSqTb4K4eOameNxU4+RIBHpzodq3FR1SwHLWyVeaUsab7duE8rbGZTxHcHmoZ5AetUVH8rTCtN6bY1LZLq66pxDaloU2ANiuue+DisEGDGdaiMoZYQltpsbUoSMACuLUmo7lbLYFWeCqXIWSCsDcGh3KRzNUGkZN21THffkLZgxI48UrZneepABOOQ5k5q5sbDd5CvwWo2HFjKg2hhKlpRnAKhu5Z/unRRQ3G43KZOVJubzzkk/qfHNPyAPT2rSJ8tJyJCx702rq0xJV+Bjajt0uapzh8F5pG1HPxFXM4xz5d8ChbXekY1gRAEd4yJstZSGmmQgEAc8AE+ZGK0rpaYTa0Dke/PpacbkYcBSQlWMEGqimXZPhSl2AX77OXEf28QsNbSW0d1Z8+R+lLZzZxF8Ikt7jtJ648q1XJVpKnnBXTezzTJ0hNTeNHSLNIWdre5rPmEq5g+xz9KXLTannEtoGVKOBV0yiLaW1cWQ5vWPEhtRG72H91rj4qvvS+2JlsItYagattoa0zaDw2koAfKTzx+31PU170BcI2n7DdLi442H152IKhuISOXL5k/xQou9NoJ/DQmk/8ATgyTXObtNeXtbKNx6JbaBP2o4418s/hWpXp26SjC4arhqfwoJcL7hPnjxffFMOTrOxQNTSX7iFrlxkpZZUlsr4YxlRHYknHtQzpnStzur5du6XI8Padu5KUrWfLAx09aLEfDeyO83VSVk+e9I/qubU+Mz0bE3SyxdOTbo6/NXFuZ/NccOXVZ8GB2HXHaky8Wy+4WUlLRUdiSckJzy/irbVDVvi3p6HaHHVw2MIytzeFLHXHy8vaqaskNjL6mFlbeNxGAe1d9skWgL/yseQsk83EOZB9R1qrqVrLxgZGbaF6KIBbYhKV2kE5+ijRIm8W2K3iEiEwnuyEJ+1I7ANTansKgHDI1fbIuVSJzRI/Sg7z9BQrqH4iybgwuHakLisLGFvKP5ix2H7R/NBGAKzQE6VKxUoD/2Q==";
static NSString *const P14BuildVersion = @"2.2.0";

static NSString *const P14IconPositionXKey = @"P14Menu.IconPositionX";
static NSString *const P14IconPositionYKey = @"P14Menu.IconPositionY";

static const CGFloat P14IconSize = 56.0;
static const CGFloat P14PanelWidth = 318.0;
static const CGFloat P14RowHeight = 58.0;
static UIColor *P14Accent(void) { return [UIColor colorWithRed:0.65 green:0.33 blue:0.97 alpha:1]; }
static const NSTimeInterval P14WindowScanDuration = 6.0;
static const NSTimeInterval P14WindowScanInterval = 0.10;

#pragma mark - Janela pass-through

@interface P14Window : UIWindow
@end

@implementation P14Window

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];

    // Permite que toques fora dos controles do menu cheguem ao jogo.
    if (hit == self || hit == self.rootViewController.view) {
        return nil;
    }

    return hit;
}

@end

#pragma mark - Módulo

@interface P14Module : NSObject

@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *file;
@property (nonatomic, assign) BOOL exclusive;
@property (nonatomic, assign) BOOL onlyActivate;

@property (nonatomic, assign) BOOL loaded;
@property (nonatomic, assign) BOOL active;

@property (nonatomic, strong) NSHashTable<UIWindow *> *windows;
@property (nonatomic, weak) UIButton *button;

// Mantemos o handle enquanto o processo estiver vivo.
// Isso evita perder a referência ao dylib e deixa explícito que não
// tentamos fazer dlclose em módulos que podem ter hooks ativos.
@property (nonatomic, assign) void *handle;

// Módulos embutidos (código dentro deste arquivo, sem dylib externo).
@property (nonatomic, copy) void (^startBlock)(void);
@property (nonatomic, copy) void (^stopBlock)(void);

// Módulo que só abre um link (ex.: Satella leva para a instalação do dylib).
@property (nonatomic, copy) NSString *linkURL;

@end

@implementation P14Module

- (instancetype)init {
    self = [super init];
    if (self) {
        _windows = [NSHashTable weakObjectsHashTable];
    }
    return self;
}

@end

static P14Module *P14MakeModule(NSString *title,
                                 NSString *file,
                                 BOOL exclusive,
                                 BOOL onlyActivate) {
    P14Module *module = [P14Module new];
    module.title = title;
    module.file = file;
    module.exclusive = exclusive;
    module.onlyActivate = onlyActivate;
    return module;
}

#pragma mark - Utilidades

static NSSet<UIWindow *> *P14AllWindows(void) {
    NSMutableSet<UIWindow *> *windows = [NSMutableSet set];
    UIApplication *application = UIApplication.sharedApplication;

    // Compatibilidade com apps que ainda expõem UIApplication.windows.
    for (UIWindow *window in application.windows) {
        if (window) {
            [windows addObject:window];
        }
    }

    // Caminho recomendado em apps com UIScene.
    for (UIScene *scene in application.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) {
            continue;
        }

        UIWindowScene *windowScene = (UIWindowScene *)scene;
        for (UIWindow *window in windowScene.windows) {
            if (window) {
                [windows addObject:window];
            }
        }
    }

    return windows;
}

static UIWindowScene *P14ForegroundWindowScene(void) {
    UIApplication *application = UIApplication.sharedApplication;

    // Primeiro tenta uma cena realmente ativa.
    for (UIScene *scene in application.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) {
            continue;
        }

        if (scene.activationState == UISceneActivationStateForegroundActive) {
            return (UIWindowScene *)scene;
        }
    }

    // Depois aceita uma cena em foreground inativo.
    for (UIScene *scene in application.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) {
            continue;
        }

        if (scene.activationState == UISceneActivationStateForegroundInactive) {
            return (UIWindowScene *)scene;
        }
    }

    return nil;
}

// Janelas dos módulos embutidos (o menu nunca as confunde com as de dylibs externos).
static NSHashTable<UIWindow *> *P14EmbeddedWindows(void) {
    static NSHashTable<UIWindow *> *table;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ table = [NSHashTable weakObjectsHashTable]; });
    return table;
}

#pragma mark - Módulo embutido: Chrono (ex-FZxc)

#pragma mark - Caixinha (pill) com digitos

@interface P14ChronoPill : UIView
@property (nonatomic, strong) UILabel *digits;
@property (nonatomic, strong) UILabel *suffix;
@property (nonatomic, assign) NSInteger value;
- (instancetype)initWithSuffix:(NSString *)suffix;
- (void)setValue:(NSInteger)value animated:(BOOL)animated;
@end

@implementation P14ChronoPill

- (instancetype)initWithSuffix:(NSString *)suffix {
    self = [super initWithFrame:CGRectMake(0, 0, 88, 56)];
    if (self) {
        _value = -1;
        self.backgroundColor = [UIColor colorWithRed:0.02 green:0.03 blue:0.04 alpha:1.0]; // preto
        self.layer.cornerRadius = 10;
        self.layer.borderWidth = 0.5;
        self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.18].CGColor;
        self.clipsToBounds = YES;

        _digits = [[UILabel alloc] initWithFrame:CGRectMake(8, 0, 52, 56)];
        _digits.textAlignment = NSTextAlignmentRight;
        _digits.textColor = [UIColor whiteColor];
        _digits.font = [UIFont monospacedDigitSystemFontOfSize:32 weight:UIFontWeightBold];
        _digits.text = @"00";
        [self addSubview:_digits];

        _suffix = [[UILabel alloc] initWithFrame:CGRectMake(62, 0, 22, 56)];
        _suffix.textAlignment = NSTextAlignmentLeft;
        _suffix.textColor = [UIColor whiteColor];
        _suffix.font = [UIFont systemFontOfSize:26 weight:UIFontWeightLight];
        _suffix.text = suffix;
        [self addSubview:_suffix];
    }
    return self;
}

- (void)setValue:(NSInteger)value animated:(BOOL)animated {
    if (value == _value) return;
    _value = value;
    if (animated) {
        CATransition *t = [CATransition animation];
        t.type = kCATransitionPush;
        t.subtype = kCATransitionFromBottom;
        t.duration = 0.14;
        t.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
        [self.digits.layer addAnimation:t forKey:@"roll"];
    }
    self.digits.text = [NSString stringWithFormat:@"%02ld", (long)value];
}

@end

#pragma mark - Overlay principal

@interface P14ChronoOverlay : NSObject
@property (nonatomic, strong) P14Window *window;
@property (nonatomic, strong) UIView *container;
@property (nonatomic, strong) P14ChronoPill *hourPill, *minutePill, *secondPill;
@property (nonatomic, strong) UILabel *msLabel;
@property (nonatomic, strong) UIView *settings;
@property (nonatomic, strong) UILabel *sizeValueLabel, *roundValueLabel;
@property (nonatomic, strong) NSTimer *ticker;
@property (nonatomic, assign) BOOL running;
@property (nonatomic, assign) CFTimeInterval startTime;
@property (nonatomic, assign) CFTimeInterval accumulated;
@property (nonatomic, strong) NSArray<UIColor *> *palette;
+ (instancetype)shared;
- (void)start;
- (void)stop;
@end

@implementation P14ChronoOverlay

+ (instancetype)shared {
    static P14ChronoOverlay *o; static dispatch_once_t once;
    dispatch_once(&once, ^{ o = [P14ChronoOverlay new]; });
    return o;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _palette = @[
            [UIColor whiteColor],
            [UIColor colorWithRed:0.20 green:0.85 blue:0.40 alpha:1],
            [UIColor colorWithRed:1.00 green:0.25 blue:0.25 alpha:1],
            [UIColor colorWithRed:0.25 green:0.60 blue:1.00 alpha:1],
            [UIColor colorWithRed:1.00 green:0.80 blue:0.10 alpha:1],
            [UIColor colorWithRed:0.65 green:0.35 blue:1.00 alpha:1]
        ];
    }
    return self;
}

#pragma mark Montagem

- (void)start {
    if (self.window) return;

    CGRect screen = [UIScreen mainScreen].bounds;
    UIWindowScene *scene = P14ForegroundWindowScene();

    self.window = scene ? [[P14Window alloc] initWithWindowScene:scene]
                        : [[P14Window alloc] initWithFrame:screen];
    self.window.frame = screen;
    self.window.windowLevel = UIWindowLevelAlert + 1;
    self.window.backgroundColor = [UIColor clearColor];
    UIViewController *vc = [UIViewController new];
    vc.view.backgroundColor = [UIColor clearColor];
    self.window.rootViewController = vc;
    self.window.hidden = NO;
    [P14EmbeddedWindows() addObject:self.window];

    self.running = NO;
    self.accumulated = 0;

    [self buildTimerInView:vc.view];
    [self buildSettingsInView:vc.view];
    [self render];
}

- (void)stop {
    [self.ticker invalidate];
    self.ticker = nil;
    self.running = NO;
    self.accumulated = 0;

    self.window.hidden = YES;
    self.window.rootViewController = nil;
    self.window = nil;
    self.container = nil;
    self.settings = nil;
    self.hourPill = nil;
    self.minutePill = nil;
    self.secondPill = nil;
    self.msLabel = nil;
}

- (void)buildTimerInView:(UIView *)root {
    CGFloat w = 88 * 3 + 8 * 2, h = 100;
    self.container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, h)];
    self.container.center = CGPointMake(root.bounds.size.width / 2, 120);
    self.container.backgroundColor=[UIColor colorWithWhite:0.04 alpha:0.94];
    self.container.layer.cornerRadius=15;
    self.container.layer.borderWidth=0.5;
    self.container.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.17].CGColor;
    [root addSubview:self.container];

    self.hourPill   = [[P14ChronoPill alloc] initWithSuffix:@"h"];
    self.minutePill = [[P14ChronoPill alloc] initWithSuffix:@"m"];
    self.secondPill = [[P14ChronoPill alloc] initWithSuffix:@"s"];
    NSArray *pills = @[self.hourPill, self.minutePill, self.secondPill];
    for (NSInteger i = 0; i < 3; i++) {
        P14ChronoPill *p = pills[i];
        p.frame = CGRectMake(6+i*92, 9, 84, 56);
        [self.container addSubview:p];
    }

    self.msLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 69, w, 23)];
    self.msLabel.textAlignment = NSTextAlignmentCenter;
    self.msLabel.textColor = [UIColor colorWithWhite:1 alpha:0.85];
    self.msLabel.font = [UIFont monospacedDigitSystemFontOfSize:14 weight:UIFontWeightLight];
    self.msLabel.text = @".000  •  READY";
    [self.container addSubview:self.msLabel];

    UITapGestureRecognizer *single = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onSingleTap)];
    UITapGestureRecognizer *dbl = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onDoubleTap)];
    dbl.numberOfTapsRequired = 2;
    [single requireGestureRecognizerToFail:dbl];
    UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(onLongPress:)];
    lp.minimumPressDuration = 0.6;
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)];
    [self.container addGestureRecognizer:single];
    [self.container addGestureRecognizer:dbl];
    [self.container addGestureRecognizer:lp];
    [self.container addGestureRecognizer:pan];
}

#pragma mark Configuracoes

- (UILabel *)labelWithText:(NSString *)t frame:(CGRect)f {
    UILabel *l = [[UILabel alloc] initWithFrame:f];
    l.text = t;
    l.textColor = [UIColor whiteColor];
    l.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    return l;
}

- (void)buildSettingsInView:(UIView *)root {
    CGFloat W = 290, H = 386;
    self.settings = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, H)];
    self.settings.center = CGPointMake(root.bounds.size.width / 2, root.bounds.size.height / 2);
    self.settings.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.96];
    self.settings.layer.cornerRadius = 18;
    self.settings.hidden = YES;
    [root addSubview:self.settings];

    UILabel *title = [self labelWithText:@"Chrono 4.0 · Ajustes" frame:CGRectMake(16, 12, 200, 28)];
    title.font = [UIFont boldSystemFontOfSize:18];
    [self.settings addSubview:title];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(W - 52, 12, 40, 28);
    [close setTitle:@"OK" forState:UIControlStateNormal];
    [close setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [close addTarget:self action:@selector(closeSettings) forControlEvents:UIControlEventTouchUpInside];
    [self.settings addSubview:close];

    // Tamanho
    [self.settings addSubview:[self labelWithText:@"Tamanho" frame:CGRectMake(16, 52, 80, 24)]];
    self.sizeValueLabel = [self labelWithText:@"100%" frame:CGRectMake(W - 76, 52, 60, 24)];
    self.sizeValueLabel.textAlignment = NSTextAlignmentRight;
    [self.settings addSubview:self.sizeValueLabel];
    UISlider *sz = [[UISlider alloc] initWithFrame:CGRectMake(16, 80, W - 32, 30)];
    sz.minimumValue = 0.5; sz.maximumValue = 1.6; sz.value = 1.0;
    [sz addTarget:self action:@selector(sizeChanged:) forControlEvents:UIControlEventValueChanged];
    [self.settings addSubview:sz];

    // Arredondamento
    [self.settings addSubview:[self labelWithText:@"Arredondamento" frame:CGRectMake(16, 120, 120, 24)]];
    self.roundValueLabel = [self labelWithText:@"10" frame:CGRectMake(W - 76, 120, 60, 24)];
    self.roundValueLabel.textAlignment = NSTextAlignmentRight;
    [self.settings addSubview:self.roundValueLabel];
    UISlider *rd = [[UISlider alloc] initWithFrame:CGRectMake(16, 148, W - 32, 30)];
    rd.minimumValue = 0; rd.maximumValue = 28; rd.value = 10;
    [rd addTarget:self action:@selector(roundChanged:) forControlEvents:UIControlEventValueChanged];
    [self.settings addSubview:rd];

    // Cor dos numeros (tag 100+i) e do fundo (tag 200+i)
    [self.settings addSubview:[self labelWithText:@"Cor dos dígitos" frame:CGRectMake(16, 190, 120, 24)]];
    [self addSwatchRowAtY:218 tagBase:100 colors:self.palette];

    [self.settings addSubview:[self labelWithText:@"Fundo" frame:CGRectMake(16, 258, 140, 24)]];
    NSArray *bgs = @[
        [UIColor colorWithRed:0.02 green:0.03 blue:0.04 alpha:1],
        [UIColor colorWithWhite:0.18 alpha:1],
        [UIColor colorWithRed:0.30 green:0.20 blue:0.55 alpha:1],
        [UIColor colorWithRed:0.55 green:0.10 blue:0.10 alpha:1],
        [UIColor colorWithRed:0.08 green:0.30 blue:0.45 alpha:1],
        [UIColor colorWithWhite:0 alpha:0.35]
    ];
    [self addSwatchRowAtY:286 tagBase:200 colors:bgs];
    [self.settings addSubview:[self labelWithText:@"Opacidade" frame:CGRectMake(16, 322, 150, 24)]];
    UISlider *opacity = [[UISlider alloc] initWithFrame:CGRectMake(16, 348, W-32, 28)];
    opacity.minimumValue = 0.25; opacity.maximumValue = 1; opacity.value = self.container.alpha;
    opacity.tintColor = P14Accent();
    [opacity addTarget:self action:@selector(opacityChanged:) forControlEvents:UIControlEventValueChanged];
    [self.settings addSubview:opacity];
}

- (void)addSwatchRowAtY:(CGFloat)y tagBase:(NSInteger)base colors:(NSArray<UIColor *> *)colors {
    for (NSInteger i = 0; i < (NSInteger)colors.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.frame = CGRectMake(16 + i * 44, y, 34, 34);
        b.backgroundColor = colors[i];
        b.layer.cornerRadius = 17;
        b.layer.borderWidth = 2;
        b.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.5].CGColor;
        b.tag = base + i;
        [b addTarget:self action:@selector(swatchTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self.settings addSubview:b];
    }
}

- (void)swatchTapped:(UIButton *)b {
    UIColor *c = b.backgroundColor;
    BOOL isText = b.tag < 200;
    for (P14ChronoPill *p in @[self.hourPill, self.minutePill, self.secondPill]) {
        if (isText) { p.digits.textColor = c; p.suffix.textColor = c; }
        else        { p.backgroundColor = c; }
    }
    if (isText) self.msLabel.textColor = c;
    [self haptic];
}

- (void)sizeChanged:(UISlider *)s {
    self.container.transform = CGAffineTransformMakeScale(s.value, s.value);
    self.sizeValueLabel.text = [NSString stringWithFormat:@"%d%%", (int)(s.value * 100)];
}

- (void)roundChanged:(UISlider *)s {
    for (P14ChronoPill *p in @[self.hourPill, self.minutePill, self.secondPill]) p.layer.cornerRadius = s.value;
    self.roundValueLabel.text = [NSString stringWithFormat:@"%d", (int)s.value];
}

- (void)opacityChanged:(UISlider *)s { self.container.alpha = s.value; }

- (void)closeSettings {
    [UIView animateWithDuration:0.2 animations:^{ self.settings.alpha = 0; }
                     completion:^(BOOL f) { self.settings.hidden = YES; self.settings.alpha = 1; }];
}

- (void)openSettings {
    self.settings.alpha = 0;
    self.settings.hidden = NO;
    [self.settings.superview bringSubviewToFront:self.settings];
    [UIView animateWithDuration:0.2 animations:^{ self.settings.alpha = 1; }];
}

#pragma mark Gestos

- (void)haptic {
    UIImpactFeedbackGenerator *g = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [g impactOccurred];
}

- (void)onSingleTap {
    if (self.running) [self pause]; else [self resume];
    [self haptic];
}

- (void)onDoubleTap {
    [self reset];
    [self haptic];
}

- (void)onLongPress:(UILongPressGestureRecognizer *)g {
    if (g.state == UIGestureRecognizerStateBegan) { [self haptic]; [self openSettings]; }
}

- (void)onPan:(UIPanGestureRecognizer *)g {
    UIView *root = self.container.superview;
    CGPoint t = [g translationInView:root];
    self.container.center = CGPointMake(self.container.center.x + t.x, self.container.center.y + t.y);
    [g setTranslation:CGPointZero inView:root];
}

#pragma mark Tempo

- (CFTimeInterval)total {
    return self.accumulated + (self.running ? (CACurrentMediaTime() - self.startTime) : 0);
}

- (void)resume {
    self.running = YES;
    self.startTime = CACurrentMediaTime();
    [self.ticker invalidate];
    self.ticker = [NSTimer timerWithTimeInterval:1.0 / 30.0 repeats:YES block:^(NSTimer *t) { [self render]; }];
    [[NSRunLoop mainRunLoop] addTimer:self.ticker forMode:NSRunLoopCommonModes];
}

- (void)pause {
    self.accumulated = [self total];
    self.running = NO;
    [self.ticker invalidate];
    self.ticker = nil;
    [self render];
}

- (void)reset {
    self.running = NO;
    self.accumulated = 0;
    [self.ticker invalidate];
    self.ticker = nil;
    [self render];
}

- (void)render {
    CFTimeInterval t = [self total];
    NSInteger totalMs = (NSInteger)(t * 1000.0);
    NSInteger ms = totalMs % 1000;
    NSInteger sec = (totalMs / 1000) % 60;
    NSInteger min = (totalMs / 60000) % 60;
    NSInteger hr  = (totalMs / 3600000) % 100;
    [self.hourPill setValue:hr animated:self.running];
    [self.minutePill setValue:min animated:self.running];
    [self.secondPill setValue:sec animated:self.running];
    self.msLabel.text = [NSString stringWithFormat:@".%03ld  •  %@", (long)ms, self.running?@"RUNNING":(t>0?@"PAUSED":@"READY")];
}

@end


#pragma mark - Módulo embutido: LiveSplit (ex-LiveTimer)

typedef NS_ENUM(NSInteger, P14LiveState) {
    P14LiveStateReset,
    P14LiveStateRunning,
    P14LiveStatePaused
};

// ---------- Aparência (mude aqui) ----------
static const CGFloat P14LiveBigFont    = 42.0;   // segundos / minutos
static const CGFloat P14LiveSmallFont  = 25.0;   // centésimos
static const CGFloat P14LivePadding    = 10.0;
static const CGFloat P14LiveWidth      = 226.0;
static const CGFloat P14LiveHeight     = 149.0;

static UIColor *P14LiveColorGreen(void) { return [UIColor colorWithRed:0.36 green:0.82 blue:0.42 alpha:1.0]; }
static UIColor *P14LiveColorBlue(void)  { return [UIColor colorWithRed:0.25 green:0.55 blue:0.95 alpha:1.0]; }
static UIColor *P14LiveColorGray(void)  { return [UIColor colorWithWhite:0.62 alpha:1.0]; }

// ---------- View do cronômetro ----------
@interface P14LiveView : UIView
@property (nonatomic, strong) UILabel *label;
@property (nonatomic, strong) UILabel *splitLabel;
@property (nonatomic, strong) UIButton *runButton;
@property (nonatomic, strong) NSMutableArray<NSNumber *> *splits;
@property (nonatomic, strong) CADisplayLink *link;
@property (nonatomic) P14LiveState state;
@property (nonatomic) CFTimeInterval startTime;   // instante em que começou o trecho atual
@property (nonatomic) CFTimeInterval accumulated; // tempo acumulado antes do trecho atual
@end

@implementation P14LiveView

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = [UIColor colorWithRed:0.06 green:0.06 blue:0.06 alpha:0.92];
        self.layer.cornerRadius = 3;
        self.layer.borderWidth = 1;
        self.layer.borderColor = [UIColor colorWithWhite:0.28 alpha:1].CGColor;
        self.splits = [NSMutableArray array];
        CAGradientLayer *gradient = [CAGradientLayer layer];
        gradient.frame = self.bounds;
        gradient.colors = @[(id)[UIColor colorWithWhite:0.17 alpha:1].CGColor, (id)UIColor.blackColor.CGColor];
        [self.layer insertSublayer:gradient atIndex:0];
        self.layer.masksToBounds = YES;
        self.multipleTouchEnabled = NO;

        _label = [[UILabel alloc] initWithFrame:CGRectMake(P14LivePadding, 45, frame.size.width - 2*P14LivePadding, 54)];
        _label.textAlignment = NSTextAlignmentRight;
        _label.adjustsFontSizeToFitWidth = YES;
        _label.minimumScaleFactor = 0.6;
        _label.userInteractionEnabled = YES;
        _label.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        [self addSubview:_label];
        self.splitLabel = [[UILabel alloc] initWithFrame:CGRectMake(9, 3, frame.size.width-18, 42)];
        self.splitLabel.numberOfLines=2;
        self.splitLabel.font = [UIFont monospacedDigitSystemFontOfSize:11 weight:UIFontWeightSemibold];
        self.splitLabel.textColor = UIColor.whiteColor;
        [self addSubview:self.splitLabel];
        NSArray *titles = @[@"Start", @"Split", @"Reset"];
        SEL actions[] = {@selector(onSingleTap:), @selector(onSplit:), @selector(onDoubleTap:)};
        for (NSInteger i=0; i<3; i++) {
            UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
            b.frame = CGRectMake(6 + i*73, 111, 68, 32);
            b.backgroundColor = [UIColor colorWithWhite:0.18 alpha:1];
            b.layer.cornerRadius = 4;
            b.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
            [b setTitle:titles[i] forState:UIControlStateNormal];
            [b setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
            [b addTarget:self action:actions[i] forControlEvents:UIControlEventTouchUpInside];
            [self addSubview:b];
            if(i==0) self.runButton=b;
        }

        // Dois toques (reinicia) e um toque (inicia/para).
        // Sem requireGestureRecognizerToFail: o 1º toque age na hora (sem atraso);
        // no 2º toque o duplo-toque reinicia tudo.
        UITapGestureRecognizer *doubleTap =
            [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onDoubleTap:)];
        doubleTap.numberOfTapsRequired = 2;
        [_label addGestureRecognizer:doubleTap];

        UITapGestureRecognizer *singleTap =
            [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onSingleTap:)];
        singleTap.numberOfTapsRequired = 1;
        [_label addGestureRecognizer:singleTap];
        [singleTap requireGestureRecognizerToFail:doubleTap];

        UIPanGestureRecognizer *pan =
            [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)];
        pan.maximumNumberOfTouches = 1;
        [self addGestureRecognizer:pan];

        _link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick)];
        _link.preferredFramesPerSecond=30;
        [_link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];

        [self refresh];
    }
    return self;
}

- (CFTimeInterval)elapsed {
    if (self.state == P14LiveStateRunning) {
        return self.accumulated + (CACurrentMediaTime() - self.startTime);
    }
    return self.accumulated;
}

// ---------- Ações ----------
- (void)onSingleTap:(UITapGestureRecognizer *)g {
    if (self.state == P14LiveStateRunning) {
        self.accumulated += CACurrentMediaTime() - self.startTime;
        self.state = P14LiveStatePaused;
    } else {
        // Reset ou Pausado -> roda (retoma de onde parou)
        self.startTime = CACurrentMediaTime();
        self.state = P14LiveStateRunning;
    }
    [self refresh];
}

- (void)onDoubleTap:(UITapGestureRecognizer *)g {
    self.state = P14LiveStateReset;
    self.accumulated = 0;
    [self.splits removeAllObjects];
    [self refresh];
}

- (void)onSplit:(UIButton *)sender {
    if (self.state == P14LiveStateReset) { [self onSingleTap:nil]; return; }
    if (self.state != P14LiveStateRunning) return;
    [self.splits addObject:@([self elapsed])];
    [self refresh];
}

- (void)onPan:(UIPanGestureRecognizer *)g {
    UIView *host = self.superview;
    CGPoint t = [g translationInView:host];
    CGPoint c = CGPointMake(self.center.x + t.x, self.center.y + t.y);
    CGRect b = host.bounds;
    c.x = MAX(CGRectGetWidth(self.bounds) / 2, MIN(c.x, CGRectGetWidth(b) - CGRectGetWidth(self.bounds) / 2));
    c.y = MAX(CGRectGetHeight(self.bounds) / 2, MIN(c.y, CGRectGetHeight(b) - CGRectGetHeight(self.bounds) / 2));
    self.center = c;
    [g setTranslation:CGPointZero inView:host];
}

// ---------- Exibição ----------
- (void)tick {
    if (self.state == P14LiveStateRunning) [self refresh];
}

- (UIColor *)currentColor {
    switch (self.state) {
        case P14LiveStateRunning: return UIColor.whiteColor;
        case P14LiveStatePaused:  return P14LiveColorGray();
        default:             return P14LiveColorGray();
    }
}

// Formato LiveSplit: 23.57  |  1:23.57  |  1:02:03.45
- (void)refresh {
    CFTimeInterval e = [self elapsed];
    if (e < 0) e = 0;

    long long totalCs = (long long)(e * 100.0);
    long long cs = totalCs % 100;
    long long totalSec = totalCs / 100;
    long long s = totalSec % 60;
    long long m = (totalSec / 60) % 60;
    long long h = totalSec / 3600;

    NSString *big;
    if (h > 0)      big = [NSString stringWithFormat:@"%lld:%02lld:%02lld", h, m, s];
    else if (m > 0) big = [NSString stringWithFormat:@"%lld:%02lld", m, s];
    else            big = [NSString stringWithFormat:@"%lld", s];
    NSString *small = [NSString stringWithFormat:@".%02lld", cs];

    UIColor *color = [self currentColor];
    UIFont *bigFont = [UIFont systemFontOfSize:P14LiveBigFont weight:UIFontWeightBold];
    UIFont *smallFont = [UIFont systemFontOfSize:P14LiveSmallFont weight:UIFontWeightBold];
    // Algarismos de largura fixa para o texto não "tremer" ao contar
    bigFont = [UIFont monospacedDigitSystemFontOfSize:P14LiveBigFont weight:UIFontWeightBold];
    smallFont = [UIFont monospacedDigitSystemFontOfSize:P14LiveSmallFont weight:UIFontWeightBold];

    NSMutableAttributedString *str = [[NSMutableAttributedString alloc]
        initWithString:big attributes:@{NSFontAttributeName: bigFont,
                                        NSForegroundColorAttributeName: color}];
    [str appendAttributedString:[[NSAttributedString alloc]
        initWithString:small attributes:@{NSFontAttributeName: smallFont,
                                          NSForegroundColorAttributeName: color}]];
    self.label.attributedText = str;
    NSString *status = self.state == P14LiveStateRunning ? @"RUNNING" : (self.state == P14LiveStatePaused ? @"PAUSED" : @"READY");
    self.splitLabel.text = self.splits.count ? [NSString stringWithFormat:@"Segment %lu    %.2fs\nNext split %lu", (unsigned long)self.splits.count, self.splits.lastObject.doubleValue, (unsigned long)self.splits.count+1] : [NSString stringWithFormat:@"LiveSplit  /  %@\nSegment 1     —",status];
    [self.runButton setTitle:self.state == P14LiveStateRunning ? @"Pause" : (self.state == P14LiveStatePaused ? @"Resume" : @"Start") forState:UIControlStateNormal];
}

- (void)invalidate {
    [self.link invalidate];
    self.link = nil;
}

@end


static P14Window *gLiveWindow;
static P14LiveView *gLiveTimer;

static void P14LiveStart(void) {
    if (gLiveWindow) return;

    CGRect screen = UIScreen.mainScreen.bounds;
    UIWindowScene *scene = P14ForegroundWindowScene();
    P14Window *w = scene ? [[P14Window alloc] initWithWindowScene:scene]
                         : [[P14Window alloc] initWithFrame:screen];

    w.frame = screen;
    w.windowLevel = UIWindowLevelAlert + 100;
    w.backgroundColor = UIColor.clearColor;
    UIViewController *vc = [UIViewController new];
    vc.view.backgroundColor = UIColor.clearColor;
    w.rootViewController = vc;

    CGFloat top = MAX(60.0, w.safeAreaInsets.top + 12.0); // abaixo do notch / ilha
    gLiveTimer = [[P14LiveView alloc] initWithFrame:CGRectMake(16, top, P14LiveWidth, P14LiveHeight)];
    [vc.view addSubview:gLiveTimer];

    w.hidden = NO;
    gLiveWindow = w;
    [P14EmbeddedWindows() addObject:w];
}

static void P14LiveStop(void) {
    [gLiveTimer invalidate];
    gLiveTimer = nil;
    gLiveWindow.hidden = YES;
    gLiveWindow.rootViewController = nil;
    gLiveWindow = nil;
}

#pragma mark - Módulo embutido: Floating Clock (ex-FloatingTimer.m)

static CGFloat P14FloatCell(NSString *ch, CGFloat digitW, NSDictionary *attrs) {
    unichar c = [ch characterAtIndex:0];
    if (c >= '0' && c <= '9') return digitW;
    return [ch sizeWithAttributes:attrs].width;
}

@interface P14FloatDigits : UIView
@property (nonatomic, copy) NSString *text;
@property (nonatomic, strong) UIColor *color;
@property (nonatomic, strong) UIFont *font;
@end

@implementation P14FloatDigits

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    self.backgroundColor = [UIColor clearColor];
    self.opaque = NO;
    self.userInteractionEnabled = NO;
    return self;
}

- (void)setText:(NSString *)text {
    if ([_text isEqualToString:text]) return;
    _text = [text copy];
    [self setNeedsDisplay];
}

- (void)setColor:(UIColor *)color {
    _color = color;
    [self setNeedsDisplay];
}

- (void)drawRect:(CGRect)rect {
    if (!self.text || !self.font || !self.color) return;
    NSDictionary *attrs = @{NSFontAttributeName: self.font,
                            NSForegroundColorAttributeName: self.color};

    CGFloat digitW = 0;
    for (int i = 0; i < 10; i++) {
        NSString *d = [NSString stringWithFormat:@"%d", i];
        CGFloat w = [d sizeWithAttributes:attrs].width;
        if (w > digitW) digitW = w;
    }

    CGFloat total = 0;
    for (NSUInteger i = 0; i < self.text.length; i++) {
        NSString *ch = [self.text substringWithRange:NSMakeRange(i, 1)];
        total += P14FloatCell(ch, digitW, attrs);
    }

    CGFloat scale = 1.0;
    if (total > self.bounds.size.width) {
        scale = self.bounds.size.width / total;
    }
    CGFloat lineH = self.font.lineHeight;
    CGFloat sx = (self.bounds.size.width - total * scale) / 2;
    CGFloat sy = (self.bounds.size.height - lineH * scale) / 2;

    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSaveGState(ctx);
    CGContextTranslateCTM(ctx, sx, sy);
    CGContextScaleCTM(ctx, scale, scale);

    CGFloat x = 0;
    for (NSUInteger i = 0; i < self.text.length; i++) {
        NSString *ch = [self.text substringWithRange:NSMakeRange(i, 1)];
        CGFloat cw = P14FloatCell(ch, digitW, attrs);
        CGFloat w = [ch sizeWithAttributes:attrs].width;
        [ch drawAtPoint:CGPointMake(x + (cw - w) / 2, 0) withAttributes:attrs];
        x += cw;
    }
    CGContextRestoreGState(ctx);
}

@end

@interface P14FloatCard : UIView
@property (nonatomic) BOOL going;
@property (nonatomic) CFTimeInterval t0;
@property (nonatomic) CFTimeInterval banked;
@property (nonatomic) NSInteger tint;
@property (nonatomic) NSInteger fontIndex;
@property (nonatomic) NSInteger backgroundIndex;
@property (nonatomic, strong) P14FloatDigits *digits;
@property (nonatomic, strong) UIButton *playBtn;
@property (nonatomic, strong) UIButton *resetBtn;
@property (nonatomic, strong) UIButton *tintBtn;
@property (nonatomic, strong) CADisplayLink *link;
@end

@implementation P14FloatCard

- (instancetype)initWithOrigin:(CGPoint)o {
    CGRect f = CGRectMake(o.x, o.y, 246, 114);
    self = [super initWithFrame:f];
    if (!self) return nil;

    self.backgroundColor = [UIColor blackColor];
    self.layer.cornerRadius = 18;
    self.layer.borderWidth=0.5;
    self.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.22].CGColor;
    self.layer.shadowColor = [UIColor blackColor].CGColor;
    self.layer.shadowOpacity = 0.45;
    self.layer.shadowRadius = 8;
    self.layer.shadowOffset = CGSizeMake(0, 3);

    self.digits =
        [[P14FloatDigits alloc] initWithFrame:CGRectMake(8, 17, 230, 44)];
    UIFont *font = [UIFont monospacedDigitSystemFontOfSize:39 weight:UIFontWeightRegular];
    if (!font) font = [UIFont systemFontOfSize:40];
    self.digits.font = font;
    [self addSubview:self.digits];

    UILabel *caption=[[UILabel alloc] initWithFrame:CGRectMake(9,3,228,16)];
    caption.text=@"FLOATING CLOCK"; caption.textColor=[UIColor colorWithWhite:0.62 alpha:1];
    caption.font=[UIFont systemFontOfSize:9 weight:UIFontWeightSemibold]; caption.textAlignment=NSTextAlignmentCenter;
    [self addSubview:caption];
    self.playBtn = [self roundButton:@"\u25B6\uFE0E"
                                   x:17
                              action:@selector(onPlay)];
    self.resetBtn = [self roundButton:@"\u21BA"
                                    x:62
                               action:@selector(onReset)];
    self.tintBtn = [self roundButton:@"\u25CF"
                                   x:107
                              action:@selector(onTint)];

    UIButton *fontButton=[self roundButton:@"Aa" x:152 action:@selector(nextFont)];
    fontButton.accessibilityLabel=@"Fonte";
    UIButton *bgButton=[self roundButton:@"◐" x:197 action:@selector(nextBackground)];
    bgButton.accessibilityLabel=@"Fundo";
    UIPanGestureRecognizer *pan =
        [[UIPanGestureRecognizer alloc] initWithTarget:self
                                                action:@selector(onDrag:)];
    [self addGestureRecognizer:pan];

    self.link =
        [CADisplayLink displayLinkWithTarget:self selector:@selector(onFrame)];
    self.link.preferredFramesPerSecond = 30;
    [self.link addToRunLoop:[NSRunLoop mainRunLoop]
                    forMode:NSRunLoopCommonModes];

    UILongPressGestureRecognizer *style = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(changeFont:)];
    [self.tintBtn addGestureRecognizer:style];
    UIPinchGestureRecognizer *pinch = [[UIPinchGestureRecognizer alloc] initWithTarget:self action:@selector(resizeClock:)];
    [self addGestureRecognizer:pinch];
    UILongPressGestureRecognizer *background = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(changeBackground:)];
    [self.digits setUserInteractionEnabled:YES];
    [self.digits addGestureRecognizer:background];
    self.playBtn.accessibilityLabel = @"Iniciar ou pausar";
    self.resetBtn.accessibilityLabel = @"Reiniciar";
    self.tintBtn.accessibilityLabel = @"Cor; segure para mudar fonte";
    self.link.paused=YES;
    [self applyTint];
    [self redraw];
    return self;
}

- (UIButton *)roundButton:(NSString *)title x:(CGFloat)x action:(SEL)sel {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = CGRectMake(x, 66, 36, 36);
    b.layer.cornerRadius = 18;
    b.backgroundColor = [UIColor colorWithWhite:0.15 alpha:1];
    b.layer.borderWidth = 1;
    b.layer.borderColor = [UIColor colorWithWhite:0.4 alpha:1.0].CGColor;
    b.titleLabel.font = [UIFont systemFontOfSize:14];
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor colorWithWhite:0.85 alpha:1.0]
            forState:UIControlStateNormal];
    [b addTarget:self
          action:sel
forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:b];
    return b;
}

- (UIColor *)tintColorForIndex:(NSInteger)i {
    if (i == 1) {
        return [UIColor colorWithRed:0.20 green:0.52 blue:1.0 alpha:1.0];
    }
    if (i == 2) {
        return [UIColor colorWithRed:0.55 green:0.82 blue:1.0 alpha:1.0];
    }
    if (i == 3) return P14Accent();
    if (i == 4) return [UIColor systemGreenColor];
    if (i == 5) return [UIColor systemOrangeColor];
    return [UIColor whiteColor];
}

- (void)applyTint {
    UIColor *c = [self tintColorForIndex:self.tint];
    self.digits.color = c;
    [self.tintBtn setTitleColor:c forState:UIControlStateNormal];
}

- (CFTimeInterval)total {
    if (self.going) {
        return self.banked + (CACurrentMediaTime() - self.t0);
    }
    return self.banked;
}

- (void)onPlay {
    CFTimeInterval now = CACurrentMediaTime();
    if (self.going) {
        self.banked += now - self.t0;
        self.going = NO;
        [self.playBtn setTitle:@"\u25B6\uFE0E" forState:UIControlStateNormal];
    } else {
        self.t0 = now;
        self.going = YES;
        [self.playBtn setTitle:@"\u2759\u2759" forState:UIControlStateNormal];
    }
    self.link.paused=!self.going;
    [self redraw];
}

- (void)onReset {
    self.going = NO;
    self.banked = 0;
    self.link.paused=YES;
    [self.playBtn setTitle:@"\u25B6\uFE0E" forState:UIControlStateNormal];
    [self redraw];
}

- (void)onTint {
    self.tint = (self.tint + 1) % 6;
    [self applyTint];
}

- (void)changeFont:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    [self nextFont];
}
- (void)nextFont {
    self.fontIndex = (self.fontIndex+1)%5;
    NSArray *names = @[@"Menlo-Regular", @"Georgia", @"AvenirNext-DemiBold", @"CourierNewPS-BoldMT", @"HelveticaNeue-Light"];
    self.digits.font = [UIFont fontWithName:names[self.fontIndex] size:39] ?: [UIFont monospacedDigitSystemFontOfSize:39 weight:UIFontWeightRegular];
    [self.digits setNeedsDisplay];
}
- (void)changeBackground:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    [self nextBackground];
}
- (void)nextBackground {
    self.backgroundIndex = (self.backgroundIndex+1)%3;
    self.backgroundColor = self.backgroundIndex == 1 ? [UIColor colorWithWhite:0.20 alpha:0.94] : (self.backgroundIndex == 2 ? [UIColor colorWithWhite:0 alpha:0.45] : UIColor.blackColor);
}
- (void)resizeClock:(UIPinchGestureRecognizer *)g {
    CGFloat scale = MAX(0.60, MIN(1.35, self.transform.a * g.scale));
    self.transform = CGAffineTransformMakeScale(scale,scale);
    g.scale=1;
    if (self.superview) {
        CGRect b=self.superview.bounds; CGFloat hw=CGRectGetWidth(self.frame)/2, hh=CGRectGetHeight(self.frame)/2;
        self.center=CGPointMake(MAX(hw,MIN(self.center.x,CGRectGetWidth(b)-hw)),MAX(hh,MIN(self.center.y,CGRectGetHeight(b)-hh)));
    }
}
- (void)onDrag:(UIPanGestureRecognizer *)g {
    UIView *host = self.superview;
    CGPoint d = [g translationInView:host];
    CGFloat hw = self.frame.size.width / 2;
    CGFloat hh = self.frame.size.height / 2;
    CGFloat x = self.center.x + d.x;
    CGFloat y = self.center.y + d.y;
    x = fmax(hw, fmin(x, host.bounds.size.width - hw));
    y = fmax(hh, fmin(y, host.bounds.size.height - hh));
    self.center = CGPointMake(x, y);
    [g setTranslation:CGPointZero inView:host];
}

- (void)onFrame {
    if (self.going) {
        [self redraw];
    }
}

- (void)redraw {
    CFTimeInterval e = [self total];
    if (e < 0) e = 0;
    long long tenths = (long long)(e * 10.0);
    long long d = tenths % 10;
    long long sec = tenths / 10;
    long long s = sec % 60;
    long long m = (sec / 60) % 60;
    long long h = sec / 3600;
    self.digits.text =
        [NSString stringWithFormat:@"%02lld:%02lld:%02lld.%lld",
         h, m, s, d];
}

- (void)invalidate {
    [self.link invalidate];
    self.link = nil;
}

@end


static P14Window *gFloatWindow;
static P14FloatCard *gFloatCard;

static void P14FloatStart(void) {
    if (gFloatWindow) return;

    CGRect screen = [UIScreen mainScreen].bounds;
    UIWindowScene *scene = P14ForegroundWindowScene();
    P14Window *w = scene ? [[P14Window alloc] initWithWindowScene:scene]
                         : [[P14Window alloc] initWithFrame:screen];

    w.frame = screen;
    w.windowLevel = UIWindowLevelAlert + 100;
    w.backgroundColor = [UIColor clearColor];

    UIViewController *vc = [[UIViewController alloc] init];
    vc.view.backgroundColor = [UIColor clearColor];
    w.rootViewController = vc;

    CGFloat x = (screen.size.width - 264) / 2;
    gFloatCard = [[P14FloatCard alloc] initWithOrigin:CGPointMake(x, 70)];
    [vc.view addSubview:gFloatCard];

    w.hidden = NO;
    gFloatWindow = w;
    [P14EmbeddedWindows() addObject:w];
}

static void P14FloatStop(void) {
    [gFloatCard invalidate];
    gFloatCard = nil;
    gFloatWindow.hidden = YES;
    gFloatWindow.rootViewController = nil;
    gFloatWindow = nil;
}


#pragma mark - Módulo embutido: DS Digital (ex-IOSTimer.m)

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreText/CoreText.h>
#import <CoreGraphics/CoreGraphics.h>

#if __has_include("DSDigital.h")
#include "DSDigital.h"
#define P14_DSDIGITAL_HAS_FONT 1
#endif

#pragma mark - Cores (bicolor) e fonte

static UIColor *P14DSDigitalGray(void)      { return [UIColor colorWithWhite:0.25 alpha:1.0]; }
static UIColor *P14DSDigitalLightGray(void) { return [UIColor colorWithWhite:0.50 alpha:1.0]; }

static NSString *gP14DSDigitalFontName = nil;

static NSData *P14DSDigitalFontData(void) {
#ifdef P14_DSDIGITAL_HAS_FONT
    return [NSData dataWithBytes:DSDigital_ttf length:DSDigital_ttf_len];
#else
    NSArray *names = @[@"DS-DIGI", @"DS-Digital", @"DSDigital", @"DS-DIGIB"];
    NSArray *exts  = @[@"ttf", @"TTF", @"otf"];
    NSMutableArray *dirs = [NSMutableArray array];
    [dirs addObject:NSBundle.mainBundle.resourcePath ?: @""];
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    if (docs) [dirs addObject:docs];
    for (NSString *dir in dirs) {
        for (NSString *n in names) {
            for (NSString *e in exts) {
                NSString *path = [dir stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.%@", n, e]];
                NSData *d = [NSData dataWithContentsOfFile:path];
                if (d.length) return d;
            }
        }
    }
    return nil;
#endif
}

static void P14DSDigitalLoadFont(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSData *data = P14DSDigitalFontData();
        if (!data.length) return;
        CGDataProviderRef prov = CGDataProviderCreateWithCFData((__bridge CFDataRef)data);
        if (!prov) return;
        CGFontRef font = CGFontCreateWithDataProvider(prov);
        CGDataProviderRelease(prov);
        if (!font) return;
        CFErrorRef err = NULL;
        CTFontManagerRegisterGraphicsFont(font, &err); // erro = já registrada, tudo bem
        if (err) CFRelease(err);
        NSString *ps = (__bridge_transfer NSString *)CGFontCopyPostScriptName(font);
        if (ps.length) gP14DSDigitalFontName = ps;
        CGFontRelease(font);
    });
}

static NSString *const kP14DSDigitalModeKey = @"P14DSDigital.mode";

typedef NS_ENUM(NSInteger, P14DSDigitalMode) {
    P14DSDigitalModeBox = 0,
    P14DSDigitalModeBar = 1,
};

typedef NS_ENUM(NSInteger, P14DSDigitalState) {
    P14DSDigitalStateIdle = 0,    // zerado, parado
    P14DSDigitalStateRunning = 1, // contando
    P14DSDigitalStatePaused = 2,  // pausado
};

#pragma mark - Janela que deixa o toque passar

@interface P14DSDigitalWindow : UIWindow
@end

@implementation P14DSDigitalWindow
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *v = [super hitTest:point withEvent:event];
    if (v == self || v == self.rootViewController.view) {
        return nil; // toques fora do cronômetro vão para o app
    }
    return v;
}
@end

#pragma mark - View do cronômetro

@interface P14DSDigitalView : UIView
@property (nonatomic, strong) UILabel *label;
@property (nonatomic, strong) UIButton *modeButton;
@property (nonatomic, strong) CADisplayLink *link;
@property (nonatomic, assign) P14DSDigitalState state;
@property (nonatomic, assign) P14DSDigitalMode mode;
@property (nonatomic, assign) CFTimeInterval startTime;
@property (nonatomic, assign) CFTimeInterval accumulated;
@property (nonatomic, assign) CGFloat boxScale;
- (void)applyModeAnimated:(BOOL)animated;
- (void)clampAnimated:(BOOL)animated;
@end

@implementation P14DSDigitalView

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        _boxScale = 1.0;
        _mode = (P14DSDigitalMode)[[NSUserDefaults standardUserDefaults] integerForKey:kP14DSDigitalModeKey];
        if (_mode != P14DSDigitalModeBar) _mode = P14DSDigitalModeBox;

        self.layer.borderWidth = 0.8;

        _label = [[UILabel alloc] init];
        _label.textAlignment = NSTextAlignmentCenter;
        _label.textColor = UIColor.whiteColor;
        _label.adjustsFontSizeToFitWidth = YES;
        _label.minimumScaleFactor = 0.4;
        _label.text = [self formatted:0];
        [self addSubview:_label];

        _modeButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _modeButton.tintColor = [UIColor colorWithWhite:1 alpha:0.75];
        BOOL hasImage = NO;
        if (@available(iOS 13.0, *)) {
            UIImageSymbolConfiguration *cfg =
                [UIImageSymbolConfiguration configurationWithPointSize:13
                                                                weight:UIImageSymbolWeightSemibold];
            UIImage *img = [UIImage systemImageNamed:@"arrow.triangle.2.circlepath"
                                   withConfiguration:cfg];
            if (img) {
                [_modeButton setImage:img forState:UIControlStateNormal];
                hasImage = YES;
            }
        }
        if (!hasImage) {
            [_modeButton setTitle:@"⇄" forState:UIControlStateNormal];
            _modeButton.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightBold];
            [_modeButton setTitleColor:[UIColor colorWithWhite:1 alpha:0.75]
                              forState:UIControlStateNormal];
        }
        [_modeButton addTarget:self action:@selector(onModeButton)
              forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_modeButton];

        UITapGestureRecognizer *tap =
            [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onTap:)];
        UITapGestureRecognizer *resetTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onResetTap:)];
        resetTap.numberOfTapsRequired = 2;
        [tap requireGestureRecognizerToFail:resetTap];
        [self addGestureRecognizer:resetTap];
        [self addGestureRecognizer:tap];

        UIPanGestureRecognizer *pan =
            [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)];
        [self addGestureRecognizer:pan];

        UIPinchGestureRecognizer *pinch =
            [[UIPinchGestureRecognizer alloc] initWithTarget:self action:@selector(onPinch:)];
        [self addGestureRecognizer:pinch];

        [self refreshAppearance];
    }
    return self;
}

// No modelo Barra o texto passa da barra: aumenta a área de toque
- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    CGRect r = self.bounds;
    if (self.mode == P14DSDigitalModeBar) r = CGRectInset(r, 0, -14);
    return CGRectContainsPoint(r, point);
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;
    if (self.mode == P14DSDigitalModeBox) {
        self.label.frame = CGRectMake(12, 22, w - 24, h - 27);
        self.modeButton.frame = CGRectMake(w - 36, 2, 34, 34);
    } else {
        self.label.frame = CGRectMake(30, 0, w - 60, h);
        self.modeButton.frame = CGRectMake(w - 36, 0, 34, h);
    }
}

#pragma mark Aparência / modelo

- (UIFont *)timerFontOfSize:(CGFloat)size {
    P14DSDigitalLoadFont();
    UIFont *f = gP14DSDigitalFontName ? [UIFont fontWithName:gP14DSDigitalFontName size:size] : nil;
    if (!f) f = [UIFont monospacedDigitSystemFontOfSize:size weight:UIFontWeightBold];
    return f;
}

- (void)refreshAppearance {
    // Bicolor: fundo cinza, fontes brancas
    self.backgroundColor = [UIColor colorWithRed:0.12 green:0.12 blue:0.15 alpha:0.96];
    self.label.textColor = UIColor.whiteColor;
    if (self.mode == P14DSDigitalModeBox) {
        self.layer.cornerRadius = 20;
        self.label.font = [self timerFontOfSize:54];
    } else {
        self.layer.cornerRadius = 14;
        self.label.font = [self timerFontOfSize:32];
    }
    [self refreshStateColors];
}

- (void)refreshStateColors {
    switch (self.state) {
        case P14DSDigitalStateRunning:   // borda branca, texto cheio
            self.layer.borderColor = UIColor.whiteColor.CGColor;
            self.label.alpha = 1.0;
            break;
        case P14DSDigitalStatePaused:    // borda cinza, texto esmaecido
            self.layer.borderColor = P14DSDigitalLightGray().CGColor;
            self.label.alpha = 0.80;
            break;
        default:                     // zerado
            self.layer.borderColor = P14DSDigitalLightGray().CGColor;
            self.label.alpha = 1.0;
            break;
    }
}

- (NSString *)posKey:(NSString *)axis mode:(P14DSDigitalMode)m {
    return [NSString stringWithFormat:@"P14DSDigital.pos%@.%ld", axis, (long)m];
}

- (void)savePosition {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setDouble:self.center.x forKey:[self posKey:@"X" mode:self.mode]];
    [d setDouble:self.center.y forKey:[self posKey:@"Y" mode:self.mode]];
}

- (void)applyModeAnimated:(BOOL)animated {
    UIView *host = self.superview;
    CGRect hb = host ? host.bounds : UIScreen.mainScreen.bounds;

    CGSize size;
    CGAffineTransform tf;
    if (self.mode == P14DSDigitalModeBox) {
        size = CGSizeMake(214, 104);
        tf = CGAffineTransformMakeScale(self.boxScale, self.boxScale);
    } else {
        size = CGSizeMake(MAX(180, MIN(300, hb.size.width - 36)), 32);
        tf = CGAffineTransformIdentity;
    }

    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSString *kx = [self posKey:@"X" mode:self.mode];
    NSString *ky = [self posKey:@"Y" mode:self.mode];
    CGPoint c;
    if ([d objectForKey:kx] && [d objectForKey:ky]) {
        c = CGPointMake([d doubleForKey:kx], [d doubleForKey:ky]);
    } else if (self.mode == P14DSDigitalModeBox) {
        c = CGPointMake(20 + 95, hb.size.height - 200);
    } else {
        c = CGPointMake(hb.size.width / 2.0, hb.size.height - 140);
    }

    void (^changes)(void) = ^{
        self.transform = CGAffineTransformIdentity;
        self.bounds = CGRectMake(0, 0, size.width, size.height);
        self.center = c;
        self.transform = tf;
        [self refreshAppearance];
        [self setNeedsLayout];
        [self layoutIfNeeded];
    };

    if (animated) {
        [UIView animateWithDuration:0.25 animations:changes];
    } else {
        changes();
    }
    [self clampAnimated:animated];
}

- (void)onModeButton {
    UIImpactFeedbackGenerator *h =
        [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [h impactOccurred];

    [self savePosition];
    self.mode = (self.mode == P14DSDigitalModeBox) ? P14DSDigitalModeBar : P14DSDigitalModeBox;
    [[NSUserDefaults standardUserDefaults] setInteger:self.mode forKey:kP14DSDigitalModeKey];
    [self applyModeAnimated:YES];
}

#pragma mark Tempo

- (CFTimeInterval)elapsed {
    return self.accumulated +
           (self.state == P14DSDigitalStateRunning ? (CACurrentMediaTime() - self.startTime) : 0);
}

- (NSString *)formatted:(CFTimeInterval)t {
    long total = (long)llround(t * 1000.0);
    if (total < 0) total = 0;
    long ms = total % 1000;
    long s  = (total / 1000) % 60;
    long m  = (total / 60000) % 60;
    long h  = total / 3600000;
    if (h > 0) {
        return [NSString stringWithFormat:@"%ld:%02ld:%02ld.%03ld", h, m, s, ms];
    }
    return [NSString stringWithFormat:@"%02ld:%02ld.%03ld", m, s, ms];
}

- (void)tick {
    self.label.text = [self formatted:[self elapsed]];
}

- (void)start {
    self.state = P14DSDigitalStateRunning;
    self.startTime = CACurrentMediaTime();
    [self.link invalidate];
    self.link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick)];
    [self.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    [self refreshStateColors];
}

- (void)pause {
    self.accumulated += CACurrentMediaTime() - self.startTime;
    self.state = P14DSDigitalStatePaused;
    [self.link invalidate];
    self.link = nil;
    [self tick];
    [self refreshStateColors];
}

- (void)reset {
    [self.link invalidate];
    self.link = nil;
    self.accumulated = 0;
    self.state = P14DSDigitalStateIdle;
    [self tick];
    [self refreshStateColors];
}

#pragma mark Gestos

// 1º toque inicia, 2º pausa, 3º reinicia
- (void)onTap:(UITapGestureRecognizer *)g {
    UIImpactFeedbackGenerator *h =
        [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [h impactOccurred];
    switch (self.state) {
        case P14DSDigitalStateIdle:    [self start]; break;
        case P14DSDigitalStateRunning: [self pause]; break;
        case P14DSDigitalStatePaused:  [self start]; break;
    }
}

- (void)onResetTap:(UITapGestureRecognizer *)g { [self reset]; }

- (void)onPan:(UIPanGestureRecognizer *)g {
    UIView *host = self.superview;
    if (!host) return;
    CGPoint t = [g translationInView:host];
    self.center = CGPointMake(self.center.x + t.x, self.center.y + t.y);
    [g setTranslation:CGPointZero inView:host];

    if (g.state == UIGestureRecognizerStateEnded || g.state == UIGestureRecognizerStateCancelled) {
        [self clampAnimated:YES];
        [self savePosition];
    }
}

- (void)onPinch:(UIPinchGestureRecognizer *)g {
    if (self.mode != P14DSDigitalModeBox) return;
    CGFloat s = MAX(0.5, MIN(self.boxScale * g.scale, 2.0));
    if (g.state == UIGestureRecognizerStateChanged) {
        self.transform = CGAffineTransformMakeScale(s, s);
    } else if (g.state == UIGestureRecognizerStateEnded ||
               g.state == UIGestureRecognizerStateCancelled) {
        self.boxScale = s;
        self.transform = CGAffineTransformMakeScale(s, s);
        [self clampAnimated:YES];
        [self savePosition];
    }
}

- (void)clampAnimated:(BOOL)animated {
    UIView *host = self.superview;
    if (!host) return;
    CGRect b = host.bounds;
    UIEdgeInsets in = host.safeAreaInsets;
    CGFloat halfW = self.frame.size.width / 2.0;
    CGFloat halfH = self.frame.size.height / 2.0;
    CGFloat minX = halfW, maxX = b.size.width - halfW;
    CGFloat minY = in.top + halfH, maxY = b.size.height - in.bottom - halfH;
    CGPoint c = self.center;
    c.x = MAX(minX, MIN(c.x, MAX(minX, maxX)));
    c.y = MAX(minY, MIN(c.y, MAX(minY, maxY)));
    if (animated) {
        [UIView animateWithDuration:0.2 animations:^{ self.center = c; }];
    } else {
        self.center = c;
    }
}

@end

#pragma mark - Controle da janela
static P14DSDigitalWindow *gP14DSDigitalWindow = nil;
static P14DSDigitalView *gP14DSDigitalTimer;

static UIWindowScene *P14DSDigitalFindScene(void) API_AVAILABLE(ios(13.0)) {
    UIWindowScene *fallback = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes) {
        if (![s isKindOfClass:UIWindowScene.class]) continue;
        if (s.activationState == UISceneActivationStateForegroundActive) {
            return (UIWindowScene *)s;
        }
        if (!fallback) fallback = (UIWindowScene *)s;
    }
    return fallback;
}

static void P14DSDigitalStart(void) {
    if (gP14DSDigitalWindow) return;

    P14DSDigitalWindow *w = nil;
    if (@available(iOS 13.0, *)) {
        UIWindowScene *scene = P14DSDigitalFindScene();
        if (scene) w = [[P14DSDigitalWindow alloc] initWithWindowScene:scene];
    }
    if (!w) {
        w = [[P14DSDigitalWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    }

    w.windowLevel = UIWindowLevelAlert + 100;
    w.backgroundColor = UIColor.clearColor;

    UIViewController *vc = [[UIViewController alloc] init];
    vc.view.backgroundColor = UIColor.clearColor;
    w.rootViewController = vc;
    w.hidden = NO;

    P14DSDigitalView *timer = [[P14DSDigitalView alloc] initWithFrame:CGRectMake(0, 0, 190, 100)];
    [vc.view addSubview:timer];
    [vc.view layoutIfNeeded];
    [timer applyModeAnimated:NO];

    gP14DSDigitalWindow = w;
    gP14DSDigitalTimer = timer;
    [P14EmbeddedWindows() addObject:w];
}

static void P14DSDigitalStop(void) {
    [gP14DSDigitalTimer.link invalidate];
    gP14DSDigitalTimer = nil;
    gP14DSDigitalWindow.hidden = YES;
    gP14DSDigitalWindow.rootViewController = nil;
    gP14DSDigitalWindow = nil;
}


#pragma mark - Módulo embutido: FPS Counter 2.2

// Measure presented Metal frames rather than assuming display refresh == game FPS.
// Install one forwarding hook; it is inert when the overlay is disabled.
static NSObject *P14FPSLock(void) {
    static NSObject *lock; static dispatch_once_t once;
    dispatch_once(&once, ^{ lock = [NSObject new]; });
    return lock;
}
static BOOL p14MetalEnabled;
static NSUInteger p14MetalGeneration, p14MetalCount;
static CFTimeInterval p14MetalLast;
static __weak CAMetalLayer *p14MetalLayer;
static CGFloat p14MetalArea;
static id<CAMetalDrawable> (*p14NextDrawableOriginal)(CAMetalLayer *, SEL);

static id<CAMetalDrawable> P14MeasuredNextDrawable(CAMetalLayer *layer, SEL cmd) {
    id<CAMetalDrawable> drawable = p14NextDrawableOriginal(layer, cmd);
    if (!drawable) return drawable;
    NSUInteger generation = 0;
    @synchronized (P14FPSLock()) {
        if (!p14MetalEnabled) return drawable;
        CGSize size = layer.drawableSize;
        CGFloat area = size.width * size.height;
        if (size.width < 240 || size.height < 240) return drawable;
        if (p14MetalLayer != layer) {
            if (p14MetalLayer && area <= p14MetalArea &&
                (p14MetalLast == 0 || CACurrentMediaTime()-p14MetalLast < 1.5)) return drawable;
            p14MetalLayer = layer;
            p14MetalArea = area;
            p14MetalCount = 0;
            p14MetalLast = 0;
            ++p14MetalGeneration;
        }
        generation = p14MetalGeneration;
    }
    [drawable addPresentedHandler:^(id<MTLDrawable> presented) {
        CFTimeInterval t = presented.presentedTime;
        if (!(t > 0) || !isfinite(t)) return;
        @synchronized (P14FPSLock()) {
            if (!p14MetalEnabled || generation != p14MetalGeneration || t <= p14MetalLast) return;
            p14MetalLast = t;
            ++p14MetalCount;
        }
    }];
    return drawable;
}

static void P14FPSSetMetalEnabled(BOOL enabled) {
    if (enabled) {
        static dispatch_once_t once;
        dispatch_once(&once, ^{
            Method method = class_getInstanceMethod(CAMetalLayer.class, @selector(nextDrawable));
            if (method) {
                p14NextDrawableOriginal = (id<CAMetalDrawable> (*)(CAMetalLayer *, SEL))method_getImplementation(method);
                if (p14NextDrawableOriginal) method_setImplementation(method, (IMP)P14MeasuredNextDrawable);
            }
        });
    }
    @synchronized (P14FPSLock()) {
        p14MetalEnabled = enabled && p14NextDrawableOriginal != NULL;
        ++p14MetalGeneration;
        p14MetalLayer = nil;
        p14MetalArea = 0;
        p14MetalCount = 0;
        p14MetalLast = 0;
    }
}

@interface P14FPSView : UIView
@property (nonatomic,strong) UILabel *label;
@property (nonatomic,strong) UILabel *detail;
@property (nonatomic,strong) UIView *dot;
@property (nonatomic,strong) CADisplayLink *link;
@property (nonatomic) NSUInteger frameCount;
@property (nonatomic) CFTimeInterval windowStart;
@property (nonatomic) CFTimeInterval previousMetalTime;
@property (nonatomic) NSUInteger previousMetalCount;
@property (nonatomic) NSUInteger previousGeneration;
@property (nonatomic) NSInteger maximumFPS;
@property (nonatomic) BOOL expanded;
@end

@implementation P14FPSView
- (instancetype)initWithOrigin:(CGPoint)origin {
    self = [super initWithFrame:CGRectMake(origin.x,origin.y,104,34)];
    if (!self) return nil;
    self.backgroundColor = [UIColor colorWithWhite:0.045 alpha:0.91];
    self.layer.cornerRadius = 10;
    self.layer.cornerCurve = kCACornerCurveContinuous;
    self.layer.borderWidth = 0.5;
    self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.19].CGColor;
    self.dot = [[UIView alloc] initWithFrame:CGRectMake(9,14,6,6)];
    self.dot.layer.cornerRadius = 3;
    self.dot.backgroundColor = P14Accent();
    [self addSubview:self.dot];
    self.label = [[UILabel alloc] initWithFrame:CGRectMake(20,0,79,34)];
    self.label.font = [UIFont monospacedDigitSystemFontOfSize:14 weight:UIFontWeightSemibold];
    self.label.textColor = UIColor.whiteColor;
    self.label.text = @"-- FPS";
    self.label.textAlignment = NSTextAlignmentLeft;
    [self addSubview:self.label];
    self.detail = [UILabel new];
    self.detail.font = [UIFont monospacedDigitSystemFontOfSize:9 weight:UIFontWeightMedium];
    self.detail.textColor = [UIColor colorWithWhite:0.70 alpha:1];
    self.detail.hidden = YES;
    [self addSubview:self.detail];
    self.accessibilityLabel = @"FPS Counter; toque para ver a fonte da medição";
    [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onDrag:)]];
    [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(toggleDetails)]];
    self.maximumFPS = MAX(60, UIScreen.mainScreen.maximumFramesPerSecond);
    P14FPSSetMetalEnabled(YES);
    self.link = [CADisplayLink displayLinkWithTarget:self selector:@selector(onFrame:)];
    if (@available(iOS 15.0, *)) {
        self.link.preferredFrameRateRange = CAFrameRateRangeMake(30, self.maximumFPS, self.maximumFPS);
    } else {
        self.link.preferredFramesPerSecond = self.maximumFPS;
    }
    [self.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    self.dot.frame = CGRectMake(9,14,6,6);
    self.label.frame = CGRectMake(20,0,self.bounds.size.width-25,34);
    self.detail.frame = CGRectMake(9,31,self.bounds.size.width-18,15);
}
- (void)clamp {
    UIView *host = self.superview;
    if (!host) return;
    CGFloat hw = self.bounds.size.width/2, hh = self.bounds.size.height/2;
    CGRect b = host.bounds;
    self.center = CGPointMake(MAX(hw,MIN(self.center.x,CGRectGetWidth(b)-hw)), MAX(hh,MIN(self.center.y,CGRectGetHeight(b)-hh)));
}
- (void)toggleDetails {
    self.expanded = !self.expanded;
    self.bounds = CGRectMake(0,0,self.expanded?170:104,self.expanded?51:34);
    self.detail.hidden = !self.expanded;
    [self setNeedsLayout];
    [self clamp];
}
- (void)onDrag:(UIPanGestureRecognizer *)g {
    UIView *host = self.superview; if (!host) return;
    CGPoint d = [g translationInView:host];
    self.center = CGPointMake(self.center.x+d.x,self.center.y+d.y);
    [g setTranslation:CGPointZero inView:host];
    [self clamp];
}
- (void)onFrame:(CADisplayLink *)link {
    CFTimeInterval now = link.timestamp;
    if (self.windowStart == 0 || now-self.windowStart > 2 || now < self.windowStart) {
        self.windowStart = now;
        self.frameCount = 0;
        self.previousMetalTime = 0;
        self.label.text = @"-- FPS";
        return;
    }
    ++self.frameCount;
    CFTimeInterval interval = now-self.windowStart;
    if (interval < 0.5) return;
    double displayFPS = self.frameCount/interval;
    self.frameCount = 0; self.windowStart = now;
    NSUInteger count, generation; CFTimeInterval last;
    @synchronized (P14FPSLock()) {
        count=p14MetalCount; generation=p14MetalGeneration; last=p14MetalLast;
    }
    BOOL metal = count>0 && last>0 && CACurrentMediaTime()-last<1.1;
    double fps = displayFPS;
    if (metal && generation==self.previousGeneration && self.previousMetalTime>0 &&
        count>self.previousMetalCount && last>self.previousMetalTime) {
        fps=(double)(count-self.previousMetalCount)/(last-self.previousMetalTime);
    } else if (metal) {
        fps = NAN; // Do not pass off a display estimate as a Metal measurement.
    }
    self.previousMetalCount=count;
    self.previousMetalTime=last;
    self.previousGeneration=generation;
    if (!isfinite(fps) || fps<0 || fps>1000) {
        self.label.text = @"-- FPS";
        self.detail.text = @"Metal · amostrando";
        return;
    }
    int rounded = (int)llround(fps);
    self.label.text = [NSString stringWithFormat:@"%d %@",rounded,metal?@"FPS":@"Hz"];
    self.detail.text = [NSString stringWithFormat:@"%@ · %.1f ms",metal?@"Metal":@"Tela / estimativa",fps>0?1000/fps:0];
    self.dot.backgroundColor = rounded>=55 ? [UIColor colorWithRed:0.39 green:0.87 blue:0.60 alpha:1] :
        (rounded>=30 ? [UIColor systemOrangeColor] : [UIColor systemRedColor]);
}
- (void)invalidate {
    [self.link invalidate]; self.link=nil;
    P14FPSSetMetalEnabled(NO);
}
@end

static P14Window *gFPSWindow;
static P14FPSView *gFPSView;

static void P14FPSStart(void) {
    if (gFPSWindow) return;

    CGRect screen = [UIScreen mainScreen].bounds;
    UIWindowScene *scene = P14ForegroundWindowScene();
    P14Window *w = scene ? [[P14Window alloc] initWithWindowScene:scene]
                         : [[P14Window alloc] initWithFrame:screen];

    w.frame = screen;
    w.windowLevel = UIWindowLevelAlert + 100;
    w.backgroundColor = [UIColor clearColor];

    UIViewController *vc = [[UIViewController alloc] init];
    vc.view.backgroundColor = [UIColor clearColor];
    w.rootViewController = vc;

    CGPoint origin = CGPointMake(16.0, w.safeAreaInsets.top + 16.0);
    gFPSView = [[P14FPSView alloc] initWithOrigin:origin];
    [vc.view addSubview:gFPSView];

    w.hidden = NO;
    gFPSWindow = w;
    [P14EmbeddedWindows() addObject:w];
}

static void P14FPSStop(void) {
    [gFPSView invalidate];
    gFPSView = nil;
    gFPSWindow.hidden = YES;
    gFPSWindow.rootViewController = nil;
    gFPSWindow = nil;
}

#pragma mark - Módulo embutido: PiP Float (ex-PiPFloat.m)


typedef NS_ENUM(NSInteger, P14PipMode) {
    P14PipModeSquare = 0,   // foto 1: quadrado com milissegundos
    P14PipModeWide,         // foto 2: retângulo médio
    P14PipModePill,         // foto 3: pílula pequena
    P14PipModeCount
};

#pragma mark - Janela que deixa os toques passarem

@interface P14PipWindow : UIWindow
@end

@implementation P14PipWindow
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *v = [super hitTest:point withEvent:event];
    if (v == self || v == self.rootViewController.view) return nil;
    return v;
}
@end

#pragma mark - PiP Float

@interface P14PipFloat : NSObject
@property (nonatomic, strong) P14PipWindow *window;
@property (nonatomic, strong) UIView *holder;
@property (nonatomic, strong) UIView *card;
@property (nonatomic, strong) UILabel *label;
@property (nonatomic, strong) UIButton *modeButton;
@property (nonatomic, strong) CADisplayLink *link;
@property (nonatomic, assign) P14PipMode mode;
@property (nonatomic, assign) BOOL running;
@property (nonatomic, assign) CFTimeInterval startTime;
@property (nonatomic, assign) CFTimeInterval accumulated;
+ (instancetype)shared;
- (void)setup;
@end

static const CGFloat kP14PipPad = 12.0;

@implementation P14PipFloat

+ (instancetype)shared {
    static P14PipFloat *s; static dispatch_once_t t;
    dispatch_once(&t, ^{ s = [P14PipFloat new]; });
    return s;
}

- (CGSize)cardSizeForMode:(P14PipMode)m {
    switch (m) {
        case P14PipModeSquare: return CGSizeMake(146, 118);
        case P14PipModeWide:   return CGSizeMake(214, 58);
        default:           return CGSizeMake(164, 36);
    }
}

- (CGFloat)radiusForMode:(P14PipMode)m {
    switch (m) {
        case P14PipModeSquare: return 30;
        case P14PipModeWide:   return 22;
        default:           return 19;
    }
}

- (CGFloat)fontSizeForMode:(P14PipMode)m {
    switch (m) {
        case P14PipModeSquare: return 24;
        case P14PipModeWide:   return 28;
        default:           return 22;
    }
}

- (UIWindowScene *)activeScene API_AVAILABLE(ios(13.0)) {
    for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
        if ([sc isKindOfClass:UIWindowScene.class] &&
            sc.activationState == UISceneActivationStateForegroundActive) {
            return (UIWindowScene *)sc;
        }
    }
    for (UIScene *sc in UIApplication.sharedApplication.connectedScenes) {
        if ([sc isKindOfClass:UIWindowScene.class]) return (UIWindowScene *)sc;
    }
    return nil;
}

- (void)setup {
    if (self.window) return;

    UIWindowScene *scene = [self activeScene];
    if (!scene) return;

    self.window = [[P14PipWindow alloc] initWithWindowScene:scene];
    self.window.frame = scene.coordinateSpace.bounds;
    self.window.windowLevel = UIWindowLevelAlert + 100;
    self.window.backgroundColor = UIColor.clearColor;
    UIViewController *vc = [UIViewController new];
    vc.view.backgroundColor = UIColor.clearColor;
    self.window.rootViewController = vc;
    self.window.hidden = NO;
    [P14EmbeddedWindows() addObject:self.window];

    CGSize cs = [self cardSizeForMode:self.mode];
    CGRect screen = self.window.bounds;

    self.holder = [[UIView alloc] initWithFrame:CGRectMake((screen.size.width - cs.width) / 2.0,
                                                           90,
                                                           cs.width + kP14PipPad,
                                                           cs.height + kP14PipPad)];
    [vc.view addSubview:self.holder];

    // Cartão branco
    self.card = [[UIView alloc] initWithFrame:CGRectMake(0, kP14PipPad, cs.width, cs.height)];
    self.card.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.98];
    self.card.layer.borderWidth = 0.75;
    self.card.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.18].CGColor;
    self.card.layer.cornerRadius = [self radiusForMode:self.mode];
    if (@available(iOS 13.0, *)) self.card.layer.cornerCurve = kCACornerCurveContinuous;
    self.card.layer.shadowColor = UIColor.blackColor.CGColor;
    self.card.layer.shadowOpacity = 0.3;
    self.card.layer.shadowRadius = 6;
    self.card.layer.shadowOffset = CGSizeMake(0, 2);
    [self.holder addSubview:self.card];

    // Texto
    self.label = [[UILabel alloc] initWithFrame:CGRectInset(self.card.bounds, 6, 4)];
    self.label.textAlignment = NSTextAlignmentCenter;
    self.label.textColor = UIColor.whiteColor;
    self.label.numberOfLines = 2;
    self.label.layer.cornerRadius=8;
    self.label.adjustsFontSizeToFitWidth = YES;
    self.label.minimumScaleFactor = 0.4;
    self.label.baselineAdjustment = UIBaselineAdjustmentAlignCenters;
    self.label.userInteractionEnabled = NO;
    [self.card addSubview:self.label];

    // Botão de trocar modo
    self.modeButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.modeButton.frame = CGRectMake(cs.width + kP14PipPad - 26, 0, 26, 26);
    self.modeButton.backgroundColor = [UIColor colorWithWhite:0.23 alpha:1];
    self.modeButton.accessibilityLabel = @"Trocar formato do cronômetro";
    self.modeButton.layer.cornerRadius = 13;
    self.modeButton.tintColor = UIColor.whiteColor;
    if (@available(iOS 13.0, *)) {
        UIImage *img = [UIImage systemImageNamed:@"rectangle.on.rectangle"];
        [self.modeButton setImage:img forState:UIControlStateNormal];
    } else {
        [self.modeButton setTitle:@"⇄" forState:UIControlStateNormal];
    }
    [self.modeButton addTarget:self action:@selector(changeMode) forControlEvents:UIControlEventTouchUpInside];
    [self.holder addSubview:self.modeButton];

    // Gestos: 1 toque = iniciar/pausar, 2 toques = reiniciar
    UITapGestureRecognizer *doubleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onDoubleTap)];
    doubleTap.numberOfTapsRequired = 2;
    [self.card addGestureRecognizer:doubleTap];

    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onSingleTap)];
    singleTap.numberOfTapsRequired = 1;
    [singleTap requireGestureRecognizerToFail:doubleTap];
    [self.card addGestureRecognizer:singleTap];

    // Arrastar
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)];
    [self.holder addGestureRecognizer:pan];

    // Atualização da tela
    self.link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick)];
    if (@available(iOS 10.0, *)) self.link.preferredFramesPerSecond = 30;
    [self.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    self.link.paused = YES;

    [self applyModeAnimated:NO];
    [self refresh];
}

#pragma mark - Cronômetro

- (CFTimeInterval)elapsed {
    return self.running ? self.accumulated + (CACurrentMediaTime() - self.startTime) : self.accumulated;
}

- (void)start {
    if (self.running) return;
    self.startTime = CACurrentMediaTime();
    self.running = YES;
    self.link.paused = NO;
}

- (void)pause {
    if (!self.running) return;
    self.accumulated += CACurrentMediaTime() - self.startTime;
    self.running = NO;
    self.link.paused = YES;
    [self refresh];
}

- (void)reset {
    self.running = NO;
    self.accumulated = 0;
    self.link.paused = YES;
    [self refresh];
}

- (void)teardown {
    [self.link invalidate];
    self.link = nil;
    self.window.hidden = YES;
    self.window.rootViewController = nil;
    self.window = nil;
    self.holder = nil;
    self.card = nil;
    self.label = nil;
    self.modeButton = nil;
}

- (void)tick { [self refresh]; }

- (void)refresh {
    self.card.layer.borderColor = (self.running ? [UIColor colorWithRed:0.45 green:0.86 blue:0.65 alpha:1] : [UIColor colorWithWhite:1 alpha:0.18]).CGColor;
    CFTimeInterval e = [self elapsed];
    NSInteger totalMs = (NSInteger)(e * 1000.0);
    NSInteger ms = totalMs % 1000;
    NSInteger s  = (totalMs / 1000) % 60;
    NSInteger m  = (totalMs / 60000) % 60;
    NSInteger h  = totalMs / 3600000;

    if (self.mode == P14PipModeSquare) {
        self.label.text = [NSString stringWithFormat:@"%02ld:%02ld:%02ld\n.%03ld", (long)h, (long)m, (long)s, (long)ms];
    } else {
        // Minutos:segundos.milissegundos — sem campo de horas.
        NSInteger totalMinutes = totalMs / 60000;
        self.label.text = [NSString stringWithFormat:@"%02ld:%02ld.%03ld", (long)totalMinutes, (long)s, (long)ms];
    }
}

#pragma mark - Modos

- (void)changeMode {
    self.mode = (self.mode + 1) % P14PipModeCount;
    [self applyModeAnimated:YES];
    [self refresh];
}

- (void)applyModeAnimated:(BOOL)animated {
    CGSize cs = [self cardSizeForMode:self.mode];
    CGFloat radius = [self radiusForMode:self.mode];
    UIFont *font;
    if (@available(iOS 13.0, *)) {
        font = [UIFont monospacedDigitSystemFontOfSize:[self fontSizeForMode:self.mode] weight:UIFontWeightHeavy];
    } else {
        font = [UIFont boldSystemFontOfSize:[self fontSizeForMode:self.mode]];
    }

    // Mantém o canto superior direito no mesmo lugar ao trocar de tamanho
    CGRect old = self.holder.frame;
    CGFloat right = CGRectGetMaxX(old);
    CGRect newFrame = CGRectMake(right - (cs.width + kP14PipPad), old.origin.y, cs.width + kP14PipPad, cs.height + kP14PipPad);

    void (^changes)(void) = ^{
        self.holder.frame = newFrame;
        self.card.frame = CGRectMake(0, kP14PipPad, cs.width, cs.height);
        self.card.layer.cornerRadius = radius;
        self.label.frame = CGRectInset(self.card.bounds, 6, 4);
        self.label.font = font;
        CGRect b = self.holder.superview.bounds;
        CGRect f = self.holder.frame;
        f.origin.x = MAX(0, MIN(f.origin.x, CGRectGetWidth(b)-CGRectGetWidth(f)));
        f.origin.y = MAX(0, MIN(f.origin.y, CGRectGetHeight(b)-CGRectGetHeight(f)));
        self.holder.frame = f;
        self.modeButton.frame = CGRectMake(cs.width + kP14PipPad - 26, 0, 26, 26);
    };

    if (animated) {
        [UIView animateWithDuration:0.25 animations:changes];
    } else {
        changes();
    }
}

#pragma mark - Gestos

- (void)haptic {
    UIImpactFeedbackGenerator *g = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [g impactOccurred];
}

- (void)onSingleTap {
    [self haptic];
    if (self.running) [self pause]; else [self start];
}

- (void)onDoubleTap {
    [self haptic];
    [self reset];
}

- (void)onPan:(UIPanGestureRecognizer *)g {
    UIView *root = self.window.rootViewController.view;
    CGPoint t = [g translationInView:root];
    CGPoint c = CGPointMake(self.holder.center.x + t.x, self.holder.center.y + t.y);
    CGSize b = root.bounds.size;
    c.x = MAX(self.holder.bounds.size.width / 2.0, MIN(b.width - self.holder.bounds.size.width / 2.0, c.x));
    c.y = MAX(self.holder.bounds.size.height / 2.0, MIN(b.height - self.holder.bounds.size.height / 2.0, c.y));
    self.holder.center = c;
    [g setTranslation:CGPointZero inView:root];
}

@end

#pragma mark - Módulo embutido: VTimer

#if __has_include("TitanOne.h")
#include "TitanOne.h"
#define P14_VTIMER_HAS_TITAN_ONE 1
#endif

// Registra Titan One quando o cabeçalho opcional da fonte estiver presente.
// Sem o arquivo, o VTimer continua funcionando com fallback do sistema.
static void P14VTimerLoadTitanOneFont(void) {
#if defined(P14_VTIMER_HAS_TITAN_ONE)
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSData *data = [NSData dataWithBytes:TitanOne_ttf length:TitanOne_ttf_len];
        CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)data);
        if (!provider) return;
        CGFontRef font = CGFontCreateWithDataProvider(provider);
        CGDataProviderRelease(provider);
        if (!font) return;
        CFErrorRef err = NULL;
        CTFontManagerRegisterGraphicsFont(font, &err);
        if (err) CFRelease(err);
        CGFontRelease(font);
    });
#endif
}

// Paleta de fundo (padrão: preto) e paleta de fonte (padrão: branco), com
// cores diferentes entre as duas listas para não ficarem iguais por engano.
static UIColor *P14VTimerBackgroundColor(NSInteger index) {
    switch (index) {
        case 1:  return [UIColor whiteColor];
        case 2:  return [UIColor colorWithRed:0.07 green:0.10 blue:0.22 alpha:1.0]; // azul-marinho
        case 3:  return [UIColor colorWithRed:0.55 green:0.05 blue:0.09 alpha:1.0]; // vinho
        default: return [UIColor blackColor];
    }
}

static UIColor *P14VTimerFontColor(NSInteger index) {
    switch (index) {
        case 1:  return [UIColor blackColor];
        case 2:  return [UIColor colorWithRed:0.30 green:0.95 blue:0.55 alpha:1.0]; // verde-limão
        case 3:  return [UIColor colorWithRed:1.00 green:0.80 blue:0.10 alpha:1.0]; // dourado
        default: return [UIColor whiteColor];
    }
}

// 8 fontes selecionáveis. Lilita One e Titan One só aparecem de verdade se o
// .ttf delas estiver embutido no app; sem isso, caem numa fonte do sistema
// parecida, para nunca ficar sem desenhar.
static NSString *const kP14VTimerFontNames[8] = {
    @"TitanOne",
    @"LilitaOne-Regular",
    @"AvenirNext-Heavy",
    @"Futura-Bold",
    @"Menlo-Bold",
    @"CourierNewPS-BoldMT",
    @"AmericanTypewriter-Bold",
    @"ChalkboardSE-Bold",
};

static NSString *const kP14VTimerFontLabels[8] = {
    @"Titan One",
    @"Lilita One",
    @"Avenir Next",
    @"Futura",
    @"Menlo",
    @"Courier New",
    @"Typewriter",
    @"Chalkboard",
};

static UIFont *P14VTimerFontAtIndex(NSInteger index, CGFloat size) {
    if (index < 0 || index >= 8) index = 2;
    NSString *name = kP14VTimerFontNames[index];
    UIFont *font = [UIFont fontWithName:name size:size];
    if (font) return font;
    if (@available(iOS 13.0, *)) {
        return [UIFont systemFontOfSize:size weight:UIFontWeightHeavy];
    }
    return [UIFont boldSystemFontOfSize:size];
}

#pragma mark Pílula de dígitos (mesmo visual do Chrono)

@interface P14VTimerPill : UIView
@property (nonatomic, strong) UILabel *numberLabel;
@property (nonatomic, strong) UILabel *captionLabel;
- (instancetype)initWithCaption:(NSString *)caption;
@end

@implementation P14VTimerPill

- (instancetype)initWithCaption:(NSString *)caption {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;

    self.backgroundColor = UIColor.blackColor;
    self.layer.cornerRadius = 18;
    if (@available(iOS 13.0, *)) self.layer.cornerCurve = kCACornerCurveContinuous;
    self.layer.borderWidth = 1.0;
    self.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.12].CGColor;

    self.numberLabel = [UILabel new];
    self.numberLabel.text = @"00";
    self.numberLabel.textAlignment = NSTextAlignmentCenter;
    self.numberLabel.textColor = UIColor.whiteColor;
    self.numberLabel.adjustsFontSizeToFitWidth = YES;
    self.numberLabel.minimumScaleFactor = 0.4;
    [self addSubview:self.numberLabel];

    self.captionLabel = [UILabel new];
    self.captionLabel.text = caption;
    self.captionLabel.textAlignment = NSTextAlignmentCenter;
    self.captionLabel.textColor = [UIColor colorWithWhite:0.6 alpha:1.0];
    self.captionLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium];
    [self addSubview:self.captionLabel];

    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.numberLabel.frame = CGRectMake(0, 4, self.bounds.size.width, self.bounds.size.height - 20);
    self.captionLabel.frame = CGRectMake(0, self.bounds.size.height - 16, self.bounds.size.width, 14);
}

@end

#pragma mark Cartão do VTimer

@interface P14VTimerSwatch : UIButton
@property (nonatomic, assign) NSInteger optionIndex;
@end
@implementation P14VTimerSwatch
@end

@interface P14VTimerCard : UIView <PHPickerViewControllerDelegate,
                                    UIImagePickerControllerDelegate,
                                    UINavigationControllerDelegate,
                                    UIGestureRecognizerDelegate>

@property (nonatomic, strong) UIView *container;
@property (nonatomic, strong) UIImageView *photoView;
@property (nonatomic, strong) P14VTimerPill *minutePill;
@property (nonatomic, strong) P14VTimerPill *secondPill;
@property (nonatomic, strong) UILabel *msLabel;
@property (nonatomic, strong) UIButton *startPauseButton;
@property (nonatomic, strong) UIButton *resetButton;
@property (nonatomic, strong) UIButton *settingsButton;
@property (nonatomic, strong) UIView *settingsPanel;

@property (nonatomic, strong) CADisplayLink *link;
@property (nonatomic, assign) BOOL running;
@property (nonatomic, assign) CFTimeInterval startTime;
@property (nonatomic, assign) CFTimeInterval accumulated;

@property (nonatomic, assign) NSInteger backgroundIndex;
@property (nonatomic, assign) NSInteger fontColorIndex;
@property (nonatomic, assign) NSInteger fontIndex;

@end

@implementation P14VTimerCard

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;

    _backgroundIndex = 0;
    _fontColorIndex = 0;
    _fontIndex = 2; // Do not invoke appearance setters until all views exist.

    // Container no mesmo espírito visual dos outros cronômetros: cartão
    // arredondado com borda sutil, sombra leve.
    self.container = [[UIView alloc] initWithFrame:self.bounds];
    self.container.layer.cornerRadius = 22;
    if (@available(iOS 13.0, *)) self.container.layer.cornerCurve = kCACornerCurveContinuous;
    self.container.clipsToBounds = YES;
    self.container.layer.borderWidth = 1.5;
    self.container.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.18].CGColor;
    self.container.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self addSubview:self.container];

    self.photoView = [[UIImageView alloc] initWithFrame:self.container.bounds];
    self.photoView.contentMode = UIViewContentModeScaleAspectFill;
    self.photoView.clipsToBounds = YES;
    self.photoView.hidden = YES;
    self.photoView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.container addSubview:self.photoView];

    self.minutePill = [[P14VTimerPill alloc] initWithCaption:@"min"];
    self.secondPill = [[P14VTimerPill alloc] initWithCaption:@"seg"];
    [self.container addSubview:self.minutePill];
    [self.container addSubview:self.secondPill];

    self.msLabel = [UILabel new];
    self.msLabel.textAlignment = NSTextAlignmentCenter;
    self.msLabel.text = @".000";
    self.msLabel.font = [UIFont monospacedDigitSystemFontOfSize:14 weight:UIFontWeightSemibold];
    [self.container addSubview:self.msLabel];

    self.startPauseButton = [self makePillButtonWithTitle:@"Iniciar"];
    [self.startPauseButton addTarget:self action:@selector(tapStartPause) forControlEvents:UIControlEventTouchUpInside];
    [self.container addSubview:self.startPauseButton];

    self.resetButton = [self makePillButtonWithTitle:@"Reiniciar"];
    [self.resetButton addTarget:self action:@selector(tapReset) forControlEvents:UIControlEventTouchUpInside];
    [self.container addSubview:self.resetButton];

    UILabel *header = [[UILabel alloc] initWithFrame:CGRectMake(16,8,120,24)];
    header.text=@"VTimer"; header.font=[UIFont systemFontOfSize:13 weight:UIFontWeightBold]; header.textColor=[UIColor colorWithWhite:0.65 alpha:1];
    [self.container addSubview:header];
    self.settingsButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.settingsButton.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.16];
    self.settingsButton.layer.cornerRadius = 13;
    self.settingsButton.tintColor = UIColor.whiteColor;
    if (@available(iOS 13.0, *)) {
        [self.settingsButton setImage:[UIImage systemImageNamed:@"gearshape.fill"] forState:UIControlStateNormal];
    } else {
        [self.settingsButton setTitle:@"⚙" forState:UIControlStateNormal];
    }
    [self.settingsButton addTarget:self action:@selector(toggleSettings) forControlEvents:UIControlEventTouchUpInside];
    [self.container addSubview:self.settingsButton];

    // Sistema de toques: 1 toque inicia/pausa, 2 toques rápidos reinicia —
    // somado aos botões, do mesmo jeito que o Chrono/PiP Float fazem.
    UITapGestureRecognizer *doubleTap =
        [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapReset)];
    doubleTap.numberOfTapsRequired = 2;
    doubleTap.delegate = self;
    doubleTap.cancelsTouchesInView = NO;
    [self.container addGestureRecognizer:doubleTap];

    UITapGestureRecognizer *singleTap =
        [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapStartPause)];
    singleTap.numberOfTapsRequired = 1;
    singleTap.delegate = self;
    singleTap.cancelsTouchesInView = NO;
    [singleTap requireGestureRecognizerToFail:doubleTap];
    [self.container addGestureRecognizer:singleTap];

    self.link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick)];
    [self.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    self.link.paused = YES;

    [self applyAppearance];
    [self refreshClock];
    [self refreshButtons];

    return self;
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    // Não deixa os gestos do cartão interceptarem Iniciar, Reiniciar,
    // Configurações nem os controles dentro do painel de aparência.
    for (UIView *v = touch.view; v && v != self; v = v.superview) {
        if ([v isKindOfClass:UIControl.class]) return NO;
    }
    return YES;
}

- (UIButton *)makePillButtonWithTitle:(NSString *)title {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
    [b setTitle:title forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    b.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.14];
    b.layer.cornerRadius = 14;
    [b setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    return b;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    self.container.frame = self.bounds;
    self.photoView.frame = self.container.bounds;

    CGFloat w = self.container.bounds.size.width;
    CGFloat pillW = (w - 16 * 3) / 2.0;
    CGFloat pillH = 64;

    self.minutePill.frame = CGRectMake(16, 35, pillW, pillH);
    self.secondPill.frame = CGRectMake(16 * 2 + pillW, 35, pillW, pillH);
    self.msLabel.frame = CGRectMake(0, 35 + pillH + 2, w, 16);

    CGFloat buttonsY = 35 + pillH + 22;
    CGFloat buttonW = (w - 16 * 3) / 2.0;
    self.startPauseButton.frame = CGRectMake(16, buttonsY, buttonW, 34);
    self.resetButton.frame = CGRectMake(16 * 2 + buttonW, buttonsY, buttonW, 34);

    self.settingsButton.frame = CGRectMake(w - 34, 8, 26, 26);
}

#pragma mark Cronômetro

- (CFTimeInterval)elapsed {
    return self.running ? self.accumulated + (CACurrentMediaTime() - self.startTime) : self.accumulated;
}

- (void)tapStartPause {
    if (self.running) {
        self.accumulated += CACurrentMediaTime() - self.startTime;
        self.running = NO;
        self.link.paused = YES;
    } else {
        self.startTime = CACurrentMediaTime();
        self.running = YES;
        self.link.paused = NO;
    }
    [self refreshButtons];
    [self refreshClock];
}

- (void)tapReset {
    self.running = NO;
    self.accumulated = 0;
    self.link.paused = YES;
    [self refreshButtons];
    [self refreshClock];
}

- (void)tick { [self refreshClock]; }

- (void)refreshClock {
    // MSM: minutos, segundos e milissegundos — sem campo de horas.
    NSInteger totalMs = (NSInteger)([self elapsed] * 1000.0);
    NSInteger ms = totalMs % 1000;
    NSInteger s  = (totalMs / 1000) % 60;
    NSInteger m  = totalMs / 60000;
    self.minutePill.numberLabel.text = [NSString stringWithFormat:@"%02ld", (long)m];
    self.secondPill.numberLabel.text = [NSString stringWithFormat:@"%02ld", (long)s];
    self.msLabel.text = [NSString stringWithFormat:@".%03ld", (long)ms];
}

- (void)refreshButtons {
    [self.startPauseButton setTitle:(self.running ? @"Pausar" : @"Iniciar") forState:UIControlStateNormal];
}

#pragma mark Aparência (cores, fonte e foto)

- (void)applyAppearance {
    if (!self.container || !self.minutePill || !self.secondPill || !self.msLabel || !self.startPauseButton || !self.resetButton) return;
    BOOL hasPhoto = (self.photoView.image != nil);
    self.container.backgroundColor = hasPhoto ? UIColor.clearColor : P14VTimerBackgroundColor(self.backgroundIndex);

    UIColor *fontColor = P14VTimerFontColor(self.fontColorIndex);
    UIFont *font = P14VTimerFontAtIndex(self.fontIndex, 26);

    // Com foto de fundo, as pílulas ganham um fundo escuro semitransparente
    // para os números continuarem legíveis por cima da imagem.
    UIColor *pillBg = hasPhoto ? [UIColor colorWithWhite:0.0 alpha:0.42] : (self.fontColorIndex==1 ? UIColor.whiteColor : [UIColor colorWithWhite:0.12 alpha:1]);

    for (P14VTimerPill *pill in @[self.minutePill, self.secondPill]) {
        pill.backgroundColor = pillBg;
        pill.numberLabel.textColor = fontColor;
        pill.numberLabel.font = font;
    }

    self.msLabel.textColor = fontColor;
    [self.startPauseButton setTitleColor:fontColor forState:UIControlStateNormal];
    [self.resetButton setTitleColor:fontColor forState:UIControlStateNormal];
}

- (void)setBackgroundIndex:(NSInteger)backgroundIndex {
    _backgroundIndex = backgroundIndex;
    self.photoView.image = nil;
    self.photoView.hidden = YES;
    [self applyAppearance];
}

- (void)setFontColorIndex:(NSInteger)fontColorIndex {
    _fontColorIndex = fontColorIndex;
    [self applyAppearance];
}

- (void)setFontIndex:(NSInteger)fontIndex {
    _fontIndex = fontIndex;
    [self applyAppearance];
}

#pragma mark Painel de configurações (mesmo estilo do painel do Chrono)

- (void)toggleSettings {
    if (self.settingsPanel) {
        [self.settingsPanel removeFromSuperview];
        self.settingsPanel = nil;
        return;
    }

    UIView *host = self.superview;
    if (!host) return;

    CGFloat width = 290.0;
    UIView *panel = [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 10)];
    panel.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.96];
    panel.layer.cornerRadius = 18;
    panel.layer.borderWidth = 1.0;
    panel.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.2].CGColor;
    self.settingsPanel = panel;
    [host addSubview:panel];

    UILabel *title = [UILabel new];
    title.text = @"VTimer";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
    title.frame = CGRectMake(16, 12, width - 90, 24);
    [panel addSubview:title];

    UIButton *ok = [self makePillButtonWithTitle:@"OK"];
    ok.frame = CGRectMake(width - 70, 10, 54, 28);
    [ok addTarget:self action:@selector(toggleSettings) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:ok];

    CGFloat y = 48;

    y = [self addSectionTitle:@"Fundo" toPanel:panel atY:y];
    y = [self addSwatchRowToPanel:panel atY:y isBackground:YES];

    y += 8;
    y = [self addSectionTitle:@"Cor da fonte" toPanel:panel atY:y];
    y = [self addSwatchRowToPanel:panel atY:y isBackground:NO];

    y += 8;
    y = [self addSectionTitle:@"Fonte" toPanel:panel atY:y];
    y = [self addFontGridToPanel:panel atY:y];

    y += 8;
    UIButton *photoBtn = [self makePillButtonWithTitle:@"Escolher foto de fundo"];
    photoBtn.backgroundColor = [UIColor colorWithRed:0.20 green:0.50 blue:0.95 alpha:1.0];
    photoBtn.frame = CGRectMake(14, y, width - 28, 34);
    [photoBtn addTarget:self action:@selector(pickPhoto) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:photoBtn];
    y += 42;

    UIButton *clearBtn = [self makePillButtonWithTitle:@"Remover foto"];
    clearBtn.frame = CGRectMake(14, y, width - 28, 30);
    [clearBtn addTarget:self action:@selector(clearPhoto) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:clearBtn];
    y += 44;

    CGFloat originX = MIN(MAX(0, self.center.x - width / 2.0), host.bounds.size.width - width);
    CGFloat originY = CGRectGetMaxY(self.frame) + 10.0;
    if (originY + y > host.bounds.size.height) {
        originY = CGRectGetMinY(self.frame) - y - 10.0;
    }
    panel.frame = CGRectMake(originX, originY, width, y);
}

- (CGFloat)addSectionTitle:(NSString *)text toPanel:(UIView *)panel atY:(CGFloat)y {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(14, y, panel.bounds.size.width - 28, 18)];
    l.text = text;
    l.textColor = [UIColor colorWithWhite:0.75 alpha:1.0];
    l.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    [panel addSubview:l];
    return y + 20;
}

- (CGFloat)addSwatchRowToPanel:(UIView *)panel atY:(CGFloat)y isBackground:(BOOL)isBackground {
    CGFloat size = 34.0;
    CGFloat spacing = 12.0;
    CGFloat totalWidth = size * 4 + spacing * 3;
    CGFloat startX = (panel.bounds.size.width - totalWidth) / 2.0;

    for (NSInteger i = 0; i < 4; i++) {
        P14VTimerSwatch *swatch = [P14VTimerSwatch buttonWithType:UIButtonTypeCustom];
        swatch.frame = CGRectMake(startX + i * (size + spacing), y, size, size);
        swatch.backgroundColor = isBackground ? P14VTimerBackgroundColor(i) : P14VTimerFontColor(i);
        swatch.layer.cornerRadius = size / 2.0;
        swatch.layer.borderWidth = 2.0;
        swatch.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.5].CGColor;
        swatch.optionIndex = i;
        [swatch addTarget:self
                   action:(isBackground ? @selector(tapBackgroundSwatch:) : @selector(tapFontColorSwatch:))
         forControlEvents:UIControlEventTouchUpInside];
        [panel addSubview:swatch];
    }

    return y + size + 10;
}

- (CGFloat)addFontGridToPanel:(UIView *)panel atY:(CGFloat)y {
    CGFloat width = (panel.bounds.size.width - 14 * 2 - 8) / 2.0;
    CGFloat height = 30.0;

    for (NSInteger i = 0; i < 8; i++) {
        NSInteger col = i % 2;
        NSInteger row = i / 2;
        UIButton *b = [self makePillButtonWithTitle:kP14VTimerFontLabels[i]];
        b.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
        b.tag = i;
        b.frame = CGRectMake(14 + col * (width + 8), y + row * (height + 6), width, height);
        [b addTarget:self action:@selector(tapFontButton:) forControlEvents:UIControlEventTouchUpInside];
        [panel addSubview:b];
    }

    return y + 4 * (height + 6) + 4;
}

- (void)tapBackgroundSwatch:(P14VTimerSwatch *)sender {
    self.backgroundIndex = sender.optionIndex;
}

- (void)tapFontColorSwatch:(P14VTimerSwatch *)sender {
    self.fontColorIndex = sender.optionIndex;
}

- (void)tapFontButton:(UIButton *)sender {
    self.fontIndex = sender.tag;
}

#pragma mark Foto de fundo

- (UIViewController *)hostViewController {
    UIResponder *responder = self;
    while ((responder = responder.nextResponder)) {
        if ([responder isKindOfClass:UIViewController.class]) return (UIViewController *)responder;
    }
    return nil;
}

- (void)pickPhoto {
    UIViewController *host = [self hostViewController];
    if (!host) return;

    if (@available(iOS 14.0, *)) {
        PHPickerConfiguration *config = [[PHPickerConfiguration alloc] init];
        config.filter = [PHPickerFilter imagesFilter];
        config.selectionLimit = 1;

        PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:config];
        picker.delegate = self;
        [host presentViewController:picker animated:YES completion:nil];
    } else {
        // iOS 13: exige NSPhotoLibraryUsageDescription no Info.plist do app
        // hospedeiro; sem isso o sistema recusa o acesso.
        if (![NSBundle.mainBundle objectForInfoDictionaryKey:@"NSPhotoLibraryUsageDescription"] || ![UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary]) return;
        UIImagePickerController *picker = [[UIImagePickerController alloc] init];
        picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
        picker.delegate = self;
        [host presentViewController:picker animated:YES completion:nil];
    }
}

- (void)clearPhoto {
    self.photoView.image = nil;
    self.photoView.hidden = YES;
    [self applyAppearance];
}

- (void)setPickedImage:(UIImage *)image {
    if (!image) return;
    self.photoView.image = image;
    self.photoView.hidden = NO;
    [self applyAppearance];
}

- (void)picker:(PHPickerViewController *)picker
    didFinishPicking:(NSArray<PHPickerResult *> *)results API_AVAILABLE(ios(14.0)) {
    [picker dismissViewControllerAnimated:YES completion:nil];

    PHPickerResult *result = results.firstObject;
    if (!result) return;

    __weak P14VTimerCard *weakSelf = self;
    [result.itemProvider loadObjectOfClass:UIImage.class
                          completionHandler:^(UIImage *image, NSError *error) {
        if (!image) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf setPickedImage:image];
        });
    }];
}

- (void)imagePickerController:(UIImagePickerController *)picker
 didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey, id> *)info {
    UIImage *image = info[UIImagePickerControllerOriginalImage];
    [picker dismissViewControllerAnimated:YES completion:nil];
    [self setPickedImage:image];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark Arrastar

- (void)onPan:(UIPanGestureRecognizer *)gesture {
    UIView *host = self.superview;
    if (!host) return;

    CGPoint translation = [gesture translationInView:host];
    CGFloat halfWidth = self.bounds.size.width / 2.0;
    CGFloat halfHeight = self.bounds.size.height / 2.0;
    CGFloat x = self.center.x + translation.x;
    CGFloat y = self.center.y + translation.y;

    x = fmax(halfWidth, fmin(x, host.bounds.size.width - halfWidth));
    y = fmax(halfHeight, fmin(y, host.bounds.size.height - halfHeight));

    self.center = CGPointMake(x, y);
    [gesture setTranslation:CGPointZero inView:host];

    if (self.settingsPanel) {
        [self.settingsPanel removeFromSuperview];
        self.settingsPanel = nil;
    }
}

- (void)invalidate {
    // Idempotente: pode ser chamado mais de uma vez durante troca de módulo.
    self.running = NO;
    [self.link invalidate];
    self.link = nil;
    [self.settingsPanel removeFromSuperview];
    self.settingsPanel = nil;
}

@end

static P14Window *gVTimerWindow;
static P14VTimerCard *gVTimerCard;

static void P14VTimerStart(void) {
    // UIKit só deve ser acessado na main thread. Alguns loaders de sideload
    // podem invocar callbacks fora dela; adiar evita uso inseguro de UIWindow.
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{ P14VTimerStart(); });
        return;
    }

    if (gVTimerWindow && gVTimerCard) {
        gVTimerWindow.hidden = NO;
        return;
    }

    // Não registra fontes via CGFont/CTFontManager no caminho de ativação.
    // Isso não é necessário para o funcionamento do timer e evita falhas
    // relacionadas a fontes embutidas/duplicadas em alguns ambientes sideload.

    UIApplication *app = UIApplication.sharedApplication;
    if (app.applicationState == UIApplicationStateBackground) return;

    UIWindowScene *scene = P14ForegroundWindowScene();
    if (!scene) {
        // Não criar uma UIWindow sem cena em apps scene-based: pode falhar
        // ou aparecer desconectada em iOS recentes.
        return;
    }

    CGRect screen = scene.coordinateSpace.bounds;
    if (CGRectIsEmpty(screen)) screen = UIScreen.mainScreen.bounds;

    P14Window *w = [[P14Window alloc] initWithWindowScene:scene];
    w.frame = screen;
    w.windowLevel = UIWindowLevelAlert + 1;
    w.backgroundColor = UIColor.clearColor;
    w.opaque = NO;

    UIViewController *vc = [[UIViewController alloc] init];
    vc.view.frame = screen;
    vc.view.backgroundColor = UIColor.clearColor;
    w.rootViewController = vc;

    CGFloat cardWidth = MIN(230.0, MAX(190.0, screen.size.width - 24.0));
    CGFloat cardHeight = 170.0;
    CGFloat cardX = MAX(12.0, (screen.size.width - cardWidth) / 2.0);
    CGFloat cardY = MAX(60.0, MIN(140.0, screen.size.height - cardHeight - 24.0));
    CGRect cardFrame = CGRectMake(cardX, cardY, cardWidth, cardHeight);

    P14VTimerCard *card = [[P14VTimerCard alloc] initWithFrame:cardFrame];
    if (!card) return;

    UIPanGestureRecognizer *pan =
        [[UIPanGestureRecognizer alloc] initWithTarget:card action:@selector(onPan:)];
    pan.delegate = card;
    [card addGestureRecognizer:pan];
    [vc.view addSubview:card];

    gVTimerWindow = w;
    gVTimerCard = card;
    [P14EmbeddedWindows() addObject:w];

    // Exibir depois que a janela, o controller e o cartão estiverem completos.
    w.hidden = NO;
}
static void P14VTimerStop(void) {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{ P14VTimerStop(); });
        return;
    }

    P14VTimerCard *card = gVTimerCard;
    P14Window *window = gVTimerWindow;
    gVTimerCard = nil;
    gVTimerWindow = nil;

    [card invalidate];
    window.hidden = YES;
    window.rootViewController = nil;
}


#pragma mark - AutoBoost (toques automáticos na área do boost)

static P14Window *gAutoBoostWindow;
static UIButton *gAutoBoostButton;
static BOOL gAutoBoostBusy = NO;

// Usa seletores privados dinamicamente para não exigir headers privados no build.
// Em iOS diferentes, a injeção de eventos pode ser bloqueada pelo sistema.
static void P14AutoBoostSendTap(CGPoint pointInScreen) {
    UIApplication *app = UIApplication.sharedApplication;
    UIWindow *targetWindow = nil;

    for (UIScene *scene in app.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) continue;
        UIWindowScene *ws = (UIWindowScene *)scene;
        if (ws.activationState != UISceneActivationStateForegroundActive) continue;
        for (UIWindow *candidate in ws.windows) {
            if (!candidate.hidden && candidate.alpha > 0.01 &&
                candidate != gAutoBoostWindow && candidate.windowLevel < UIWindowLevelAlert) {
                if (!targetWindow || candidate.isKeyWindow) targetWindow = candidate;
                if (candidate.isKeyWindow) break;
            }
        }
        if (targetWindow) break;
    }
    if (!targetWindow) return;

    CGPoint localPoint = [targetWindow convertPoint:pointInScreen fromWindow:nil];
    Class touchClass = NSClassFromString(@"UITouch");
    if (!touchClass) return;

    id touch = [[touchClass alloc] init];
    SEL setWindow = NSSelectorFromString(@"_setWindow:");
    SEL setView = NSSelectorFromString(@"_setView:");
    SEL setLocation = NSSelectorFromString(@"_setLocationInWindow:resetPrevious:");
    SEL setPhase = NSSelectorFromString(@"_setPhase:");
    SEL setTapCount = NSSelectorFromString(@"_setTapCount:");
    SEL setTimestamp = NSSelectorFromString(@"_setTimestamp:");

    if (![touch respondsToSelector:setWindow] ||
        ![touch respondsToSelector:setView] ||
        ![touch respondsToSelector:setLocation] ||
        ![touch respondsToSelector:setPhase]) return;

    ((void (*)(id, SEL, id))objc_msgSend)(touch, setWindow, targetWindow);
    UIView *hitView = [targetWindow hitTest:localPoint withEvent:nil] ?: targetWindow;
    ((void (*)(id, SEL, id))objc_msgSend)(touch, setView, hitView);
    ((void (*)(id, SEL, CGPoint, BOOL))objc_msgSend)(touch, setLocation, localPoint, YES);
    if ([touch respondsToSelector:setTapCount])
        ((void (*)(id, SEL, NSUInteger))objc_msgSend)(touch, setTapCount, (NSUInteger)1);

    Class eventClass = NSClassFromString(@"UIEvent");
    id event = [[eventClass alloc] init];
    SEL addTouch = NSSelectorFromString(@"_addTouch:forDelayedDelivery:");
    if (![event respondsToSelector:addTouch]) return;

    // A UITouch is reused for the down/up pair, as UIKit expects.
    if ([touch respondsToSelector:setTimestamp])
        ((void (*)(id, SEL, NSTimeInterval))objc_msgSend)(touch, setTimestamp, CACurrentMediaTime());
    ((void (*)(id, SEL, NSInteger))objc_msgSend)(touch, setPhase, 0); // UITouchPhaseBegan
    ((void (*)(id, SEL, id, BOOL))objc_msgSend)(event, addTouch, touch, NO);
    [app sendEvent:event];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.045 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        id endEvent = [[eventClass alloc] init];
        if ([touch respondsToSelector:setPhase])
            ((void (*)(id, SEL, NSInteger))objc_msgSend)(touch, setPhase, 3); // UITouchPhaseEnded
        if ([touch respondsToSelector:setTimestamp])
            ((void (*)(id, SEL, NSTimeInterval))objc_msgSend)(touch, setTimestamp, CACurrentMediaTime());
        ((void (*)(id, SEL, id, BOOL))objc_msgSend)(endEvent, addTouch, touch, NO);
        [app sendEvent:endEvent];
    });
}

static void P14AutoBoostTapButton(void);

@interface P14AutoBoostAction : NSObject
- (void)run;
@end

@implementation P14AutoBoostAction
- (void)run { P14AutoBoostTapButton(); }
@end

static void P14AutoBoostTapButton(void) {
    if (gAutoBoostBusy) return;
    gAutoBoostBusy = YES;

    // Desoculta o jogo por baixo do botão e toca em três pontos dentro da
    // região solicitada: X 4–45% da largura, Y 84–97% da altura.
    UIScreen *screen = UIScreen.mainScreen;
    CGRect bounds = screen.bounds;
    if (gAutoBoostWindow) gAutoBoostWindow.hidden = YES;

    CGFloat xs[] = { 0.04, 0.245, 0.45 };
    CGFloat ys[] = { 0.90, 0.905, 0.90 };
    for (NSUInteger i = 0; i < 3; i++) {
        CGPoint p = CGPointMake(CGRectGetMinX(bounds) + CGRectGetWidth(bounds) * xs[i],
                                CGRectGetMinY(bounds) + CGRectGetHeight(bounds) * ys[i]);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(i * 0.12 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            P14AutoBoostSendTap(p);
            if (i == 2) {
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.12 * NSEC_PER_SEC)),
                               dispatch_get_main_queue(), ^{
                    if (gAutoBoostWindow) gAutoBoostWindow.hidden = NO;
                    gAutoBoostBusy = NO;
                });
            }
        });
    }
}

static void P14AutoBoostStart(void) {
    if (gAutoBoostWindow) {
        gAutoBoostWindow.hidden = NO;
        return;
    }

    CGRect screen = UIScreen.mainScreen.bounds;
    UIWindowScene *scene = P14ForegroundWindowScene();
    P14Window *window = scene ? [[P14Window alloc] initWithWindowScene:scene]
                              : [[P14Window alloc] initWithFrame:screen];
    window.frame = screen;
    window.windowLevel = UIWindowLevelAlert + 120;
    window.backgroundColor = UIColor.clearColor;
    window.opaque = NO;

    UIViewController *vc = [UIViewController new];
    vc.view.backgroundColor = UIColor.clearColor;
    window.rootViewController = vc;

    CGFloat w = MIN(124.0, screen.size.width * 0.30);
    CGFloat h = 44.0;
    CGFloat x = screen.size.width * 0.04;
    CGFloat y = screen.size.height * 0.84;
    x = MIN(MAX(0, x), screen.size.width - w);
    y = MIN(MAX(0, y), screen.size.height - h);

    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.frame = CGRectMake(x, y, w, h);
    button.backgroundColor = [UIColor colorWithRed:0.95 green:0.22 blue:0.12 alpha:0.92];
    button.layer.cornerRadius = 14.0;
    button.layer.borderWidth = 1.0;
    button.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.75].CGColor;
    button.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightHeavy];
    [button setTitle:@"⚡ AutoBoost" forState:UIControlStateNormal];
    [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    // Target mantido pela associação para continuar vivo enquanto o botão existir.
    id target = [P14AutoBoostAction new];
    objc_setAssociatedObject(button, "P14AutoBoostTarget", target, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [button addTarget:target action:@selector(run) forControlEvents:UIControlEventTouchUpInside];

    [vc.view addSubview:button];
    window.hidden = NO;
    gAutoBoostWindow = window;
    gAutoBoostButton = button;
    [P14EmbeddedWindows() addObject:window];
}

static void P14AutoBoostStop(void) {
    gAutoBoostBusy = NO;
    gAutoBoostButton = nil;
    gAutoBoostWindow.hidden = YES;
    gAutoBoostWindow.rootViewController = nil;
    gAutoBoostWindow = nil;
}


#pragma mark - Atribuição de janelas por dylib

// Verdadeiro se o dylib com esse nome já está carregado no processo
// (por exemplo, quando foi injetado e abriu junto com o app).
static BOOL P14ImageLoaded(NSString *file) {
    uint32_t count = _dyld_image_count();

    for (uint32_t i = 0; i < count; i++) {
        const char *name = _dyld_get_image_name(i);

        if (!name) {
            continue;
        }

        NSString *last = [[NSString stringWithUTF8String:name] lastPathComponent];

        if ([last caseInsensitiveCompare:file] == NSOrderedSame) {
            return YES;
        }
    }

    return NO;
}

static BOOL P14ClassFromFile(Class cls, NSString *file) {
    if (!cls) {
        return NO;
    }

    const char *image = class_getImageName(cls);

    if (!image) {
        return NO;
    }

    NSString *last = [[NSString stringWithUTF8String:image] lastPathComponent];
    return [last caseInsensitiveCompare:file] == NSOrderedSame;
}

static BOOL P14ViewTreeFromFile(UIView *view, NSString *file, int depth) {
    if (!view) {
        return NO;
    }

    if (P14ClassFromFile(object_getClass(view), file)) {
        return YES;
    }

    if (depth <= 0) {
        return NO;
    }

    for (UIView *sub in view.subviews) {
        if (P14ViewTreeFromFile(sub, file, depth - 1)) {
            return YES;
        }
    }

    return NO;
}

// Descobre se uma janela foi criada por um dylib específico, olhando a
// classe da janela, do view controller e das views (só em janelas acima
// do nível normal, para nunca esconder a janela do jogo).
static BOOL P14WindowFromFile(UIWindow *window, NSString *file) {
    if (!window) {
        return NO;
    }

    if (P14ClassFromFile(object_getClass(window), file)) {
        return YES;
    }

    UIViewController *root = window.rootViewController;

    if (root) {
        if (P14ClassFromFile(object_getClass(root), file)) {
            return YES;
        }

        if (root.isViewLoaded &&
            P14ClassFromFile(object_getClass(root.view), file)) {
            return YES;
        }
    }

    if (window.windowLevel > UIWindowLevelNormal) {
        return P14ViewTreeFromFile(window, file, 3);
    }

    return NO;
}

#pragma mark - Menu

@interface P14Menu : UIViewController

@property (nonatomic, strong) NSArray<P14Module *> *modules;
@property (nonatomic, strong) UIImageView *icon;
@property (nonatomic, strong) UIVisualEffectView *panel;
@property (nonatomic, strong) UIScrollView *panelScroll;
@property (nonatomic, strong) UILabel *toast;
@property (nonatomic, strong) P14Window *window;

@property (nonatomic, assign) BOOL panelVisible;
@property (nonatomic, assign) BOOL isBooting;

@end

static __weak P14Menu *gMenu;

@implementation P14Menu

#pragma mark Inicialização

+ (void)bootAttempt:(NSInteger)attempt {
    if (gMenu || attempt > 120) {
        return;
    }

    UIWindowScene *scene = P14ForegroundWindowScene();

    if (!scene) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                      (int64_t)(0.5 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            [self bootAttempt:attempt + 1];
        });
        return;
    }

    P14Menu *menu = [P14Menu new];

    P14Window *window = [[P14Window alloc] initWithWindowScene:scene];
    window.windowLevel = UIWindowLevelAlert + 1000.0;
    window.backgroundColor = UIColor.clearColor;
    window.opaque = NO;
    window.rootViewController = menu;
    window.hidden = NO;

    menu.window = window;
    gMenu = menu;

    // Dylibs que já abriram junto com o app ficam escondidos até "Ativar".
    [menu startPreloadedScan];

    [menu showToast:@"Made by player14sbs" duration:3.0];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = UIColor.clearColor;

    // LiveSplit, Chrono e Floating Clock/iOSTimer são embutidos (sem dylib externo).
    P14Module *liveSplit = P14MakeModule(@"LiveSplit", nil, YES, NO);
    liveSplit.startBlock = ^{ P14LiveStart(); };
    liveSplit.stopBlock = ^{ P14LiveStop(); };

    P14Module *chrono = P14MakeModule(@"Chrono", nil, YES, NO);
    chrono.startBlock = ^{ [[P14ChronoOverlay shared] start]; };
    chrono.stopBlock = ^{ [[P14ChronoOverlay shared] stop]; };

    P14Module *floatingClock = P14MakeModule(@"Floating Clock", nil, YES, NO);
    floatingClock.startBlock = ^{ P14FloatStart(); };
    floatingClock.stopBlock = ^{ P14FloatStop(); };

    P14Module *dsDigital = P14MakeModule(@"IOSTimer", nil, YES, NO);
    dsDigital.startBlock = ^{ P14DSDigitalStart(); };
    dsDigital.stopBlock = ^{ P14DSDigitalStop(); };

    // Satella: ao tocar, abre o link de instalação do Satella_Jailed.dylib.
    P14Module *satella = P14MakeModule(@"Satella", nil, NO, YES);
    satella.linkURL = @"https://www.mediafire.com/file/r6pc9jvtbcpy782/Satella_Jailed.dylib/file";

    P14Module *fpsCounter = P14MakeModule(@"FPS Counter", nil, NO, NO);
    fpsCounter.startBlock = ^{ P14FPSStart(); };
    fpsCounter.stopBlock = ^{ P14FPSStop(); };

    // PiP Float: cronômetro flutuante próprio (1 toque pausa/retoma, 2 toques
    // reinicia, botão roxo troca de modo). Entra na mesma exclusividade dos
    // outros cronômetros — só um fica visível por vez — e não liga sozinho
    // ao ativar: fica parado em 00:00 até o primeiro toque no cartão.
    P14Module *pipFloat = P14MakeModule(@"PiP Float", nil, YES, NO);
    pipFloat.startBlock = ^{ [[P14PipFloat shared] setup]; };
    pipFloat.stopBlock = ^{
        [[P14PipFloat shared] pause];
        [[P14PipFloat shared] reset];
        [[P14PipFloat shared] teardown];
    };

    // VTimer: cronômetro próprio com botões Iniciar/Pausar e Reiniciar, mais
    // o sistema de toques (1 toque inicia/pausa, 2 toques rápidos reinicia),
    // e um menu de aparência (cor de fundo, cor da fonte, 8 fontes, foto de
    // fundo). Entra na mesma exclusividade dos outros cronômetros.
    P14Module *vtimer = P14MakeModule(@"VTimer", nil, YES, NO);
    vtimer.startBlock = ^{ P14VTimerStart(); };
    vtimer.stopBlock = ^{ P14VTimerStop(); };

    P14Module *autoBoost = P14MakeModule(@"AutoBoost", nil, YES, NO);
    autoBoost.startBlock = ^{ P14AutoBoostStart(); };
    autoBoost.stopBlock = ^{ P14AutoBoostStop(); };

    self.modules = @[liveSplit, chrono, satella, floatingClock, dsDigital, fpsCounter, pipFloat, vtimer, autoBoost];

    [self buildIcon];
    [self buildPanel];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];

    [self clampIcon];
    [self refreshButtons];
}

#pragma mark Ícone

- (void)buildIcon {
    UIImage *image = nil;

    if (P14IconBase64.length > 0) {
        NSData *data = [[NSData alloc] initWithBase64EncodedString:P14IconBase64
                                                            options:0];
        if (data.length > 0) {
            image = [UIImage imageWithData:data];
        }
    }

    // Fallback leve se o Base64 não estiver definido.
    if (!image) {
        if (@available(iOS 13.0, *)) {
            image = [UIImage systemImageNamed:@"gamecontroller.fill"];
        }
    }

    self.icon = [[UIImageView alloc] initWithImage:image];
    self.icon.frame = [self restoredIconFrame];

    self.icon.contentMode = UIViewContentModeScaleAspectFill;
    self.icon.clipsToBounds = YES;
    self.icon.userInteractionEnabled = YES;
    self.icon.backgroundColor = [UIColor colorWithWhite:0.10 alpha:0.95];

    self.icon.layer.cornerRadius = 14.0;
    self.icon.layer.borderWidth = 2.0;
    self.icon.layer.borderColor = P14Accent().CGColor;

    UITapGestureRecognizer *tap =
        [[UITapGestureRecognizer alloc] initWithTarget:self
                                                action:@selector(tapIcon)];

    UIPanGestureRecognizer *pan =
        [[UIPanGestureRecognizer alloc] initWithTarget:self
                                                action:@selector(panIcon:)];

    [self.icon addGestureRecognizer:tap];
    [self.icon addGestureRecognizer:pan];

    UILabel *versionTag = [[UILabel alloc] initWithFrame:CGRectMake(0,P14IconSize-13,P14IconSize,13)];
    versionTag.text = @"V2.2"; versionTag.textAlignment=NSTextAlignmentCenter;
    versionTag.font=[UIFont monospacedSystemFontOfSize:9 weight:UIFontWeightBold];
    versionTag.textColor=UIColor.whiteColor; versionTag.backgroundColor=P14Accent();
    [self.icon addSubview:versionTag];
    [self.view addSubview:self.icon];
}

- (CGRect)restoredIconFrame {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;

    BOOL hasX = [defaults objectForKey:P14IconPositionXKey] != nil;
    BOOL hasY = [defaults objectForKey:P14IconPositionYKey] != nil;

    if (hasX && hasY) {
        CGFloat x = [defaults doubleForKey:P14IconPositionXKey];
        CGFloat y = [defaults doubleForKey:P14IconPositionYKey];

        return CGRectMake(x, y, P14IconSize, P14IconSize);
    }

    return CGRectMake(20.0, 90.0, P14IconSize, P14IconSize);
}

- (void)saveIconPosition {
    if (!self.icon) {
        return;
    }

    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    [defaults setDouble:self.icon.frame.origin.x
                 forKey:P14IconPositionXKey];
    [defaults setDouble:self.icon.frame.origin.y
                 forKey:P14IconPositionYKey];
}

- (void)clampIcon {
    if (!self.icon) {
        return;
    }

    UIEdgeInsets safeInsets = self.view.safeAreaInsets;
    CGRect safeBounds = UIEdgeInsetsInsetRect(self.view.bounds, safeInsets);

    // Garante que o botão continue acessível mesmo após rotação,
    // mudança de tamanho ou abertura em outra cena.
    CGRect frame = self.icon.frame;

    frame.origin.x = MAX(CGRectGetMinX(safeBounds),
                         MIN(CGRectGetMinX(frame),
                             CGRectGetMaxX(safeBounds) - CGRectGetWidth(frame)));

    frame.origin.y = MAX(CGRectGetMinY(safeBounds),
                         MIN(CGRectGetMinY(frame),
                             CGRectGetMaxY(safeBounds) - CGRectGetHeight(frame)));

    self.icon.frame = frame;
}

- (void)panIcon:(UIPanGestureRecognizer *)gesture {
    UIView *view = gesture.view;

    CGPoint translation = [gesture translationInView:self.view];

    view.center = CGPointMake(view.center.x + translation.x,
                              view.center.y + translation.y);

    [gesture setTranslation:CGPointZero inView:self.view];

    if (gesture.state == UIGestureRecognizerStateEnded ||
        gesture.state == UIGestureRecognizerStateCancelled) {

        [self clampIcon];
        [self saveIconPosition];
    }
}

- (void)tapIcon {
    self.panelVisible = !self.panelVisible;

    [self updatePanelVisibilityAnimated:YES];
}

#pragma mark Painel

- (void)buildPanel {
    CGFloat top=88, footerHeight=48;
    CGFloat height=top+P14RowHeight*self.modules.count+footerHeight;
    self.panel=[[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemChromeMaterialDark]];
    self.panel.frame=CGRectMake(0,0,P14PanelWidth,height);
    self.panel.layer.cornerRadius=24;
    self.panel.layer.cornerCurve=kCACornerCurveContinuous;
    self.panel.layer.borderWidth=0.8;
    self.panel.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.20].CGColor;
    self.panel.clipsToBounds=YES;
    self.panel.hidden=YES; self.panel.alpha=0;
    self.panelScroll=[[UIScrollView alloc] initWithFrame:self.panel.contentView.bounds];
    self.panelScroll.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
    self.panelScroll.contentSize=CGSizeMake(P14PanelWidth,height);
    [self.panel.contentView addSubview:self.panelScroll];
    UIImage *logo=[UIImage imageWithData:[[NSData alloc] initWithBase64EncodedString:P14IconBase64 options:0]];
    UIImageView *brand=[[UIImageView alloc] initWithImage:logo];
    brand.frame=CGRectMake(13,14,48,48); brand.layer.cornerRadius=12; brand.clipsToBounds=YES;
    [self.panelScroll addSubview:brand];
    UILabel *title=[[UILabel alloc] initWithFrame:CGRectMake(72,13,193,28)];
    title.text=@"VT14 / MENU"; title.textColor=UIColor.whiteColor;
    title.font=[UIFont systemFontOfSize:22 weight:UIFontWeightHeavy];
    [self.panelScroll addSubview:title];
    UILabel *version=[[UILabel alloc] initWithFrame:CGRectMake(73,43,205,16)];
    version.text=[NSString stringWithFormat:@"V%@  •  PERFORMANCE EDITION",P14BuildVersion];
    version.font=[UIFont monospacedSystemFontOfSize:9 weight:UIFontWeightMedium]; version.textColor=P14Accent();
    [self.panelScroll addSubview:version];
    UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem];
    close.frame=CGRectMake(P14PanelWidth-42,14,30,30);
    [close setImage:[UIImage systemImageNamed:@"xmark.circle.fill"] forState:UIControlStateNormal];
    close.tintColor=[UIColor colorWithWhite:0.8 alpha:1];
    [close addTarget:self action:@selector(tapIcon) forControlEvents:UIControlEventTouchUpInside];
    [self.panelScroll addSubview:close];
    NSDictionary *icons=@{@"LiveSplit":@"flag.checkered",@"Chrono":@"timer",@"Floating Clock":@"clock",@"IOSTimer":@"stopwatch",@"FPS Counter":@"speedometer",@"PiP Float":@"rectangle.on.rectangle",@"VTimer":@"slider.horizontal.3",@"Satella":@"arrow.down.circle",@"AutoBoost":@"bolt.fill"};
    NSDictionary *descs=@{@"LiveSplit":@"Splits e tempo de corrida",@"Chrono":@"Dígitos animados e ajustes",@"Floating Clock":@"Fontes, tamanho e cores",@"IOSTimer":@"Cronômetro digital compacto",@"FPS Counter":@"Metal / taxa da tela",@"PiP Float":@"Três formatos flutuantes",@"VTimer":@"Aparência e controles",@"Satella":@"Instalação externa",@"AutoBoost":@"Utilitário"};
    UILabel *section=[[UILabel alloc] initWithFrame:CGRectMake(15,65,250,18)];
    section.text=@"MÓDULOS"; section.font=[UIFont systemFontOfSize:10 weight:UIFontWeightBold]; section.textColor=[UIColor colorWithWhite:0.55 alpha:1];
    [self.panelScroll addSubview:section];
    for (NSUInteger i=0;i<self.modules.count;i++) {
        P14Module *module=self.modules[i];
        CGFloat y=top+P14RowHeight*i;
        UIView *row=[[UIView alloc] initWithFrame:CGRectMake(10,y+2,P14PanelWidth-20,P14RowHeight-5)];
        row.backgroundColor=[UIColor colorWithWhite:1 alpha:0.06]; row.layer.cornerRadius=13;
        [self.panelScroll addSubview:row];
        UIImageView *symbol=[[UIImageView alloc] initWithImage:[UIImage systemImageNamed:icons[module.title]?:@"circle"]];
        symbol.frame=CGRectMake(20,y+16,25,25); symbol.contentMode=UIViewContentModeScaleAspectFit; symbol.tintColor=P14Accent();
        [self.panelScroll addSubview:symbol];
        UILabel *label=[[UILabel alloc] initWithFrame:CGRectMake(56,y+7,166,22)];
        label.text=module.title; label.textColor=UIColor.whiteColor; label.font=[UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
        [self.panelScroll addSubview:label];
        UILabel *sub=[[UILabel alloc] initWithFrame:CGRectMake(56,y+29,166,18)];
        sub.text=descs[module.title]?:@""; sub.font=[UIFont systemFontOfSize:10]; sub.textColor=[UIColor colorWithWhite:0.66 alpha:1];
        [self.panelScroll addSubview:sub];
        UIButton *button=[UIButton buttonWithType:UIButtonTypeSystem];
        button.frame=CGRectMake(P14PanelWidth-88,y+10,68,34); button.tag=(NSInteger)i;
        button.layer.cornerRadius=11; button.titleLabel.font=[UIFont systemFontOfSize:11 weight:UIFontWeightBold];
        [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [button addTarget:self action:@selector(tapModule:) forControlEvents:UIControlEventTouchUpInside];
        module.button=button;
        [self.panelScroll addSubview:button];
    }
    UIButton *footer=[UIButton buttonWithType:UIButtonTypeSystem];
    footer.frame=CGRectMake(10,height-40,P14PanelWidth-20,32);
    [footer setTitle:@"Discord  /  8rrymDSh3s" forState:UIControlStateNormal];
    [footer setTitleColor:P14Accent() forState:UIControlStateNormal];
    footer.titleLabel.font=[UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    [footer addTarget:self action:@selector(openDiscord) forControlEvents:UIControlEventTouchUpInside];
    [self.panelScroll addSubview:footer];
    [self.view addSubview:self.panel];
    [self refreshButtons];
}
- (void)openDiscord {
    NSURL *url=[NSURL URLWithString:@"https://discord.gg/8rrymDSh3s"];
    if(url) [UIApplication.sharedApplication openURL:url options:@{} completionHandler:nil];
}

- (void)updatePanelVisibilityAnimated:(BOOL)animated {
    if (self.panelVisible) {
        [self.view bringSubviewToFront:self.panel];
        self.panel.hidden = NO;

        if (!animated) {
            self.panel.alpha = 1.0;
            return;
        }

        self.panel.alpha = 0.0;
        self.panel.transform = CGAffineTransformMakeScale(0.94, 0.94);

        [UIView animateWithDuration:0.18
                         animations:^{
            self.panel.alpha = 1.0;
            self.panel.transform = CGAffineTransformIdentity;
        }];
    } else {
        if (!animated) {
            self.panel.alpha = 0.0;
            self.panel.hidden = YES;
            return;
        }

        [UIView animateWithDuration:0.15
                         animations:^{
            self.panel.alpha = 0.0;
            self.panel.transform =
                CGAffineTransformMakeScale(0.96, 0.96);
        }
                         completion:^(BOOL finished) {
            if (!self.panelVisible) {
                self.panel.hidden = YES;
                self.panel.transform = CGAffineTransformIdentity;
            }
        }];
    }
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    if (self.panel) {
        CGFloat available = MAX(120, CGRectGetHeight(self.view.bounds) - self.view.safeAreaInsets.top - self.view.safeAreaInsets.bottom - 20);
        self.panel.bounds = CGRectMake(0,0,P14PanelWidth,MIN(self.panelScroll.contentSize.height,available));
        self.panel.center =
            CGPointMake(CGRectGetMidX(self.view.bounds),
                        CGRectGetMidY(self.view.bounds));
    }

    [self clampIcon];
}

#pragma mark Toast

- (void)showToast:(NSString *)text duration:(NSTimeInterval)duration {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.toast.layer removeAllAnimations];
        [self.toast removeFromSuperview];
        self.toast = nil;

        UILabel *label = [UILabel new];

        label.text = [NSString stringWithFormat:@"  %@  ", text];
        label.textColor = UIColor.whiteColor;
        label.backgroundColor =
            [UIColor colorWithWhite:0.05 alpha:0.90];

        label.font = [UIFont systemFontOfSize:15.0
                                        weight:UIFontWeightBold];

        label.textAlignment = NSTextAlignmentCenter;
        label.numberOfLines = 0;
        label.layer.cornerRadius = 14.0;
        label.clipsToBounds = YES;

        CGFloat maxWidth =
            MAX(100.0, self.view.bounds.size.width - 40.0);

        CGSize size =
            [label sizeThatFits:CGSizeMake(maxWidth, 200.0)];

        CGFloat width = MIN(size.width, maxWidth);
        CGFloat height = size.height + 16.0;

        CGFloat top = self.view.safeAreaInsets.top + 12.0;

        label.frame =
            CGRectMake((self.view.bounds.size.width - width) / 2.0,
                       top,
                       width,
                       height);

        label.alpha = 0.0;
        label.autoresizingMask =
            UIViewAutoresizingFlexibleLeftMargin |
            UIViewAutoresizingFlexibleRightMargin;

        [self.view addSubview:label];
        self.toast = label;

        [UIView animateWithDuration:0.20
                         animations:^{
            label.alpha = 1.0;
        }];

        __weak UILabel *weakLabel = label;

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                      (int64_t)(duration * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            UILabel *strongLabel = weakLabel;

            if (!strongLabel) {
                return;
            }

            [UIView animateWithDuration:0.30
                             animations:^{
                strongLabel.alpha = 0.0;
            }
                             completion:^(BOOL finished) {
                [strongLabel removeFromSuperview];
            }];
        });
    });
}

#pragma mark Módulos

- (void)tapModule:(UIButton *)button {
    NSInteger index = button.tag;

    if (index < 0 || index >= (NSInteger)self.modules.count) {
        return;
    }

    P14Module *module = self.modules[index];

    if (module.linkURL.length > 0) {
        NSURL *url = [NSURL URLWithString:module.linkURL];

        if (url) {
            [UIApplication.sharedApplication openURL:url
                                             options:@{}
                                   completionHandler:nil];
        } else {
            [self showToast:@"Link inválido." duration:2.5];
        }

        return;
    }

    if (module.onlyActivate) {
        if (!module.active) {
            [self activateModule:module];
        }
    } else if (module.active) {
        [self deactivateModule:module];
    } else {
        [self activateModule:module];
    }

    [self refreshButtons];
}

- (void)refreshButtons {
    for (P14Module *module in self.modules) {
        UIButton *button = module.button;

        if (!button) {
            continue;
        }

        if (module.linkURL.length > 0) {
            [button setTitle:@"Instalar"
                    forState:UIControlStateNormal];

            button.backgroundColor =
                [UIColor colorWithRed:0.20
                                green:0.50
                                 blue:0.95
                                alpha:1.0];

            button.enabled = YES;
        } else if (module.onlyActivate && module.active) {
            [button setTitle:@"Ativado"
                    forState:UIControlStateNormal];

            button.backgroundColor =
                [UIColor colorWithWhite:0.35 alpha:1.0];

            button.enabled = NO;
        } else if (module.active) {
            [button setTitle:@"Desativar"
                    forState:UIControlStateNormal];

            button.backgroundColor =
                [UIColor colorWithWhite:0.27 alpha:1];

            button.enabled = YES;
        } else {
            [button setTitle:@"Ativar"
                    forState:UIControlStateNormal];

            button.backgroundColor =
                P14Accent();

            button.enabled = YES;
        }
    }
}

- (void)applyVisibilityToModule:(P14Module *)module {
    if (!module) {
        return;
    }

    for (UIWindow *window in module.windows.allObjects) {
        if (!window) {
            continue;
        }

        window.hidden = !module.active;
    }
}

- (void)activateModule:(P14Module *)module {
    if (!module) {
        return;
    }

    // Módulos exclusivos não podem ficar ativos simultaneamente.
    if (module.exclusive) {
        for (P14Module *other in self.modules) {
            if (other == module ||
                !other.exclusive ||
                !other.active) {
                continue;
            }

            [self deactivateModule:other];
        }
    }

    if (module.startBlock) {
        module.startBlock();
        module.loaded = YES;
        module.active = YES;
        return;
    }

    if (!module.loaded && ![self loadModule:module]) {
        return;
    }

    module.active = YES;
    [self applyVisibilityToModule:module];
}

- (void)deactivateModule:(P14Module *)module {
    if (!module) {
        return;
    }

    module.active = NO;

    if (module.stopBlock) {
        module.stopBlock();
        module.loaded = NO;
    }

    [self applyVisibilityToModule:module];
}

#pragma mark Carregamento

- (NSArray<NSString *> *)candidatePathsForFile:(NSString *)file {
    NSBundle *mainBundle = NSBundle.mainBundle;
    NSMutableArray<NSString *> *paths = [NSMutableArray array];

    if (mainBundle.privateFrameworksPath.length > 0) {
        [paths addObject:
         [mainBundle.privateFrameworksPath
          stringByAppendingPathComponent:file]];
    }

    if (mainBundle.bundlePath.length > 0) {
        [paths addObject:
         [mainBundle.bundlePath
          stringByAppendingPathComponent:file]];

        [paths addObject:
         [[mainBundle.bundlePath
           stringByAppendingPathComponent:@"Frameworks"]
          stringByAppendingPathComponent:file]];
    }

    Dl_info info = {0};

    if (dladdr((const void *)&P14AllWindows, &info) &&
        info.dli_fname != NULL) {

        NSString *loadedPath =
            [NSString stringWithUTF8String:info.dli_fname];

        if (loadedPath.length > 0) {
            NSString *directory =
                [loadedPath stringByDeletingLastPathComponent];

            [paths addObject:
             [directory stringByAppendingPathComponent:file]];
        }
    }

    [paths addObject:
     [@"/Library/MobileSubstrate/DynamicLibraries"
      stringByAppendingPathComponent:file]];

    // Remove duplicatas preservando a ordem.
    NSMutableOrderedSet *unique =
        [NSMutableOrderedSet orderedSetWithArray:paths];

    return unique.array;
}

- (BOOL)loadModule:(P14Module *)module {
    if (module.loaded) {
        return YES;
    }

    if (module.file.length == 0) {
        [self showToast:@"Arquivo do módulo inválido." duration:3.0];
        return NO;
    }

    NSSet<UIWindow *> *baseline = P14AllWindows();

    // Se o dylib já foi carregado (injetado), não precisa de dlopen.
    if (P14ImageLoaded(module.file)) {
        module.loaded = YES;
        [self beginWindowScanForModule:module baseline:baseline];
        return YES;
    }

    void *handle = NULL;
    NSString *loadedPath = nil;

    for (NSString *path in [self candidatePathsForFile:module.file]) {
        if (![NSFileManager.defaultManager
              fileExistsAtPath:path]) {
            continue;
        }

        dlerror();

        handle = dlopen(path.fileSystemRepresentation,
                        RTLD_NOW | RTLD_GLOBAL);

        if (handle) {
            loadedPath = path;
            break;
        }
    }

    // Fallback para o loader resolver pelo nome.
    if (!handle) {
        dlerror();
        handle = dlopen(module.file.UTF8String,
                        RTLD_NOW | RTLD_GLOBAL);

        if (handle) {
            loadedPath = module.file;
        }
    }

    if (!handle) {
        const char *error = dlerror();

        NSString *message =
            [NSString stringWithFormat:
             @"Erro ao carregar %@\n%s",
             module.file,
             error ? error : "arquivo não encontrado"];

        [self showToast:message duration:5.0];
        return NO;
    }

    module.handle = handle;
    module.loaded = YES;

    // Após o dlopen, algumas bibliotecas criam janelas/overlays
    // de forma assíncrona. Fazemos uma varredura limitada no tempo.
    [self beginWindowScanForModule:module baseline:baseline];

    NSString *shortPath =
        loadedPath.lastPathComponent.length > 0
        ? loadedPath.lastPathComponent
        : module.file;

    [self showToast:
     [NSString stringWithFormat:@"%@ carregado", shortPath]
           duration:2.0];

    return YES;
}

- (void)beginWindowScanForModule:(P14Module *)module
                         baseline:(NSSet<UIWindow *> *)baseline {

    __weak P14Menu *weakSelf = self;
    __weak P14Module *weakModule = module;

    NSInteger iterations =
        (NSInteger)ceil(P14WindowScanDuration /
                        P14WindowScanInterval);

    for (NSInteger i = 0; i <= iterations; i++) {
        NSTimeInterval delay = i * P14WindowScanInterval;

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                      (int64_t)(delay * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{

            P14Menu *self = weakSelf;
            P14Module *module = weakModule;

            if (!self || !module) {
                return;
            }

            NSMutableSet<UIWindow *> *claimed =
                [NSMutableSet setWithSet:baseline];

            if (self.window) {
                [claimed addObject:self.window];
            }

            [claimed addObjectsFromArray:P14EmbeddedWindows().allObjects];

            for (P14Module *other in self.modules) {
                if (other == module) {
                    continue;
                }

                [claimed addObjectsFromArray:
                 other.windows.allObjects];
            }

            for (UIWindow *window in P14AllWindows()) {
                if ([claimed containsObject:window]) {
                    continue;
                }

                // Não captura janelas pertencentes ao menu.
                if (window == self.window) {
                    continue;
                }

                [module.windows addObject:window];
            }

            // Atribuição precisa: janelas cujas classes pertencem ao dylib.
            for (UIWindow *window in P14AllWindows()) {
                if (window == self.window) {
                    continue;
                }

                if (P14WindowFromFile(window, module.file)) {
                    [module.windows addObject:window];
                }
            }

            [self applyVisibilityToModule:module];
        });
    }
}

#pragma mark Dylibs já carregados

- (void)startPreloadedScan {
    __weak P14Menu *weakSelf = self;

    for (NSInteger i = 0; i < 100; i++) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                      (int64_t)(0.2 * i * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{

            P14Menu *self = weakSelf;

            if (!self) {
                return;
            }

            for (P14Module *module in self.modules) {
                if (module.startBlock ||
                    module.file.length == 0 ||
                    !P14ImageLoaded(module.file)) {
                    continue;
                }

                module.loaded = YES;

                for (UIWindow *window in P14AllWindows()) {
                    if (window == self.window) {
                        continue;
                    }

                    if (P14WindowFromFile(window, module.file)) {
                        [module.windows addObject:window];
                    }
                }

                [self applyVisibilityToModule:module];
            }
        });
    }
}

#pragma mark Ciclo de vida

- (void)reapplyAll {
    if (!self) {
        return;
    }

    for (P14Module *module in self.modules) {
        [self applyVisibilityToModule:module];
    }

    if (self.window) {
        self.window.hidden = NO;
    }

    [self clampIcon];
}

@end

#pragma mark - Entrada

static void P14ReapplyAll(void) {
    P14Menu *menu = gMenu;

    if (!menu) {
        return;
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        [menu reapplyAll];
    });
}

__attribute__((constructor))
static void P14Init(void) {
    NSLog(@"[P14Menu] Build %@ loaded", P14BuildVersion);
    dispatch_async(dispatch_get_main_queue(), ^{
        [P14Menu bootAttempt:0];

        [[NSNotificationCenter defaultCenter]
            addObserverForName:UIApplicationDidBecomeActiveNotification
                      object:nil
                       queue:NSOperationQueue.mainQueue
                  usingBlock:^(NSNotification *notification) {

            (void)notification;

            if (!gMenu) {
                [P14Menu bootAttempt:0];
                return;
            }

            // Reaplica imediatamente e após pequenos atrasos para
            // acompanhar reconstruções de UI feitas pelo app.
            P14ReapplyAll();

            NSArray<NSNumber *> *delays =
                @[@0.2, @0.6, @1.5];

            for (NSNumber *number in delays) {
                dispatch_after(
                    dispatch_time(DISPATCH_TIME_NOW,
                                  (int64_t)(number.doubleValue *
                                            NSEC_PER_SEC)),
                    dispatch_get_main_queue(), ^{
                        P14ReapplyAll();
                    });
            }
        }];
    });
}
