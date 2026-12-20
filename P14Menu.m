// P14Menu v1.0 · UIKit overlays for iPhone. Build using scripts/build.sh.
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
#import <math.h>
#import <WebKit/WebKit.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

#pragma mark - Configuração

#import <CoreText/CoreText.h>
#import "P14Identity.h"
#import <mach-o/loader.h>
#import <stdatomic.h>
#import <stdbool.h>
#import <TargetConditionals.h>
#import <mach/mach_time.h>
#import <os/lock.h>

static NSString *const P14BuildVersion = @"1.0";
static NSString *const P14Commit = @P14_COMMIT;

// Local language choice is isolated from the host application's locale.
static NSString *const P14LanguageKey=@"VT14.Menu.Language";
static NSArray<NSString *> *P14LanguageCodes(void) { return @[@"pt",@"fr",@"en",@"zh",@"de",@"es"]; }
static NSArray<NSString *> *P14LanguageNames(void) { return @[@"Português",@"Français",@"English",@"中文",@"Deutsch",@"Español"]; }
static NSString *P14Language(void) {
    NSString *code=[NSUserDefaults.standardUserDefaults stringForKey:P14LanguageKey];
    return [P14LanguageCodes() containsObject:code]?code:@"pt";
}
static NSDictionary<NSString *,NSArray<NSString *> *> *P14Translations(void) {
    static NSDictionary *table; static dispatch_once_t once;
    dispatch_once(&once,^{ table=@{
        @"Idioma":@[@"Language",@"Langue",@"语言",@"Sprache",@"Idioma"],
        @"Escolha seu idioma":@[@"Choose your language",@"Choisissez votre langue",@"选择语言",@"Sprache auswählen",@"Elige tu idioma"],
        @"Fechar":@[@"Close",@"Fermer",@"关闭",@"Schließen",@"Cerrar"],
        @"Fechar menu":@[@"Close menu",@"Fermer le menu",@"关闭菜单",@"Menü schließen",@"Cerrar menú"],
        @"CRONÔMETROS":@[@"TIMERS",@"CHRONOMÈTRES",@"计时器",@"STOPPUHREN",@"CRONÓMETROS"],
        @"FERRAMENTAS":@[@"TOOLS",@"OUTILS",@"工具",@"WERKZEUGE",@"HERRAMIENTAS"],
        @"Ativar":@[@"Enable",@"Activer",@"启用",@"Aktivieren",@"Activar"],
        @"●  Ativo":@[@"●  Active",@"●  Actif",@"●  已启用",@"●  Aktiv",@"●  Activo"],
        @"Abrir ↗":@[@"Open ↗",@"Ouvrir ↗",@"打开 ↗",@"Öffnen ↗",@"Abrir ↗"],
        @"Iniciar":@[@"Start",@"Démarrer",@"开始",@"Starten",@"Iniciar"],
        @"Pausar":@[@"Pause",@"Pause",@"暂停",@"Pausieren",@"Pausar"],
        @"Reiniciar":@[@"Reset",@"Réinitialiser",@"重置",@"Zurücksetzen",@"Reiniciar"],
        @"INICIAR":@[@"START",@"DÉMARRER",@"开始",@"START",@"INICIAR"],
        @"PAUSAR":@[@"PAUSE",@"PAUSE",@"暂停",@"PAUSE",@"PAUSAR"],
        @"VOLTAR":@[@"RESUME",@"REPRENDRE",@"继续",@"FORTSETZEN",@"CONTINUAR"],
        @"Chrono 4.0 · Ajustes":@[@"Chrono 4.0 · Settings",@"Chrono 4.0 · Réglages",@"Chrono 4.0 · 设置",@"Chrono 4.0 · Einstellungen",@"Chrono 4.0 · Ajustes"],
        @"Tamanho":@[@"Size",@"Taille",@"大小",@"Größe",@"Tamaño"],
        @"Arredondamento":@[@"Corner radius",@"Arrondi",@"圆角",@"Eckenradius",@"Redondeo"],
        @"Cor dos dígitos":@[@"Digit color",@"Couleur des chiffres",@"数字颜色",@"Ziffernfarbe",@"Color de dígitos"],
        @"Fundo":@[@"Background",@"Fond",@"背景",@"Hintergrund",@"Fondo"],
        @"Opacidade":@[@"Opacity",@"Opacité",@"不透明度",@"Deckkraft",@"Opacidad"],
        @"Animação dos dígitos":@[@"Digit animation",@"Animation des chiffres",@"数字动画",@"Ziffernanimation",@"Animación de dígitos"],
        @"Milissegundos":@[@"Milliseconds",@"Millisecondes",@"毫秒",@"Millisekunden",@"Milisegundos"],
        @"Escurecer após 3 segundos":@[@"Dim after 3 seconds",@"Assombrir après 3 s",@"3秒后变暗",@"Nach 3 s abdunkeln",@"Atenuar tras 3 segundos"],
        @"Trocar fonte":@[@"Change font",@"Changer la police",@"更换字体",@"Schrift ändern",@"Cambiar fuente"],
        @"Cor do fundo":@[@"Background color",@"Couleur du fond",@"背景颜色",@"Hintergrundfarbe",@"Color de fondo"],
        @"Opacidade do fundo":@[@"Background opacity",@"Opacité du fond",@"背景不透明度",@"Hintergrunddeckkraft",@"Opacidad del fondo"],
        @"Mostrar décimos":@[@"Show tenths",@"Afficher les dixièmes",@"显示十分之一秒",@"Zehntel anzeigen",@"Mostrar décimas"],
        @"Mostrar milissegundos":@[@"Show milliseconds",@"Afficher les millisecondes",@"显示毫秒",@"Millisekunden anzeigen",@"Mostrar milisegundos"],
        @"Cor da fonte":@[@"Font color",@"Couleur du texte",@"字体颜色",@"Schriftfarbe",@"Color de fuente"],
        @"Fonte":@[@"Font",@"Police",@"字体",@"Schriftart",@"Fuente"],
        @"Escolher foto de fundo":@[@"Choose background photo",@"Choisir une photo de fond",@"选择背景照片",@"Hintergrundfoto wählen",@"Elegir foto de fondo"],
        @"Remover foto":@[@"Remove photo",@"Supprimer la photo",@"移除照片",@"Foto entfernen",@"Eliminar foto"],
        @"seg":@[@"sec",@"s",@"秒",@"Sek.",@"seg"],
        @"min":@[@"min",@"min",@"分",@"Min.",@"min"],
        @"h":@[@"h",@"h",@"时",@"h",@"h"],
        @"Link inválido.":@[@"Invalid link.",@"Lien invalide.",@"链接无效。",@"Ungültiger Link.",@"Enlace no válido."],
        @"VTimer precisa de uma janela ativa.":@[@"VTimer needs an active window.",@"VTimer nécessite une fenêtre active.",@"VTimer 需要活动窗口。",@"VTimer benötigt ein aktives Fenster.",@"VTimer necesita una ventana activa."],
        @"DPad precisa de uma janela ativa.":@[@"DPad needs an active window.",@"DPad nécessite une fenêtre active.",@"DPad 需要活动窗口。",@"DPad benötigt ein aktives Fenster.",@"DPad necesita una ventana activa."],
        @"Arquivo do módulo inválido.":@[@"Invalid module file.",@"Fichier de module invalide.",@"模块文件无效。",@"Ungültige Moduldatei.",@"Archivo de módulo no válido."],
        @"Iniciar ou pausar":@[@"Start or pause",@"Démarrer ou mettre en pause",@"开始或暂停",@"Starten oder pausieren",@"Iniciar o pausar"],
        @"Cor; segure para mudar fonte":@[@"Color; hold to change font",@"Couleur ; maintenir pour changer la police",@"颜色；长按更换字体",@"Farbe; halten zum Schriftwechsel",@"Color; mantén para cambiar la fuente"],
        @"Trocar formato do cronômetro":@[@"Change timer format",@"Changer le format du chronomètre",@"切换计时器格式",@"Stoppuhrformat ändern",@"Cambiar formato del cronómetro"],
        @"AutoBoost, três toques":@[@"AutoBoost, three taps",@"AutoBoost, trois appuis",@"AutoBoost，三次点击",@"AutoBoost, drei Berührungen",@"AutoBoost, tres toques"],
        @"Envio indisponível":@[@"Input unavailable",@"Entrée indisponible",@"输入不可用",@"Eingabe nicht verfügbar",@"Entrada no disponible"],
        @"Arrastar para cima":@[@"Swipe up",@"Glisser vers le haut",@"向上滑动",@"Nach oben wischen",@"Deslizar hacia arriba"],
        @"Arrastar para baixo":@[@"Swipe down",@"Glisser vers le bas",@"向下滑动",@"Nach unten wischen",@"Deslizar hacia abajo"],
        @"Arrastar para a esquerda":@[@"Swipe left",@"Glisser à gauche",@"向左滑动",@"Nach links wischen",@"Deslizar a la izquierda"],
        @"Arrastar para a direita":@[@"Swipe right",@"Glisser à droite",@"向右滑动",@"Nach rechts wischen",@"Deslizar a la derecha"],
        @"Mover DPad":@[@"Move DPad",@"Déplacer le DPad",@"移动方向键",@"DPad verschieben",@"Mover DPad"],
        @"Redimensionar DPad":@[@"Resize DPad",@"Redimensionner le DPad",@"调整方向键大小",@"DPad-Größe ändern",@"Cambiar tamaño del DPad"],
        @"LiveSplit. Toque para iniciar ou pausar; dois toques para zerar.":@[@"LiveSplit. Tap to start or pause; double-tap to reset.",@"LiveSplit. Touchez pour démarrer ou mettre en pause ; deux appuis pour réinitialiser.",@"LiveSplit。轻触开始或暂停，双击重置。",@"LiveSplit. Tippen zum Starten oder Pausieren; doppeltippen zum Zurücksetzen.",@"LiveSplit. Toca para iniciar o pausar; dos toques para reiniciar."],
        @"Floating Stopwatch. Um toque inicia ou pausa, dois zeram, segure para trocar a fonte.":@[@"Floating Stopwatch. Tap to start or pause, double-tap to reset, hold to change font.",@"Floating Stopwatch. Touchez pour démarrer ou mettre en pause, deux appuis pour réinitialiser, maintenez pour changer la police.",@"Floating Stopwatch。轻触开始或暂停，双击重置，长按更换字体。",@"Floating Stopwatch. Tippen zum Starten oder Pausieren, doppeltippen zum Zurücksetzen, halten zum Schriftwechsel.",@"Floating Stopwatch. Toca para iniciar o pausar, dos toques para reiniciar, mantén para cambiar la fuente."],
        @"Desempenho. Toque para ver a origem e o tempo por quadro.":@[@"Performance. Tap for source and frame time.",@"Performance. Touchez pour la source et le temps par image.",@"性能。轻触查看来源和帧时间。",@"Leistung. Tippen für Quelle und Framezeit.",@"Rendimiento. Toca para ver la fuente y el tiempo por fotograma."],
        @"Metal · apresentados":@[@"Metal · presented",@"Metal · présentées",@"Metal · 已呈现",@"Metal · dargestellt",@"Metal · presentados"],
        @"DisplayLink · estimativa UI":@[@"DisplayLink · UI estimate",@"DisplayLink · estimation UI",@"DisplayLink · 界面估算",@"DisplayLink · UI-Schätzung",@"DisplayLink · estimación UI"],
        @"Tela até %ld Hz · plist ProMotion %@":@[@"Screen up to %ld Hz · ProMotion plist %@",@"Écran jusqu’à %ld Hz · plist ProMotion %@",@"屏幕最高 %ld Hz · ProMotion plist %@",@"Display bis %ld Hz · ProMotion plist %@",@"Pantalla hasta %ld Hz · plist ProMotion %@"],
        @"sim":@[@"yes",@"oui",@"是",@"ja",@"sí"],
        @"não":@[@"no",@"non",@"否",@"nein",@"no"]
    }; });
    return table;
}
static NSUInteger P14LanguageColumn(NSString *code) {
    return [@[@"en",@"fr",@"zh",@"de",@"es"] indexOfObject:code];
}
static NSString *P14TranslateFor(NSString *key,NSString *code) {
    if(!key) return nil;
    NSUInteger index=P14LanguageColumn(code);
    NSArray *values=P14Translations()[key];
    return index!=NSNotFound && index<values.count ? values[index] : key;
}
static NSString *P14T(NSString *key) { return P14TranslateFor(key,P14Language()); }
static NSString *P14Relocalize(NSString *value,NSString *oldCode) {
    if(!value) return nil;
    for(NSString *key in P14Translations()) {
        if([value isEqualToString:P14TranslateFor(key,oldCode)]) return P14T(key);
    }
    return value;
}
static void P14RelocalizeView(UIView *view,NSString *oldCode) {
    if([view isKindOfClass:UILabel.class]) {
        UILabel *l=(UILabel *)view;
        NSString *next=P14Relocalize(l.text,oldCode);
        if(![next isEqualToString:l.text] && next) l.text=next;
    }
    if([view isKindOfClass:UIButton.class]) {
        UIButton *b=(UIButton *)view;
        NSString *title=[b titleForState:UIControlStateNormal];
        NSString *next=P14Relocalize(title,oldCode);
        if(next && ![next isEqualToString:title]) [b setTitle:next forState:UIControlStateNormal];
    }
    NSString *label=view.accessibilityLabel;
    if(label) view.accessibilityLabel=P14Relocalize(label,oldCode);
    for(UIView *child in view.subviews) P14RelocalizeView(child,oldCode);
}


static NSString *P14LoadedIdentity(void) {
    Dl_info info = {0};
    if (!dladdr((const void *)&P14LoadedIdentity, &info) || !info.dli_fbase) return @"UUID indisponível";
    const struct mach_header_64 *header = info.dli_fbase;
    if (header->magic != MH_MAGIC_64) return @"UUID indisponível";
    const struct load_command *command = (const void *)(header + 1);
    for (uint32_t i = 0; i < header->ncmds; i++) {
        if (command->cmd == LC_UUID) {
            const struct uuid_command *uuid = (const void *)command;
            return [[NSUUID alloc] initWithUUIDBytes:uuid->uuid].UUIDString;
        }
        command = (const void *)((const char *)command + command->cmdsize);
    }
    return @"UUID indisponível";
}

static NSString *P14LoadedImages(void) {
    Dl_info own = {0};
    dladdr((const void *)&P14LoadedImages, &own);
    NSMutableArray *lines = [NSMutableArray arrayWithObject:
        [NSString stringWithFormat:@"Imagem: %s", own.dli_fname ?: "?"]];
    for (NSString *name in @[@"P14Menu", @"P14VTimerCard", @"P14LiveView"]) {
        Class legacy = NSClassFromString(name);
        if (legacy) [lines addObject:[NSString stringWithFormat:@"Classe antiga %@ em %s", name, class_getImageName(legacy) ?: "?"]];
    }
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *name = _dyld_get_image_name(i);
        if (!name || _dyld_get_image_header(i) == own.dli_fbase) continue;
        NSString *file = [NSString stringWithUTF8String:name];
        if ([file.lastPathComponent.lowercaseString containsString:@"p14menu"] ||
            [@[@"LiveTimer.dylib", @"FloatingTimer.dylib", @"FZxc.dylib"] containsObject:file.lastPathComponent])
            [lines addObject:file];
    }
    return [lines componentsJoinedByString:@"\n"];
}

static NSString *const P14IconPositionXKey = @"P14Menu.IconPositionX";
static NSString *const P14IconPositionYKey = @"P14Menu.IconPositionY";

static const CGFloat P14IconSize = 56.0;
static const CGFloat P14PanelWidth = 318.0;
static const CGFloat P14RowHeight = 48.0;
static UIColor *P14Accent(void) { return [UIColor colorWithRed:168.0/255 green:85.0/255 blue:247.0/255 alpha:1]; }
static const NSTimeInterval P14WindowScanDuration = 6.0;
static const NSTimeInterval P14WindowScanInterval = 0.10;

#pragma mark - Janela pass-through

__attribute__((objc_runtime_name("VT14V1_P14Window")))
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

__attribute__((objc_runtime_name("VT14V1_P14Module")))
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

    UIWindowScene *keyScene = application.keyWindow.windowScene;
    if (keyScene.activationState == UISceneActivationStateForegroundActive && keyScene) return keyScene;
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

__attribute__((objc_runtime_name("VT14V1_P14ChronoPill")))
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

__attribute__((objc_runtime_name("VT14V1_P14ChronoOverlay")))
@interface P14ChronoOverlay : NSObject
@property (nonatomic, strong) P14Window *window;
@property (nonatomic, strong) UIView *container;
@property (nonatomic, strong) P14ChronoPill *hourPill, *minutePill, *secondPill;
@property (nonatomic, strong) UILabel *msLabel;
@property (nonatomic, strong) UIView *settings;
@property (nonatomic, strong) UILabel *sizeValueLabel, *roundValueLabel;
@property (nonatomic, strong) NSTimer *ticker, *dimTimer;
@property (nonatomic) BOOL rolling, showMS, autoDim;
@property (nonatomic) CFTimeInterval lastTap;
@property (nonatomic) CGFloat opacity;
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
    self.lastTap=0;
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
    [self.dimTimer invalidate]; self.dimTimer = nil;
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
    CGFloat w = 116;
    self.container = [[UIView alloc] initWithFrame:CGRectMake(16, 100, w, 48)];
    self.container.backgroundColor = UIColor.clearColor;
    [root addSubview:self.container];
    self.hourPill = [[P14ChronoPill alloc] initWithSuffix:@""];
    self.minutePill = [[P14ChronoPill alloc] initWithSuffix:@""];
    self.secondPill = [[P14ChronoPill alloc] initWithSuffix:@""];
    NSArray *pills = @[self.hourPill, self.minutePill, self.secondPill];
    for (NSInteger i=0; i<3; i++) {
        P14ChronoPill *pill = pills[i];
        pill.frame = CGRectMake(i*39,0,37,29);
        pill.layer.borderWidth = 0;
        pill.layer.cornerRadius = 4;
        pill.backgroundColor = UIColor.blackColor;
        pill.digits.frame = pill.bounds;
        pill.digits.font = [UIFont monospacedDigitSystemFontOfSize:17 weight:UIFontWeightBold];
        pill.digits.textAlignment = NSTextAlignmentCenter;
        [self.container addSubview:pill];
    }
    self.msLabel = [[UILabel alloc] initWithFrame:CGRectMake(73,29,42,17)];
    self.msLabel.textAlignment = NSTextAlignmentRight;
    self.msLabel.textColor = UIColor.lightGrayColor;
    self.msLabel.font = [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightRegular];
    [self.container addSubview:self.msLabel];
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    [defaults registerDefaults:@{@"VT14.Chrono.Roll":@YES, @"VT14.Chrono.Opacity":@1, @"VT14.Chrono.Size":@1, @"VT14.Chrono.Round":@4}];
    self.rolling = [defaults boolForKey:@"VT14.Chrono.Roll"];
    self.showMS = [defaults boolForKey:@"VT14.Chrono.MS"];
    self.autoDim = [defaults boolForKey:@"VT14.Chrono.Dim"];
    self.opacity = [defaults doubleForKey:@"VT14.Chrono.Opacity"];
    self.msLabel.hidden = !self.showMS;
    self.container.bounds = CGRectMake(0,0,116,self.showMS ? 48 : 29);
    [self wakeClock];
    UITapGestureRecognizer *single = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onSingleTap)];

    UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(onLongPress:)];
    lp.minimumPressDuration = 0.6;
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)];
    [self.container addGestureRecognizer:single];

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
    CGFloat W = MIN(290,root.bounds.size.width-12), H = MIN(505,root.bounds.size.height-22);
    UIScrollView *settings = [[UIScrollView alloc] initWithFrame:CGRectMake(0,0,W,H)];
    settings.contentSize = CGSizeMake(W,505);
    settings.autoresizingMask = UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleBottomMargin | UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin;
    self.settings = settings;
    self.settings.center = CGPointMake(root.bounds.size.width / 2, root.bounds.size.height / 2);
    self.settings.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.96];
    self.settings.layer.cornerRadius = 18;
    self.settings.hidden = YES;
    [root addSubview:self.settings];

    UILabel *title = [self labelWithText:P14T(@"Chrono 4.0 · Ajustes") frame:CGRectMake(16, 12, 200, 28)];
    title.font = [UIFont boldSystemFontOfSize:18];
    [self.settings addSubview:title];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(W - 52, 12, 40, 28);
    [close setTitle:@"OK" forState:UIControlStateNormal];
    [close setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [close addTarget:self action:@selector(closeSettings) forControlEvents:UIControlEventTouchUpInside];
    [self.settings addSubview:close];

    // Tamanho
    [self.settings addSubview:[self labelWithText:P14T(@"Tamanho") frame:CGRectMake(16, 52, 80, 24)]];
    self.sizeValueLabel = [self labelWithText:@"100%" frame:CGRectMake(W - 76, 52, 60, 24)];
    self.sizeValueLabel.textAlignment = NSTextAlignmentRight;
    [self.settings addSubview:self.sizeValueLabel];
    UISlider *sz = [[UISlider alloc] initWithFrame:CGRectMake(16, 80, W - 32, 30)];
    sz.minimumValue = 0.5; sz.maximumValue = 1.6; sz.value = 1.0;
    [sz addTarget:self action:@selector(sizeChanged:) forControlEvents:UIControlEventValueChanged];
    [self.settings addSubview:sz];

    // Arredondamento
    [self.settings addSubview:[self labelWithText:P14T(@"Arredondamento") frame:CGRectMake(16, 120, 120, 24)]];
    self.roundValueLabel = [self labelWithText:@"10" frame:CGRectMake(W - 76, 120, 60, 24)];
    self.roundValueLabel.textAlignment = NSTextAlignmentRight;
    [self.settings addSubview:self.roundValueLabel];
    UISlider *rd = [[UISlider alloc] initWithFrame:CGRectMake(16, 148, W - 32, 30)];
    rd.minimumValue = 0; rd.maximumValue = 28; rd.value = 10;
    [rd addTarget:self action:@selector(roundChanged:) forControlEvents:UIControlEventValueChanged];
    [self.settings addSubview:rd];

    // Cor dos numeros (tag 100+i) e do fundo (tag 200+i)
    [self.settings addSubview:[self labelWithText:P14T(@"Cor dos dígitos") frame:CGRectMake(16, 190, 120, 24)]];
    [self addSwatchRowAtY:218 tagBase:100 colors:self.palette];

    [self.settings addSubview:[self labelWithText:P14T(@"Fundo") frame:CGRectMake(16, 258, 140, 24)]];
    NSArray *bgs = @[
        [UIColor colorWithRed:0.02 green:0.03 blue:0.04 alpha:1],
        [UIColor colorWithWhite:0.18 alpha:1],
        [UIColor colorWithRed:0.30 green:0.20 blue:0.55 alpha:1],
        [UIColor colorWithRed:0.55 green:0.10 blue:0.10 alpha:1],
        [UIColor colorWithRed:0.08 green:0.30 blue:0.45 alpha:1],
        [UIColor colorWithWhite:0 alpha:0.35]
    ];
    [self addSwatchRowAtY:286 tagBase:200 colors:bgs];
    [self.settings addSubview:[self labelWithText:P14T(@"Opacidade") frame:CGRectMake(16, 322, 150, 24)]];
    UISlider *opacity = [[UISlider alloc] initWithFrame:CGRectMake(16, 348, W-32, 28)];
    opacity.minimumValue = 0.25; opacity.maximumValue = 1; opacity.value = self.opacity;
    opacity.tintColor = P14Accent();
    [opacity addTarget:self action:@selector(opacityChanged:) forControlEvents:UIControlEventValueChanged];
    [self.settings addSubview:opacity];
    NSArray *labels = @[P14T(@"Animação dos dígitos"),P14T(@"Milissegundos"),P14T(@"Escurecer após 3 segundos")];
    BOOL states[] = {self.rolling,self.showMS,self.autoDim};
    for (NSInteger i=0;i<3;i++) {
        CGFloat y = 386+i*38;
        [settings addSubview:[self labelWithText:labels[i] frame:CGRectMake(16,y,208,32)]];
        UISwitch *toggle = [[UISwitch alloc] initWithFrame:CGRectMake(W-65,y,50,32)];
        toggle.tag = i; toggle.on = states[i];
        [toggle addTarget:self action:@selector(changeOption:) forControlEvents:UIControlEventValueChanged];
        [settings addSubview:toggle];
    }
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    sz.value = [defaults doubleForKey:@"VT14.Chrono.Size"]; [self sizeChanged:sz];
    rd.value = [defaults doubleForKey:@"VT14.Chrono.Round"]; [self roundChanged:rd];
    for (NSString *key in @[@"VT14.Chrono.Text",@"VT14.Chrono.BG"]) {
        UIButton *button = (UIButton *)[settings viewWithTag:[defaults integerForKey:key]];
        if ([button isKindOfClass:UIButton.class]) [self swatchTapped:button];
    }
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
    [NSUserDefaults.standardUserDefaults setInteger:b.tag forKey:isText ? @"VT14.Chrono.Text" : @"VT14.Chrono.BG"];
    for (P14ChronoPill *p in @[self.hourPill, self.minutePill, self.secondPill]) {
        if (isText) { p.digits.textColor = c; p.suffix.textColor = c; }
        else        { p.backgroundColor = c; }
    }
    if (isText) self.msLabel.textColor = c;
    
}

- (void)sizeChanged:(UISlider *)s {
    self.container.transform = CGAffineTransformMakeScale(s.value, s.value);
    [NSUserDefaults.standardUserDefaults setFloat:s.value forKey:@"VT14.Chrono.Size"];
    self.sizeValueLabel.text = [NSString stringWithFormat:@"%d%%", (int)(s.value * 100)];
}

- (void)roundChanged:(UISlider *)s {
    for (P14ChronoPill *p in @[self.hourPill, self.minutePill, self.secondPill]) p.layer.cornerRadius = s.value;
    [NSUserDefaults.standardUserDefaults setFloat:s.value forKey:@"VT14.Chrono.Round"];
    self.roundValueLabel.text = [NSString stringWithFormat:@"%d", (int)s.value];
}

- (void)changeOption:(UISwitch *)sender {
    NSArray *keys = @[@"VT14.Chrono.Roll",@"VT14.Chrono.MS",@"VT14.Chrono.Dim"];
    [NSUserDefaults.standardUserDefaults setBool:sender.on forKey:keys[sender.tag]];
    if (sender.tag==0) self.rolling = sender.on;
    if (sender.tag==1) {
        self.showMS = sender.on; self.msLabel.hidden = !sender.on;
        self.container.bounds = CGRectMake(0,0,116,sender.on ? 48 : 29);
    }
    if (sender.tag==2) self.autoDim = sender.on;
    [self render]; [self wakeClock];
}
- (void)wakeClock {
    [self.dimTimer invalidate]; self.dimTimer = nil;
    self.container.alpha = self.opacity;
    if (self.autoDim) {
        self.dimTimer = [NSTimer scheduledTimerWithTimeInterval:3 repeats:NO block:^(NSTimer *timer) {
            [UIView animateWithDuration:0.25 animations:^{ self.container.alpha = self.opacity*0.2; }];
        }];
    }
}
- (void)opacityChanged:(UISlider *)s {
    self.opacity = s.value;
    [NSUserDefaults.standardUserDefaults setFloat:s.value forKey:@"VT14.Chrono.Opacity"];
    [self wakeClock];
}

- (void)closeSettings {
    [UIView animateWithDuration:0.2 animations:^{ self.settings.alpha = 0; }
                     completion:^(BOOL f) { self.settings.hidden = YES; self.settings.alpha = 1; }];
}

- (void)openSettings {
    [self wakeClock];
    self.settings.alpha = 0;
    self.settings.hidden = NO;
    [self.settings.superview bringSubviewToFront:self.settings];
    [UIView animateWithDuration:0.2 animations:^{ self.settings.alpha = 1; }];
}

#pragma mark Gestos


- (void)onSingleTap {
    CFTimeInterval now=CACurrentMediaTime();
    BOOL reset=self.lastTap>0 && now-self.lastTap<=0.28;
    self.lastTap=reset?0:now;
    [self wakeClock];
    if (reset) [self reset]; else if (self.running) [self pause]; else [self resume];
    
}

- (void)onDoubleTap {
    [self wakeClock];
    [self reset];
    
}

- (void)onLongPress:(UILongPressGestureRecognizer *)g {
    if (g.state == UIGestureRecognizerStateBegan) {  [self openSettings]; }
}

- (void)onPan:(UIPanGestureRecognizer *)g {
    [self wakeClock];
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
    [self render];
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
    [self.hourPill setValue:hr animated:(self.running && self.rolling && !UIAccessibilityIsReduceMotionEnabled())];
    [self.minutePill setValue:min animated:(self.running && self.rolling && !UIAccessibilityIsReduceMotionEnabled())];
    [self.secondPill setValue:sec animated:(self.running && self.rolling && !UIAccessibilityIsReduceMotionEnabled())];
    if (self.showMS) self.msLabel.text = [NSString stringWithFormat:@"%03ld",(long)ms];
}

@end


#pragma mark - Módulo embutido: LiveSplit

typedef NS_ENUM(NSInteger,P14LiveState) { P14LiveStateReset, P14LiveStateRunning, P14LiveStatePaused };
static const CGFloat P14LiveWidth = 158, P14LiveHeight = 42;
static UIColor *P14RGB(unsigned rgb) {
    return [UIColor colorWithRed:((rgb >> 16) & 255)/255.0 green:((rgb >> 8) & 255)/255.0 blue:(rgb & 255)/255.0 alpha:1];
}
static UILabel *P14Label(UIView *parent, CGRect frame, UIFont *font, NSTextAlignment align) {
    UILabel *label = [[UILabel alloc] initWithFrame:frame];
    label.font = font;
    label.textAlignment = align;
    label.textColor = UIColor.whiteColor;
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = 0.6;
    [parent addSubview:label];
    return label;
}
static NSString *P14SplitTime(double seconds) {
    long long cs = (long long)floor(fmax(0,seconds)*100);
    if (cs >= 360000) return [NSString stringWithFormat:@"%lld:%02lld:%02lld.%02lld",cs/360000,cs/6000%60,cs/100%60,cs%100];
    if (cs >= 6000) return [NSString stringWithFormat:@"%lld:%02lld.%02lld",cs/6000,cs/100%60,cs%100];
    return [NSString stringWithFormat:@"%lld.%02lld",cs/100,cs%100];
}
static void P14Gradient(UIView *view, unsigned top, unsigned bottom) {
    CAGradientLayer *layer = [CAGradientLayer layer];
    layer.frame = view.bounds;
    layer.colors = @[(id)P14RGB(top).CGColor, (id)P14RGB(bottom).CGColor];
    [view.layer insertSublayer:layer atIndex:0];
}

__attribute__((objc_runtime_name("VT14V1_P14LiveView")))
@interface P14LiveView : UIView
@property(nonatomic,strong) UILabel *label;
@property(nonatomic,strong) CADisplayLink *link;
@property(nonatomic) P14LiveState state;
@property(nonatomic) double startTime, accumulated, lastTap;
@end
@implementation P14LiveView
- (instancetype)initWithFrame:(CGRect)frame {
    if (!(self=[super initWithFrame:frame])) return nil;
    self.backgroundColor=P14RGB(0x111111);
    self.layer.cornerRadius=4; self.clipsToBounds=YES;
    self.layer.borderWidth=0.5; self.layer.borderColor=P14RGB(0x333333).CGColor;
    P14Gradient(self,0x232323,0x090909);
    _label=P14Label(self,CGRectInset(self.bounds,7,0),[UIFont boldSystemFontOfSize:32],NSTextAlignmentRight);
    _label.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
    UITapGestureRecognizer *tap=[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onTap)];
    [self addGestureRecognizer:tap];
    [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
    self.accessibilityLabel=P14T(@"LiveSplit. Toque para iniciar ou pausar; dois toques para zerar.");
    [self resetRun];
    return self;
}
- (double)elapsed { return self.accumulated+(self.state==P14LiveStateRunning ? CACurrentMediaTime()-self.startTime : 0); }
- (void)invalidate { [self.link invalidate]; self.link=nil; }
- (void)resetRun { [self invalidate]; self.state=P14LiveStateReset; self.accumulated=0; self.lastTap=0; [self drawTime:nil]; }
- (void)onTap {
    CFTimeInterval now=CACurrentMediaTime();
    if (self.lastTap>0 && now-self.lastTap<=0.28) { [self resetRun]; return; }
    self.lastTap=now; [self toggleRun];
}
- (void)toggleRun {
    if (self.state==P14LiveStateRunning) {
        self.accumulated=self.elapsed; self.state=P14LiveStatePaused; [self invalidate];
    } else {
        self.startTime=CACurrentMediaTime(); self.state=P14LiveStateRunning;
        self.link=[CADisplayLink displayLinkWithTarget:self selector:@selector(drawTime:)];
        self.link.preferredFramesPerSecond=60;
        [self.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    }
    [self drawTime:nil];
}
- (void)drawTime:(CADisplayLink *)sender {
    NSString *time=P14SplitTime(self.elapsed);
    unsigned colors[]={0xACACAC,0x00CC36,0x7A7A7A};
    NSMutableAttributedString *digits=[[NSMutableAttributedString alloc] initWithString:time attributes:@{NSForegroundColorAttributeName:P14RGB(colors[self.state]), NSFontAttributeName:[UIFont monospacedDigitSystemFontOfSize:32 weight:UIFontWeightBold]}];
    [digits addAttribute:NSFontAttributeName value:[UIFont monospacedDigitSystemFontOfSize:19 weight:UIFontWeightBold] range:NSMakeRange(time.length-3,3)];
    self.label.attributedText=digits;
}
- (void)drag:(UIPanGestureRecognizer *)g {
    UIView *host = self.superview;
    CGPoint d = [g translationInView:host];
    CGRect safe = UIEdgeInsetsInsetRect(host.bounds,host.safeAreaInsets);
    CGRect f = CGRectOffset(self.frame,d.x,d.y);
    f.origin.x = MAX(CGRectGetMinX(safe),MIN(f.origin.x,CGRectGetMaxX(safe)-f.size.width));
    f.origin.y = MAX(CGRectGetMinY(safe),MIN(f.origin.y,CGRectGetMaxY(safe)-f.size.height));
    self.frame = f; [g setTranslation:CGPointZero inView:host];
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

__attribute__((objc_runtime_name("VT14V1_P14FloatDigits")))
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

__attribute__((objc_runtime_name("VT14V1_P14FloatCard")))
@interface P14FloatCard : UIView
@property (nonatomic) BOOL going;
@property (nonatomic) CFTimeInterval t0;
@property (nonatomic) CFTimeInterval banked;
@property (nonatomic) NSInteger tint;
@property (nonatomic) NSInteger fontIndex;
@property (nonatomic) NSInteger backgroundIndex;
@property (nonatomic, strong) P14FloatDigits *digits;
@property(nonatomic) CGFloat faceOpacity;
@property(nonatomic) BOOL showMilliseconds;
@property (nonatomic, strong) UIButton *playBtn;
@property (nonatomic, strong) UIButton *resetBtn;
@property (nonatomic, strong) UIButton *tintBtn;
@property (nonatomic, strong) CADisplayLink *link;
@end

@implementation P14FloatCard

- (instancetype)initWithOrigin:(CGPoint)o {
    CGRect f = CGRectMake(o.x, o.y, 216, 82);
    self = [super initWithFrame:f];
    if (!self) return nil;

    self.backgroundColor = [UIColor blackColor];
    self.layer.cornerRadius = 10;
    self.layer.borderWidth=0.5;
    self.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.22].CGColor;
    self.layer.shadowColor = [UIColor blackColor].CGColor;
    self.layer.shadowOpacity = 0.45;
    self.layer.shadowRadius = 8;
    self.layer.shadowOffset = CGSizeMake(0, 3);

    self.digits =
        [[P14FloatDigits alloc] initWithFrame:CGRectMake(5, 1, 206, 44)];
    UIFont *font = [UIFont monospacedDigitSystemFontOfSize:44 weight:UIFontWeightRegular];
    if (!font) font = [UIFont systemFontOfSize:40];
    self.digits.font = font;
    [self addSubview:self.digits];

    self.playBtn = [self roundButton:@"" x:63 action:@selector(onPlay)];
    self.resetBtn = [self roundButton:@"" x:113 action:@selector(onReset)];
    [self.resetBtn setImage:[UIImage systemImageNamed:@"arrow.counterclockwise"] forState:UIControlStateNormal];
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d registerDefaults:@{@"VT14.Float.Ink":@0,@"VT14.Float.Scale":@1,@"VT14.Float.Opacity":@1,@"VT14.Float.Milliseconds":@NO}];
    self.tint = MAX(0,[d integerForKey:@"VT14.Float.Ink"]);
    self.faceOpacity = MAX(0.2,MIN(1,[d doubleForKey:@"VT14.Float.Opacity"]));
    self.showMilliseconds = [d boolForKey:@"VT14.Float.Milliseconds"];
    self.fontIndex = MAX(0,[d integerForKey:@"VT14.Float.Font"]);
    self.backgroundIndex = MAX(0,[d integerForKey:@"VT14.Float.BG"]);
    CGFloat savedScale = [d doubleForKey:@"VT14.Float.Scale"];
    self.transform = CGAffineTransformMakeScale(savedScale,savedScale);
    [self applyStyle];
    UILongPressGestureRecognizer *menu = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(styleMenu:)];
    [self addGestureRecognizer:menu];
    UIPanGestureRecognizer *pan =
        [[UIPanGestureRecognizer alloc] initWithTarget:self
                                                action:@selector(onDrag:)];
    [self addGestureRecognizer:pan];

    self.link =
        [CADisplayLink displayLinkWithTarget:self selector:@selector(onFrame)];
    self.link.preferredFramesPerSecond = 30;
    [self.link addToRunLoop:[NSRunLoop mainRunLoop]
                    forMode:NSRunLoopCommonModes];

    [self addGestureRecognizer:[[UIPinchGestureRecognizer alloc] initWithTarget:self action:@selector(resizeClock:)]];
    self.playBtn.accessibilityLabel = P14T(@"Iniciar ou pausar");
    self.resetBtn.accessibilityLabel = P14T(@"Reiniciar");
    self.tintBtn.accessibilityLabel = P14T(@"Cor; segure para mudar fonte");
    self.link.paused=YES;
    [self applyTint];
    [self redraw];
    return self;
}

- (UIButton *)roundButton:(NSString *)title x:(CGFloat)x action:(SEL)sel {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = CGRectMake(x, 43, 40, 36);
    b.layer.cornerRadius = 18;
    b.backgroundColor = UIColor.clearColor;
    b.layer.borderWidth = 0;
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

- (void)applyTint {
    NSArray *palette = @[@0xFFFFFF,@0xFF3B30,@0x34C759,@0x007AFF,@0xFFCC00,@0x000000,@0xFF9500,@0xAF52DE,@0x5AC8FA,@0xFF2D55];
    UIColor *ink = P14RGB([palette[self.tint%palette.count] unsignedIntValue]);
    self.digits.color = ink; self.playBtn.tintColor = ink; self.resetBtn.tintColor = ink;
}
- (void)applyStyle {
    NSArray *names = @[@"HelveticaNeue-Bold",@"Electrolize-Regular",@"Georgia-Bold",@"Menlo-Bold",@"AvenirNext-Heavy"];
    static UIFont *electrolize;
    static dispatch_once_t once;
    if (self.fontIndex==1) dispatch_once(&once,^{
        NSData *data = [[NSData alloc] initWithBase64EncodedString:P14Electrolize options:0];
        CGDataProviderRef source = data ? CGDataProviderCreateWithCFData((__bridge CFDataRef)data) : NULL;
        CGFontRef face = source ? CGFontCreateWithDataProvider(source) : NULL;
        if (face) {
            electrolize = (__bridge_transfer UIFont *)CTFontCreateWithGraphicsFont(face,44,NULL,NULL);
            CGFontRelease(face);
        }
        if (source) CGDataProviderRelease(source);
    });
    self.digits.font = [UIFont fontWithName:names[self.fontIndex%names.count] size:44] ?: [UIFont boldSystemFontOfSize:44];
    if (self.fontIndex==1 && electrolize) self.digits.font = electrolize;
    NSArray *backgrounds = @[UIColor.blackColor, UIColor.whiteColor, [UIColor colorWithWhite:0 alpha:0.45], P14RGB(0x17243B)];
    self.backgroundColor = [backgrounds[self.backgroundIndex%backgrounds.count] colorWithAlphaComponent:self.backgroundIndex==2 ? MIN(0.45,self.faceOpacity) : self.faceOpacity];
    [self applyTint];
    [self.digits setNeedsDisplay];
    [self.playBtn setImage:[UIImage systemImageNamed:self.going ? @"pause.fill" : @"play.fill"] forState:UIControlStateNormal];
}
- (void)styleMenu:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateBegan) return;
    UIViewController *host = self.window.rootViewController;
    if (!host || host.presentedViewController) return;
    UIAlertController *menu = [UIAlertController alertControllerWithTitle:@"Floating Clock" message:nil preferredStyle:UIAlertControllerStyleAlert];
    NSArray *titles = @[P14T(@"Trocar fonte"), P14T(@"Cor dos dígitos"), P14T(@"Cor do fundo"), P14T(@"Opacidade do fundo"), self.showMilliseconds ? P14T(@"Mostrar décimos") : P14T(@"Mostrar milissegundos")];
    for (NSUInteger i = 0; i < titles.count; i++) {
        [menu addAction:[UIAlertAction actionWithTitle:titles[i] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            if (i==0) self.fontIndex = (self.fontIndex+1)%5;
            if (i==1) self.tint = (self.tint+1)%10;
            if (i==2) self.backgroundIndex = (self.backgroundIndex+1)%4;
            if (i==3) self.faceOpacity=self.faceOpacity>0.8?0.65:(self.faceOpacity>0.4?0.25:1.0);
            if (i==4) self.showMilliseconds=!self.showMilliseconds;
            NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
            [d setInteger:self.fontIndex forKey:@"VT14.Float.Font"];
            [d setInteger:self.tint forKey:@"VT14.Float.Ink"];
            [d setInteger:self.backgroundIndex forKey:@"VT14.Float.BG"];
            [d setDouble:self.faceOpacity forKey:@"VT14.Float.Opacity"];
            [d setBool:self.showMilliseconds forKey:@"VT14.Float.Milliseconds"];
            [self applyStyle]; [self redraw];
        }]];
    }
    [menu addAction:[UIAlertAction actionWithTitle:P14T(@"Fechar") style:UIAlertActionStyleCancel handler:nil]];
    [host presentViewController:menu animated:YES completion:nil];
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
        [self applyStyle];
    } else {
        self.t0 = now;
        self.going = YES;
        [self applyStyle];
    }
    self.link.paused=!self.going;
    [self redraw];
}

- (void)onReset {
    self.going = NO;
    self.banked = 0;
    self.link.paused=YES;
    [self applyStyle];
    [self redraw];
}

- (void)resizeClock:(UIPinchGestureRecognizer *)g {
    CGFloat scale = MAX(0.60, MIN(1.35, self.transform.a * g.scale));
    self.transform = CGAffineTransformMakeScale(scale,scale);
    g.scale=1;
    if (g.state==UIGestureRecognizerStateEnded) [NSUserDefaults.standardUserDefaults setDouble:scale forKey:@"VT14.Float.Scale"];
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
    self.digits.text = self.showMilliseconds ? [NSString stringWithFormat:@"%02lld:%02lld:%02lld.%03lld",h,m,s,(long long)(e*1000)%1000] : [NSString stringWithFormat:@"%02lld:%02lld:%02lld.%lld",h,m,s,d];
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

__attribute__((objc_runtime_name("VT14V1_P14DSDigitalWindow")))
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

__attribute__((objc_runtime_name("VT14V1_P14DSDigitalView")))
@interface P14DSDigitalView : UIView <UIGestureRecognizerDelegate>
@property(nonatomic,strong) NSArray<UIButton *> *controls;
@property(nonatomic) CGFloat faceOpacity;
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

        NSMutableArray *buttons = [NSMutableArray array];
        NSArray *titles = @[P14T(@"INICIAR")];
        SEL actions[] = {@selector(onTap:)};
        for (int i=0;i<1;i++) {
            UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
            [button setTitle:titles[i] forState:UIControlStateNormal];
            [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
            button.backgroundColor = i==0 ? P14RGB(0x008B9E) : P14RGB(0x545454);
            button.titleLabel.font = [UIFont systemFontOfSize:9 weight:UIFontWeightBold];
            button.layer.cornerRadius = 3;
            [button addTarget:self action:actions[i] forControlEvents:UIControlEventTouchUpInside];
            [self addSubview:button]; [buttons addObject:button];
        }
        self.controls = buttons;
        [NSUserDefaults.standardUserDefaults registerDefaults:@{@"VT14.iOSTimer.Opacity":@0.88}];
        self.faceOpacity = [NSUserDefaults.standardUserDefaults floatForKey:@"VT14.iOSTimer.Opacity"];
        UILongPressGestureRecognizer *opacity = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(changeOpacity:)];
        opacity.delegate = self;
        [self addGestureRecognizer:opacity];
        UITapGestureRecognizer *tap =
            [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onTap:)];
        UITapGestureRecognizer *resetTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onResetTap:)];
        resetTap.numberOfTapsRequired = 2;
        [tap requireGestureRecognizerToFail:resetTap];
        tap.delegate = self; resetTap.delegate = self;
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

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gesture shouldReceiveTouch:(UITouch *)touch {
    for (UIView *v=touch.view; v && v!=self; v=v.superview) if ([v isKindOfClass:UIControl.class]) return NO;
    return YES;
}
- (void)changeOpacity:(UILongPressGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateBegan) return;
    self.faceOpacity = self.faceOpacity > 0.7 ? 0.45 : (self.faceOpacity > 0.3 ? 0.18 : 0.88);
    [NSUserDefaults.standardUserDefaults setFloat:self.faceOpacity forKey:@"VT14.iOSTimer.Opacity"];
    [self refreshAppearance];
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height;
    BOOL compact = self.mode == P14DSDigitalModeBar;
    self.label.frame = compact ? CGRectMake(4,0,w-31,h) : CGRectMake(6,18,w-12,h-51);
    self.modeButton.frame = CGRectMake(w-30,0,28,compact?h:24);
    for (NSUInteger i=0;i<self.controls.count;i++) {
        self.controls[i].hidden = compact;
        self.controls[i].frame = CGRectMake((w-78)/2,h-29,78,25);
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
    self.backgroundColor = [UIColor colorWithWhite:0.08 alpha:self.faceOpacity];
    self.label.textColor = UIColor.whiteColor;
    if (self.mode == P14DSDigitalModeBox) {
        self.layer.cornerRadius = 7;
        self.label.font = [self timerFontOfSize:54];
    } else {
        self.layer.cornerRadius = 6;
        self.label.font = [self timerFontOfSize:32];
    }
    [self refreshStateColors];
}

- (void)refreshStateColors {
    [self.controls.firstObject setTitle:self.state==P14DSDigitalStateRunning ? P14T(@"PAUSAR") : (self.state==P14DSDigitalStatePaused ? P14T(@"VOLTAR") : P14T(@"INICIAR")) forState:UIControlStateNormal];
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
        size = CGSizeMake(204, 89);
        tf = CGAffineTransformMakeScale(self.boxScale, self.boxScale);
    } else {
        size = CGSizeMake(MIN(156, hb.size.width-12), 35);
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


#pragma mark - Presented frames

// Track only the largest visible Metal surface in the host's game window.
// Keep UIKit discovery off render threads. Never request a drawable for measurement.
static CAMetalLayer *P14GameLayer(CALayer *root, CGFloat *largest) {
    if (root.hidden || root.opacity <= 0 || CGRectIsEmpty(root.bounds)) return nil;
    CAMetalLayer *winner = nil;
    if ([root isKindOfClass:CAMetalLayer.class]) {
        CGFloat area = CGRectGetWidth(root.bounds)*CGRectGetHeight(root.bounds);
        if (area > *largest) { winner = (CAMetalLayer *)root; *largest = area; }
    }
    for (CALayer *child in root.sublayers) {
        CAMetalLayer *candidate = P14GameLayer(child, largest);
        if (candidate) winner = candidate;
    }
    return winner;
}
static os_unfair_lock p14SampleLock = OS_UNFAIR_LOCK_INIT;
static _Atomic(bool) p14Sampling;
static __weak CAMetalLayer *p14ObservedLayer;
static NSUInteger p14SampleEpoch, p14PresentedCount;
static double p14PresentedTime;
// The simulator SDK omits MTLDrawable presentation timestamps.
#if !TARGET_OS_SIMULATOR
typedef id<CAMetalDrawable> (*P14AcquireDrawable)(CAMetalLayer *, SEL);
static P14AcquireDrawable p14Acquire;

static id<CAMetalDrawable> P14ObserveDrawable(CAMetalLayer *layer, SEL selector) {
    id<CAMetalDrawable> drawable = p14Acquire(layer, selector);
    if (!atomic_load_explicit(&p14Sampling, memory_order_relaxed) || !drawable) return drawable;
    os_unfair_lock_lock(&p14SampleLock);
    BOOL matches = layer == p14ObservedLayer;
    NSUInteger epoch = p14SampleEpoch;
    os_unfair_lock_unlock(&p14SampleLock);
    if (matches) {
        [drawable addPresentedHandler:^(id<MTLDrawable> frame) {
            double t = frame.presentedTime;
            if (!(t > 0) || !isfinite(t)) return;
            os_unfair_lock_lock(&p14SampleLock);
            if (epoch == p14SampleEpoch) {
                ++p14PresentedCount;
                p14PresentedTime = fmax(p14PresentedTime, t);
            }
            os_unfair_lock_unlock(&p14SampleLock);
        }];
    }
    return drawable;
}
#endif
static void P14SelectLayer(CAMetalLayer *layer) {
    os_unfair_lock_lock(&p14SampleLock);
    if (!layer || p14ObservedLayer != layer) {
        ++p14SampleEpoch;
        p14ObservedLayer = layer;
        p14PresentedCount = 0;
        p14PresentedTime = 0;
    }
    os_unfair_lock_unlock(&p14SampleLock);
    atomic_store_explicit(&p14Sampling, layer != nil, memory_order_relaxed);
}

__attribute__((objc_runtime_name("VT14V1_P14FPSView")))
@interface P14FPSView : UIView
@property(nonatomic,strong) UILabel *label, *detail;
@property(nonatomic,strong) CADisplayLink *link;
@property(nonatomic) NSUInteger callbacks, count, epoch;
@property(nonatomic) double baseline, lastPresentation, nextDiscovery;
@property(nonatomic) BOOL expanded, usingMetal;
@end
@implementation P14FPSView
- (instancetype)initWithOrigin:(CGPoint)origin {
    if (!(self = [super initWithFrame:CGRectMake(origin.x,origin.y,72,23)])) return nil;
    self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.76];
    self.layer.cornerRadius = 5;
    _label = P14Label(self,CGRectMake(5,0,62,23),[UIFont monospacedDigitSystemFontOfSize:11 weight:UIFontWeightSemibold],NSTextAlignmentCenter);
    _label.text = @"UI · —";
    _detail = P14Label(self,CGRectMake(6,22,194,32),[UIFont monospacedDigitSystemFontOfSize:9 weight:UIFontWeightRegular],NSTextAlignmentLeft);
    _detail.numberOfLines = 2; _detail.hidden = YES;
    self.accessibilityLabel = P14T(@"Desempenho. Toque para ver a origem e o tempo por quadro.");
    [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(toggleDetails)]];
    [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onDrag:)]];
    _link = [CADisplayLink displayLinkWithTarget:self selector:@selector(onFrame:)];
    [self setSamplingCadence:NO];
    [_link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    return self;
}
- (void)setSamplingCadence:(BOOL)metal {
    NSInteger cap = (self.window.screen ?: UIScreen.mainScreen).maximumFramesPerSecond;
    NSInteger desired = metal ? MIN(30,cap) : cap;
    if (@available(iOS 15.0,*)) self.link.preferredFrameRateRange = CAFrameRateRangeMake(MIN(15,desired),desired,desired);
    else self.link.preferredFramesPerSecond = desired;
    self.usingMetal = metal;
}
- (void)discover {
#if TARGET_OS_SIMULATOR
    return; // Expose the measured display-link cadence in simulator builds.
#else
    CGFloat area = 0;
    CAMetalLayer *candidate = nil;
    NSArray *windows = self.window.windowScene ? self.window.windowScene.windows : UIApplication.sharedApplication.windows;
    for (UIWindow *window in windows) {
        if (window.hidden || window.windowLevel != UIWindowLevelNormal || [P14EmbeddedWindows() containsObject:window]) continue;
        CAMetalLayer *layer = P14GameLayer(window.layer,&area);
        if (layer) candidate = layer;
    }
    if (candidate) {
        static dispatch_once_t once;
        dispatch_once(&once,^{
            Method m = class_getInstanceMethod(CAMetalLayer.class,@selector(nextDrawable));
            if (m) {
                p14Acquire = (P14AcquireDrawable)method_getImplementation(m);
                method_setImplementation(m,(IMP)P14ObserveDrawable);
            }
        });
    }
    P14SelectLayer(candidate);
#endif
}
- (void)clamp {
    UIView *host = self.superview;
    if (!host) return;
    CGRect b = UIEdgeInsetsInsetRect(host.bounds,host.safeAreaInsets), f = self.frame;
    f.origin.x = MAX(CGRectGetMinX(b),MIN(f.origin.x,CGRectGetMaxX(b)-f.size.width));
    f.origin.y = MAX(CGRectGetMinY(b),MIN(f.origin.y,CGRectGetMaxY(b)-f.size.height));
    self.frame = f;
}
- (void)toggleDetails {
    self.expanded = !self.expanded;
    self.bounds = CGRectMake(0,0,self.expanded ? 206 : 72,self.expanded ? 55 : 23);
    self.detail.hidden = !self.expanded;
    [self clamp];
}
- (void)onDrag:(UIPanGestureRecognizer *)g {
    CGPoint d = [g translationInView:self.superview];
    self.center = CGPointMake(self.center.x+d.x,self.center.y+d.y);
    [g setTranslation:CGPointZero inView:self.superview];
    [self clamp];
}
- (void)onFrame:(CADisplayLink *)link {
    double t = link.timestamp;
    if (t >= self.nextDiscovery) {
        [self discover]; self.nextDiscovery = t+2;
    }
    if (!self.baseline || t <= self.baseline || t-self.baseline > 2) {
        self.baseline = t; self.callbacks = 0; self.lastPresentation = 0;
        return;
    }
    ++self.callbacks;
    double interval = t-self.baseline;
    if (interval < 0.5) return;
    os_unfair_lock_lock(&p14SampleLock);
    NSUInteger count = p14PresentedCount, epoch = p14SampleEpoch;
    double last = p14PresentedTime;
    os_unfair_lock_unlock(&p14SampleLock);
    BOOL metal = last > 0 && CACurrentMediaTime()-last < 1.1;
    double rate = self.callbacks/interval;
    if (metal) {
        rate = self.epoch == epoch && self.lastPresentation > 0 && last > self.lastPresentation && count > self.count ?
            (count-self.count)/(last-self.lastPresentation) : 0;
    } else if (self.usingMetal) {
        rate = 0; // Discard UI intervals collected at the low-overhead observer cadence.
    }
    if (metal != self.usingMetal) [self setSamplingCadence:metal];
    self.count = count; self.epoch = epoch; self.lastPresentation = last;
    self.callbacks = 0; self.baseline = t;
    NSString *unit = metal ? @"FPS" : @"UI Hz";
    self.label.text = rate>0 ? [NSString stringWithFormat:@"%.0f %@",rate,unit] : [@"— " stringByAppendingString:unit];
    NSString *source = metal ? P14T(@"Metal · apresentados") : P14T(@"DisplayLink · estimativa UI");
    NSString *ms = rate>0 ? [NSString stringWithFormat:@"%.2f ms",1000/rate] : @"Amostrando";
    BOOL high = [[NSBundle.mainBundle objectForInfoDictionaryKey:@"CADisableMinimumFrameDurationOnPhone"] boolValue];
    self.detail.text = [NSString stringWithFormat:@"%@ · %@\n%@",source,ms,[NSString stringWithFormat:P14T(@"Tela até %ld Hz · plist ProMotion %@"),(long)self.window.screen.maximumFramesPerSecond,P14T(high?@"sim":@"não")]];
}
- (void)invalidate {
    [self.link invalidate]; self.link = nil;
    P14SelectLayer(nil);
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

__attribute__((objc_runtime_name("VT14V1_P14PipWindow")))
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

__attribute__((objc_runtime_name("VT14V1_P14PipFloat")))
@interface P14PipFloat : NSObject
@property (nonatomic, strong) P14PipWindow *window;
@property (nonatomic, strong) UIView *holder;
@property (nonatomic, strong) UIView *card;
@property (nonatomic, strong) UILabel *label;
@property (nonatomic, strong) UIButton *modeButton;
@property (nonatomic, strong) CADisplayLink *link;
@property (nonatomic, assign) P14PipMode mode;
@property (nonatomic, assign) BOOL running;
@property (nonatomic) CFTimeInterval lastTap;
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
        case P14PipModeSquare: return CGSizeMake(118, 100);
        case P14PipModeWide:   return CGSizeMake(206, 49);
        default:           return CGSizeMake(140, 33);
    }
}

- (CGFloat)radiusForMode:(P14PipMode)m {
    switch (m) {
        case P14PipModeSquare: return 15;
        case P14PipModeWide:   return 12;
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
    self.lastTap=0;
    self.mode = [NSUserDefaults.standardUserDefaults objectForKey:@"VT14.PiP.Mode"] ? [NSUserDefaults.standardUserDefaults integerForKey:@"VT14.PiP.Mode"]%P14PipModeCount : P14PipModeWide;

    UIWindowScene *scene = [self activeScene];
    if (!scene && !UIApplication.sharedApplication.keyWindow) return;

    self.window = scene ? [[P14PipWindow alloc] initWithWindowScene:scene] : [[P14PipWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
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
    self.card.backgroundColor = UIColor.whiteColor;
    self.card.layer.borderWidth = 0.75;
    self.card.layer.borderColor = [UIColor colorWithWhite:0 alpha:0.12].CGColor;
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
    self.label.textColor = UIColor.blackColor;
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
    self.modeButton.backgroundColor = P14RGB(0xF04FAD);
    self.modeButton.accessibilityLabel = P14T(@"Trocar formato do cronômetro");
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


    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onSingleTap)];
    singleTap.numberOfTapsRequired = 1;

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
    long long cs = (long long)(self.elapsed*100);
    BOOL square = self.mode == P14PipModeSquare, pill = self.mode == P14PipModePill;
    NSString *major = pill ? [NSString stringWithFormat:@"%02lld:%02lld",cs/6000,cs/100%60] :
        [NSString stringWithFormat:@"%02lld:%02lld:%02lld",cs/360000,cs/6000%60,cs/100%60];
    NSString *minor = [NSString stringWithFormat:square ? @"\n%02lld" : (pill ? @".%02lld" : @":%02lld"),cs%100];
    UIColor *ink = UIColor.blackColor;
    UIFont *base = [UIFont monospacedDigitSystemFontOfSize:square ? 23 : (pill ? 19 : 26) weight:UIFontWeightBold];
    NSMutableAttributedString *digits = [[NSMutableAttributedString alloc] initWithString:major attributes:@{NSFontAttributeName:base,NSForegroundColorAttributeName:ink}];
    [digits appendAttributedString:[[NSAttributedString alloc] initWithString:minor attributes:@{
        NSFontAttributeName:square ? [base fontWithSize:32] : base,NSForegroundColorAttributeName:UIColor.blackColor}]];
    self.label.attributedText = digits;
}

#pragma mark - Modos

- (void)changeMode {
    self.mode = (self.mode + 1) % P14PipModeCount;
    [NSUserDefaults.standardUserDefaults setInteger:self.mode forKey:@"VT14.PiP.Mode"];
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


- (void)onSingleTap {
    CFTimeInterval now=CACurrentMediaTime();
    BOOL reset=self.lastTap>0 && now-self.lastTap<=0.28;
    self.lastTap=reset?0:now;
    if (reset) [self reset]; else if (self.running) [self pause]; else [self start];
    [self refresh];
}

- (void)onDoubleTap {
    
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

__attribute__((objc_runtime_name("VT14V1_P14VTimerPill")))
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

__attribute__((objc_runtime_name("VT14V1_P14VTimerSwatch")))
@interface P14VTimerSwatch : UIButton
@property (nonatomic, assign) NSInteger optionIndex;
@end
@implementation P14VTimerSwatch
@end

__attribute__((objc_runtime_name("VT14V1_P14VTimerCard")))
@interface P14VTimerCard : UIView <PHPickerViewControllerDelegate,
                                    UIImagePickerControllerDelegate,
                                    UINavigationControllerDelegate,
                                    UIGestureRecognizerDelegate>

@property (nonatomic, strong) UIView *container;
@property (nonatomic, strong) UIImageView *photoView;
@property (nonatomic, strong) P14VTimerPill *hourPill;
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
    self.container.layer.cornerRadius = 14;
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

    self.hourPill = [[P14VTimerPill alloc] initWithCaption:P14T(@"h")];
    self.hourPill.layer.cornerRadius=7;
    [self.container addSubview:self.hourPill];
    self.minutePill = [[P14VTimerPill alloc] initWithCaption:P14T(@"min")];
    self.secondPill = [[P14VTimerPill alloc] initWithCaption:P14T(@"seg")];
    [self.container addSubview:self.minutePill];
    [self.container addSubview:self.secondPill];

    self.msLabel = [UILabel new];
    self.msLabel.textAlignment = NSTextAlignmentCenter;
    self.msLabel.text = @".000";
    self.msLabel.font = [UIFont monospacedDigitSystemFontOfSize:14 weight:UIFontWeightSemibold];
    [self.container addSubview:self.msLabel];

    self.startPauseButton = [self makePillButtonWithTitle:P14T(@"Iniciar")];
    [self.startPauseButton addTarget:self action:@selector(tapStartPause) forControlEvents:UIControlEventTouchUpInside];
    [self.container addSubview:self.startPauseButton];

    self.resetButton = [self makePillButtonWithTitle:P14T(@"Reiniciar")];
    [self.resetButton addTarget:self action:@selector(tapReset) forControlEvents:UIControlEventTouchUpInside];
    [self.container addSubview:self.resetButton];

    UILabel *header = [[UILabel alloc] initWithFrame:CGRectMake(10,4,100,19)];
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
    CGFloat hourW=26, gap=5, pillW=(w-16-hourW-2*gap)/2;
    self.hourPill.frame=CGRectMake(8,34,hourW,32);
    self.minutePill.frame=CGRectMake(8+hourW+gap,25,pillW,42);
    self.secondPill.frame=CGRectMake(8+hourW+2*gap+pillW,25,pillW,42);
    self.msLabel.frame=CGRectMake(8,69,w-16,14);

    CGFloat buttonsY = 86;
    CGFloat buttonW = (w - 8 * 3) / 2.0;
    self.startPauseButton.frame = CGRectMake(8, buttonsY, buttonW, 28);
    self.resetButton.frame = CGRectMake(16 + buttonW, buttonsY, buttonW, 28);

    self.settingsButton.frame = CGRectMake(w - 26, 3, 22, 22);
}

#pragma mark Cronômetro

- (CFTimeInterval)elapsed {
    return self.running ? self.accumulated + (CACurrentMediaTime() - self.startTime) : self.accumulated;
}

- (void)tapStartPause {
    if (self.running) {
        self.accumulated += CACurrentMediaTime() - self.startTime;
        self.running = NO;
        [self.link invalidate];
        self.link = nil;
    } else {
        self.startTime = CACurrentMediaTime();
        self.running = YES;
        self.link = [CADisplayLink displayLinkWithTarget:self selector:@selector(timerFrame:)];
        self.link.preferredFramesPerSecond = 30;
        [self.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    }
    [self refreshButtons];
    [self refreshClock];
}

- (void)tapReset {
    self.running = NO;
    self.accumulated = 0;
    [self.link invalidate];
    self.link = nil;
    [self refreshButtons];
    [self refreshClock];
}

- (void)timerFrame:(CADisplayLink *)sender { [self refreshClock]; }

- (void)refreshClock {
    // MSM: minutos, segundos e milissegundos — sem campo de horas.
    NSInteger totalMs = (NSInteger)([self elapsed] * 1000.0);
    NSInteger ms = totalMs % 1000;
    NSInteger s  = (totalMs / 1000) % 60;
    NSInteger m  = (totalMs / 60000) % 60;
    NSInteger h = totalMs / 3600000;
    self.hourPill.numberLabel.text=[NSString stringWithFormat:@"%02ld",(long)h];
    self.minutePill.numberLabel.text = [NSString stringWithFormat:@"%02ld", (long)m];
    self.secondPill.numberLabel.text = [NSString stringWithFormat:@"%02ld", (long)s];
    self.msLabel.text = [NSString stringWithFormat:@".%03ld", (long)ms];
}

- (void)refreshButtons {
    [self.startPauseButton setTitle:(self.running ? P14T(@"Pausar") : P14T(@"Iniciar")) forState:UIControlStateNormal];
}

#pragma mark Aparência (cores, fonte e foto)

- (void)applyAppearance {
    if (!self.container || !self.hourPill || !self.minutePill || !self.secondPill || !self.msLabel || !self.startPauseButton || !self.resetButton) return;
    BOOL hasPhoto = (self.photoView.image != nil);
    self.container.backgroundColor = hasPhoto ? UIColor.clearColor : P14VTimerBackgroundColor(self.backgroundIndex);

    UIColor *fontColor = P14VTimerFontColor(self.fontColorIndex);
    UIFont *font = P14VTimerFontAtIndex(self.fontIndex, 22);

    // Com foto de fundo, as pílulas ganham um fundo escuro semitransparente
    // para os números continuarem legíveis por cima da imagem.
    UIColor *pillBg = hasPhoto ? [UIColor colorWithWhite:0.0 alpha:0.42] : (self.fontColorIndex==1 ? UIColor.whiteColor : [UIColor colorWithWhite:0.12 alpha:1]);

    for (P14VTimerPill *pill in @[self.hourPill, self.minutePill, self.secondPill]) {
        pill.backgroundColor = pillBg;
        pill.numberLabel.textColor = fontColor;
        pill.numberLabel.font = pill==self.hourPill ? P14VTimerFontAtIndex(self.fontIndex,12) : font;
        pill.captionLabel.textColor=[fontColor colorWithAlphaComponent:0.68];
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
    UIScrollView *panel = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, width, 10)];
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

    y = [self addSectionTitle:P14T(@"Fundo") toPanel:panel atY:y];
    y = [self addSwatchRowToPanel:panel atY:y isBackground:YES];

    y += 8;
    y = [self addSectionTitle:P14T(@"Cor da fonte") toPanel:panel atY:y];
    y = [self addSwatchRowToPanel:panel atY:y isBackground:NO];

    y += 8;
    y = [self addSectionTitle:P14T(@"Fonte") toPanel:panel atY:y];
    y = [self addFontGridToPanel:panel atY:y];

    y += 8;
    UIButton *photoBtn = [self makePillButtonWithTitle:P14T(@"Escolher foto de fundo")];
    photoBtn.backgroundColor = [UIColor colorWithRed:0.20 green:0.50 blue:0.95 alpha:1.0];
    photoBtn.frame = CGRectMake(14, y, width - 28, 34);
    [photoBtn addTarget:self action:@selector(pickPhoto) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:photoBtn];
    y += 42;

    UIButton *clearBtn = [self makePillButtonWithTitle:P14T(@"Remover foto")];
    clearBtn.frame = CGRectMake(14, y, width - 28, 30);
    [clearBtn addTarget:self action:@selector(clearPhoto) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:clearBtn];
    y += 44;

    CGRect safe = CGRectInset(UIEdgeInsetsInsetRect(host.bounds, host.safeAreaInsets), 6, 6);
    CGFloat height = MIN(y, CGRectGetHeight(safe));
    panel.contentSize = CGSizeMake(width, y);
    panel.bounds = CGRectMake(0,0,width,height);
    panel.center = CGPointMake(CGRectGetMidX(safe),CGRectGetMidY(safe));
    panel.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin |
                             UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleBottomMargin;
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
    if (sender.tag == 0) P14VTimerLoadTitanOneFont();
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
    if (!host.view.window || host.presentedViewController) return;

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

static __weak UIView *p14TimerHost;
static P14VTimerCard *gVTimerCard;

static void P14VTimerStart(void) {
    UIView *host = p14TimerHost;
    if (!host.window || gVTimerCard || !NSThread.isMainThread) return;
    CGRect safe = UIEdgeInsetsInsetRect(host.bounds, host.safeAreaInsets);
    CGFloat width = MIN(178, CGRectGetWidth(safe));
    P14VTimerCard *card = [[P14VTimerCard alloc] initWithFrame:
        CGRectMake(CGRectGetMidX(safe)-width/2, CGRectGetMinY(safe)+18, width, 122)];
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:card action:@selector(onPan:)];
    pan.delegate = card;
    [card addGestureRecognizer:pan];
    [host insertSubview:card atIndex:0];
    gVTimerCard = card;
}
static void P14VTimerStop(void) {
    [gVTimerCard invalidate];
    [gVTimerCard removeFromSuperview];
    gVTimerCard = nil;
}


#pragma mark - Floating Stopwatch

__attribute__((objc_runtime_name("VT14V1_P14FloatingStopwatch")))
@interface P14FloatingStopwatch : UIView
@property(nonatomic,strong) UILabel *digits;
@property(nonatomic,strong) CADisplayLink *link;
@property(nonatomic) BOOL running, digital;
@property(nonatomic) CFTimeInterval startTime, accumulated, lastTap;
@end
@implementation P14FloatingStopwatch
- (instancetype)initWithFrame:(CGRect)frame {
    if (!(self=[super initWithFrame:frame])) return nil;
    self.backgroundColor=[UIColor colorWithRed:0.26 green:0.66 blue:0.59 alpha:0.79];
    self.layer.cornerRadius=3;
    self.layer.masksToBounds=YES;
    self.digits=P14Label(self,CGRectInset(self.bounds,5,0),[UIFont monospacedDigitSystemFontOfSize:22 weight:UIFontWeightLight],NSTextAlignmentCenter);
    self.digits.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
    self.digits.minimumScaleFactor=0.50;
    self.digital=[NSUserDefaults.standardUserDefaults boolForKey:@"VT14.Stopwatch.Digital"];
    [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap)]];
    [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
    UILongPressGestureRecognizer *style=[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(style:)];
    style.minimumPressDuration=0.45; [self addGestureRecognizer:style];
    self.accessibilityLabel=P14T(@"Floating Stopwatch. Um toque inicia ou pausa, dois zeram, segure para trocar a fonte.");
    [self applyFont]; [self render:nil]; return self;
}
- (CFTimeInterval)elapsed { return self.accumulated+(self.running?CACurrentMediaTime()-self.startTime:0); }
- (void)applyFont {
    UIFont *font=nil;
    if(self.digital) {
        P14DSDigitalLoadFont();
        if(gP14DSDigitalFontName) font=[UIFont fontWithName:gP14DSDigitalFontName size:26];
    }
    self.digits.font=font?:[UIFont monospacedDigitSystemFontOfSize:22 weight:UIFontWeightLight];
}
- (void)style:(UILongPressGestureRecognizer *)g {
    if(g.state!=UIGestureRecognizerStateBegan) return;
    self.digital=!self.digital;
    [NSUserDefaults.standardUserDefaults setBool:self.digital forKey:@"VT14.Stopwatch.Digital"];
    [self applyFont]; [self render:nil];
}
- (void)tap {
    CFTimeInterval now=CACurrentMediaTime();
    if(self.lastTap>0 && now-self.lastTap<=0.28) {
        self.lastTap=0; self.running=NO; self.accumulated=0; [self invalidate]; [self render:nil]; return;
    }
    self.lastTap=now;
    if(self.running) {
        self.accumulated=self.elapsed; self.running=NO; [self invalidate];
    } else {
        self.startTime=now; self.running=YES;
        self.link=[CADisplayLink displayLinkWithTarget:self selector:@selector(render:)];
        self.link.preferredFramesPerSecond=60;
        [self.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    }
    [self render:nil];
}
- (void)render:(CADisplayLink *)sender {
    long long cs=(long long)(MAX(0,self.elapsed)*100);
    long long h=cs/360000,m=cs/6000%60,sec=cs/100%60;
    self.digits.text=h ? [NSString stringWithFormat:@"%lld:%02lld:%02lld:%02lld",h,m,sec,cs%100] : [NSString stringWithFormat:@"%02lld:%02lld:%02lld",m,sec,cs%100];
    CGFloat w=h?150:112;
    if(fabs(self.bounds.size.width-w)>0.5) { self.bounds=CGRectMake(0,0,w,32); [self clamp]; }
}
- (void)clamp {
    if(!self.superview) return;
    CGRect b=UIEdgeInsetsInsetRect(self.superview.bounds,self.superview.safeAreaInsets);
    CGRect f=self.frame;
    f.origin.x=MAX(CGRectGetMinX(b),MIN(f.origin.x,CGRectGetMaxX(b)-f.size.width));
    f.origin.y=MAX(CGRectGetMinY(b),MIN(f.origin.y,CGRectGetMaxY(b)-f.size.height)); self.frame=f;
}
- (void)drag:(UIPanGestureRecognizer *)g {
    if(!self.superview) return;
    CGPoint d=[g translationInView:self.superview];
    self.center=CGPointMake(self.center.x+d.x,self.center.y+d.y);
    [g setTranslation:CGPointZero inView:self.superview]; [self clamp];
}
- (void)invalidate { [self.link invalidate]; self.link=nil; }
@end
static P14FloatingStopwatch *gFloatingStopwatch;
static void P14StopwatchStart(void) {
    UIView *host=p14TimerHost;
    if(!host.window || gFloatingStopwatch) return;
    CGRect b=UIEdgeInsetsInsetRect(host.bounds,host.safeAreaInsets);
    gFloatingStopwatch=[[P14FloatingStopwatch alloc] initWithFrame:CGRectMake(CGRectGetMidX(b)-56,CGRectGetMinY(b)+24,112,32)];
    [host insertSubview:gFloatingStopwatch atIndex:0];
}
static void P14StopwatchStop(void) {
    [gFloatingStopwatch invalidate]; [gFloatingStopwatch removeFromSuperview]; gFloatingStopwatch=nil;
}

#pragma mark - AutoBoost (toques automáticos na área do boost)

static P14Window *gAutoBoostWindow;
static UIButton *gAutoBoostButton;
static BOOL gAutoBoostBusy = NO;
static NSUInteger gDPadTouchCount = 0;
static NSUInteger gAutoBoostSequence = 0;

// In-process UIKit events only. Optional IOKit digitizer metadata; never dispatch
// system-wide HID events. The API is private and may be unavailable on newer iOS.
typedef CFTypeRef (*P14FingerEventFn)(CFAllocatorRef,uint64_t,uint32_t,uint32_t,uint32_t,double,double,double,double,double,Boolean,Boolean,uint32_t);
static P14FingerEventFn P14FingerEvent(void) {
    static P14FingerEventFn fn; static dispatch_once_t once;
    dispatch_once(&once,^{
#if !TARGET_OS_SIMULATOR
        void *handle=dlopen("/System/Library/Frameworks/IOKit.framework/IOKit",RTLD_LAZY|RTLD_LOCAL);
        if(handle) fn=(P14FingerEventFn)dlsym(handle,"IOHIDEventCreateDigitizerFingerEvent");
#endif
    });
    return fn;
}
static SEL P14BoostSetter(id object,NSString *a,NSString *b) {
    SEL sel=NSSelectorFromString(a);
    if([object respondsToSelector:sel]) return sel;
    sel=NSSelectorFromString(b);
    return [object respondsToSelector:sel]?sel:NULL;
}
// Keep all active synthetic contacts in the same event, with unchanged fingers stationary.
// Registry is main-thread confined. Real touch transport remains private/OS-dependent.
static NSMutableDictionary<NSNumber *, UITouch *> *P14InputContacts(void) {
    static NSMutableDictionary *contacts; static dispatch_once_t once;
    dispatch_once(&once, ^{ contacts=[NSMutableDictionary dictionary]; });
    return contacts;
}
static BOOL P14BoostDeliver(UITouch *touch,UITouchPhase phase,CGPoint local,uint32_t identity) {
    UIApplication *app=UIApplication.sharedApplication;
    if (!NSThread.isMainThread || !touch) return NO;
    SEL eventSel=NSSelectorFromString(@"_touchesEvent");
    SEL clearSel=NSSelectorFromString(@"_clearTouches");
    SEL addSel=NSSelectorFromString(@"_addTouch:forDelayedDelivery:");
    SEL phaseSel=P14BoostSetter(touch,@"_setPhase:",@"setPhase:");
    SEL timeSel=P14BoostSetter(touch,@"_setTimestamp:",@"setTimestamp:");
    NSMutableDictionary *contacts=P14InputContacts();
    NSNumber *key=@(identity);
    BOOL terminal=phase==UITouchPhaseEnded || phase==UITouchPhaseCancelled;
    if (!phaseSel || ![app respondsToSelector:eventSel]) {
        if (terminal) [contacts removeObjectForKey:key];
        return NO;
    }
    if (phase!=UITouchPhaseBegan && contacts[key]!=touch) return NO;
    CFTypeRef hid=NULL; id event=nil; BOOL delivered=NO;
    @try {
        event=((id(*)(id,SEL))objc_msgSend)(app,eventSel);
        if(!event || ![event respondsToSelector:clearSel] || ![event respondsToSelector:addSel]) return NO;
        if (phase==UITouchPhaseBegan) contacts[key]=touch;
        NSTimeInterval stamp=NSProcessInfo.processInfo.systemUptime;
        for (NSNumber *otherKey in contacts.allKeys) {
            UITouch *other=contacts[otherKey];
            if (other==touch || other.window!=touch.window) continue;
            SEL otherPhase=P14BoostSetter(other,@"_setPhase:",@"setPhase:");
            SEL otherTime=P14BoostSetter(other,@"_setTimestamp:",@"setTimestamp:");
            if (otherPhase) ((void(*)(id,SEL,NSInteger))objc_msgSend)(other,otherPhase,UITouchPhaseStationary);
            if (otherTime) ((void(*)(id,SEL,double))objc_msgSend)(other,otherTime,stamp);
        }
        ((void(*)(id,SEL,NSInteger))objc_msgSend)(touch,phaseSel,phase);
        if(timeSel) ((void(*)(id,SEL,double))objc_msgSend)(touch,timeSel,stamp);
        P14FingerEventFn create=P14FingerEvent();
        BOOL down=!terminal;
        uint32_t mask=phase==UITouchPhaseMoved ? 7 : 3;
        if(create) hid=create(kCFAllocatorDefault,mach_absolute_time(),identity,identity,mask,local.x,local.y,0,0,0,down,down,0);
        if(hid) {
            SEL setTouchHID=P14BoostSetter(touch,@"_setHidEvent:",@"_setHIDEvent:");
            if(setTouchHID) ((void(*)(id,SEL,CFTypeRef))objc_msgSend)(touch,setTouchHID,hid);
            // A single-finger HID envelope must not replace a multi-contact UIKit event.
            SEL setEventHID=P14BoostSetter(event,@"_setHIDEvent:",@"_setHidEvent:");
            if(setEventHID && contacts.count==1) ((void(*)(id,SEL,CFTypeRef))objc_msgSend)(event,setEventHID,hid);
        }
        ((void(*)(id,SEL))objc_msgSend)(event,clearSel);
        for (NSNumber *otherKey in contacts.allKeys) {
            UITouch *other=contacts[otherKey];
            if (other.window==touch.window) ((void(*)(id,SEL,id,BOOL))objc_msgSend)(event,addSel,other,NO);
        }
        [app sendEvent:event]; delivered=YES;
        return YES;
    } @catch(NSException *e) {
        NSLog(@"[P14Menu Input] UIKit rejected touch: %@",e.reason);
        return NO;
    } @finally {
        if (terminal || (phase==UITouchPhaseBegan && !delivered)) [contacts removeObjectForKey:key];
        if(event && [event respondsToSelector:clearSel]) ((void(*)(id,SEL))objc_msgSend)(event,clearSel);
        if(hid) CFRelease(hid);
    }
}
static void P14AutoBoostSendTap(CGPoint pointInScreen, NSUInteger sequence, uint32_t identity, void (^completion)(BOOL)) {
    UIWindowScene *scene=gAutoBoostWindow.windowScene;
    UIWindow *target=nil;
    for(UIWindow *candidate in scene.windows) {
        if(candidate.hidden || candidate.alpha<=0.01 || candidate==gAutoBoostWindow || [P14EmbeddedWindows() containsObject:candidate] || candidate.windowLevel>=UIWindowLevelAlert) continue;
        if(!target || candidate.isKeyWindow) target=candidate;
        if(candidate.isKeyWindow) break;
    }
    if(!target) { completion(NO); return; }
    CGPoint local=[target convertPoint:pointInScreen fromWindow:gAutoBoostWindow];
    CGRect safe=UIEdgeInsetsInsetRect(target.bounds,target.safeAreaInsets);
    if(safe.size.width>16 && safe.size.height>16) {
        local.x=MAX(CGRectGetMinX(safe)+8,MIN(local.x,CGRectGetMaxX(safe)-8));
        local.y=MAX(CGRectGetMinY(safe)+8,MIN(local.y,CGRectGetMaxY(safe)-8));
    }
    UIView *hit=[target hitTest:local withEvent:nil];
    if(!hit) { completion(NO); return; }
    // Public target/action path for actual UIKit controls.
    for(UIView *v=hit;v && v!=target;v=v.superview) {
        if([v isKindOfClass:UIControl.class]) {
            UIControl *control=(UIControl *)v;
            if(!control.enabled) { completion(NO); return; }
            [control sendActionsForControlEvents:UIControlEventTouchUpInside];
            completion(YES); return;
        }
    }
    @try {
        UITouch *touch=[[UITouch alloc] init];
        SEL win=P14BoostSetter(touch,@"_setWindow:",@"setWindow:");
        SEL view=P14BoostSetter(touch,@"_setView:",@"setView:");
        SEL location=NSSelectorFromString(@"_setLocationInWindow:resetPrevious:");
        if(!win || !view || ![touch respondsToSelector:location]) { completion(NO); return; }
        ((void(*)(id,SEL,id))objc_msgSend)(touch,win,target);
        ((void(*)(id,SEL,id))objc_msgSend)(touch,view,hit);
        ((void(*)(id,SEL,CGPoint,BOOL))objc_msgSend)(touch,location,local,YES);
        SEL count=P14BoostSetter(touch,@"_setTapCount:",@"setTapCount:");
        if(count) ((void(*)(id,SEL,NSUInteger))objc_msgSend)(touch,count,1);
        if(!P14BoostDeliver(touch,UITouchPhaseBegan,local,identity)) { completion(NO); return; }
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,24*NSEC_PER_MSEC),dispatch_get_main_queue(),^{
            BOOL current=sequence==gAutoBoostSequence;
            BOOL delivered=P14BoostDeliver(touch,current?UITouchPhaseEnded:UITouchPhaseCancelled,local,identity);
            completion(current && delivered);
        });
        return;
    } @catch(NSException *e) {
        NSLog(@"[P14Menu AutoBoost] %@",e.reason); completion(NO);
    }
}

static void P14AutoBoostTapButton(void);

__attribute__((objc_runtime_name("VT14V1_P14AutoBoostAction")))
@interface P14AutoBoostAction : NSObject
- (void)run;
@end

@implementation P14AutoBoostAction
- (void)run { P14AutoBoostTapButton(); }
@end

static void P14AutoBoostStep(NSUInteger sequence,NSUInteger index,NSUInteger completed) {
    if(sequence!=gAutoBoostSequence || !gAutoBoostWindow) return;
    if(index>=3) {
        gAutoBoostWindow.userInteractionEnabled=YES;
        [gAutoBoostButton setTitle:completed==3?@"3/3": [NSString stringWithFormat:@"%lu/3",(unsigned long)completed] forState:UIControlStateNormal];
        NSLog(@"[P14Menu AutoBoost] completed %lu/3 touch pairs (not game acknowledgement)",(unsigned long)completed);
        gAutoBoostBusy=NO;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,600*NSEC_PER_MSEC),dispatch_get_main_queue(),^{
            if(sequence==gAutoBoostSequence && !gAutoBoostBusy) [gAutoBoostButton setTitle:@"BOOST" forState:UIControlStateNormal];
        });
        return;
    }
    CGRect bounds=gAutoBoostWindow.bounds;
    CGFloat xs[]={0.08,0.245,0.45};
    CGFloat ys[]={0.90,0.905,0.90};
    CGPoint point=CGPointMake(CGRectGetMinX(bounds)+CGRectGetWidth(bounds)*xs[index],CGRectGetMinY(bounds)+CGRectGetHeight(bounds)*ys[index]);
    CFTimeInterval started=CACurrentMediaTime();
    // Each begin/end pair finishes before the next begins. Normal start spacing is 40 ms.
    P14AutoBoostSendTap(point,sequence,(uint32_t)(index+1),^(BOOL ok){
        if(sequence!=gAutoBoostSequence || !gAutoBoostWindow) return;
        NSUInteger total=completed+(ok?1:0);
        NSLog(@"[P14Menu AutoBoost] tap %lu/3 complete=%d",(unsigned long)index+1,ok);
        if(index==2) { P14AutoBoostStep(sequence,3,total); return; }
        CFTimeInterval remaining=MAX(0,0.040-(CACurrentMediaTime()-started));
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,(int64_t)(remaining*NSEC_PER_SEC)),dispatch_get_main_queue(),^{
            P14AutoBoostStep(sequence,index+1,total);
        });
    });
}
static void P14AutoBoostTapButton(void) {
    if (gAutoBoostBusy || !gAutoBoostWindow) return;
    gAutoBoostBusy=YES;
    NSUInteger sequence=++gAutoBoostSequence;
    gAutoBoostWindow.userInteractionEnabled=NO;
    [gAutoBoostButton setTitle:@"•••" forState:UIControlStateNormal];
    // Do not mutate UIApplication's event during the physical button event.
    dispatch_async(dispatch_get_main_queue(),^{ P14AutoBoostStep(sequence,0,0); });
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

    CGFloat w = MIN(98.0, screen.size.width * 0.30);
    CGFloat h = 34.0;
    CGFloat x = screen.size.width * 0.04;
    CGFloat y = screen.size.height * 0.84;
    x = MIN(MAX(0, x), screen.size.width - w);
    y = MIN(MAX(0, y), screen.size.height - h);

    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.frame = CGRectMake(x, y, w, h);
    button.backgroundColor=[UIColor colorWithWhite:0.07 alpha:0.92];
    button.layer.cornerRadius=10;
    button.layer.borderWidth=0.5;
    button.layer.borderColor=P14RGB(0xA855F7).CGColor;
    button.titleLabel.font=[UIFont systemFontOfSize:10 weight:UIFontWeightBold];
    [button setImage:[UIImage systemImageNamed:@"bolt.fill"] forState:UIControlStateNormal];
    button.tintColor=P14RGB(0xC399FF);
    [button setTitle:@"BOOST" forState:UIControlStateNormal];
    button.accessibilityLabel=P14T(@"AutoBoost, três toques");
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
    ++gAutoBoostSequence;
    gAutoBoostBusy = NO;
    gAutoBoostButton = nil;
    gAutoBoostWindow.hidden = YES;
    gAutoBoostWindow.rootViewController = nil;
    gAutoBoostWindow = nil;
}



#pragma mark - DPad: directional drag overlay

typedef NS_ENUM(NSInteger,P14DPadDirection) {
    P14DPadUp=0, P14DPadDown, P14DPadLeft, P14DPadRight
};

static UIWindow *P14DPadTargetWindow(UIWindow *overlay) {
    if (!overlay || UIApplication.sharedApplication.applicationState!=UIApplicationStateActive) return nil;
    NSArray<UIWindow *> *windows=overlay.windowScene ? overlay.windowScene.windows : UIApplication.sharedApplication.windows;
    UIWindow *best=nil;
    for (UIWindow *w in windows) {
        if (w==overlay || w.hidden || w.alpha<0.01 || !w.rootViewController ||
            [P14EmbeddedWindows() containsObject:w] || w.windowLevel>=UIWindowLevelAlert) continue;
        if (w.isKeyWindow) return w;
        if (!best || w.windowLevel>=best.windowLevel) best=w;
    }
    return best;
}

// One retained UITouch, one view, one identity: began -> moved -> ended/cancelled.
// No click/target-action fallback. The game must actually accept the drag.
__attribute__((objc_runtime_name("VT14V1_P14DPadDrag")))
@interface P14DPadDrag : NSObject
@property(nonatomic,strong) UITouch *touch;
@property(nonatomic,weak) UIWindow *target;
@property(nonatomic,strong) CADisplayLink *link;
@property(nonatomic) CGPoint origin, point;
@property(nonatomic) CGVector direction;
@property(nonatomic) CGFloat distance, minDistance, maxDistance;
@property(nonatomic) CFTimeInterval lastFrame;
@property(nonatomic) BOOL released;
@property(nonatomic) uint32_t identity;
- (BOOL)begin:(P14DPadDirection)direction overlay:(UIWindow *)overlay;
- (void)releaseFinger;
- (void)cancel;
@end

@implementation P14DPadDrag
- (BOOL)begin:(P14DPadDirection)direction overlay:(UIWindow *)overlay {
    [self cancel];

    UIWindow *target=P14DPadTargetWindow(overlay);
    if (!target) return NO;
    CGRect safe=UIEdgeInsetsInsetRect(target.bounds,target.safeAreaInsets);
    if (safe.size.width<100 || safe.size.height<100) return NO;
    // Separate contact origins prevent overlapping fingers at the same coordinates.
    CGFloat offset=MIN(24,MIN(safe.size.width,safe.size.height)*0.08);
    CGFloat ox=direction==P14DPadUp?-offset:(direction==P14DPadDown?offset:0);
    CGFloat oy=direction==P14DPadLeft?-offset:(direction==P14DPadRight?offset:0);
    self.origin=CGPointMake(CGRectGetMidX(safe)+ox,CGRectGetMidY(safe)+oy);
    self.point=self.origin;
    switch(direction) {
        case P14DPadUp: self.direction=CGVectorMake(0,-1); break;
        case P14DPadDown: self.direction=CGVectorMake(0,1); break;
        case P14DPadLeft: self.direction=CGVectorMake(-1,0); break;
        case P14DPadRight: self.direction=CGVectorMake(1,0); break;
    }
    CGFloat span=self.direction.dx!=0?safe.size.width:safe.size.height;
    self.maxDistance=MAX(24,span*0.5-12);
    self.minDistance=MIN(84,self.maxDistance);
    self.distance=0; self.released=NO; self.lastFrame=CACurrentMediaTime();
    static uint32_t nextID=100;
    self.identity=++nextID;
    UIView *hit=[target hitTest:self.origin withEvent:nil];
    if (!hit) return NO;
    @try {
        UITouch *touch=[[UITouch alloc] init];
        SEL win=P14BoostSetter(touch,@"_setWindow:",@"setWindow:");
        SEL view=P14BoostSetter(touch,@"_setView:",@"setView:");
        SEL location=NSSelectorFromString(@"_setLocationInWindow:resetPrevious:");
        if (!win || !view || ![touch respondsToSelector:location]) return NO;
        ((void(*)(id,SEL,id))objc_msgSend)(touch,win,target);
        ((void(*)(id,SEL,id))objc_msgSend)(touch,view,hit);
        ((void(*)(id,SEL,CGPoint,BOOL))objc_msgSend)(touch,location,self.origin,YES);
        SEL count=P14BoostSetter(touch,@"_setTapCount:",@"setTapCount:");
        if(count) ((void(*)(id,SEL,NSUInteger))objc_msgSend)(touch,count,1);
        self.target=target;
        self.touch=touch;
        ++gDPadTouchCount;
        if (!P14BoostDeliver(touch,UITouchPhaseBegan,self.origin,self.identity)) {
            self.touch=nil; self.target=nil; if(gDPadTouchCount) --gDPadTouchCount;
            return NO;
        }
        self.link=[CADisplayLink displayLinkWithTarget:self selector:@selector(step:)];
        self.link.preferredFramesPerSecond=60;
        [self.link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
        NSLog(@"[P14Menu DPad] began id=%u direction=%ld",self.identity,(long)direction);
        return YES;
    } @catch(NSException *e) {
        NSLog(@"[P14Menu DPad] begin failed: %@",e.reason);
        [self cancel]; return NO;
    }
}
- (void)step:(CADisplayLink *)sender {
    if (!self.touch) { [self cancel]; return; }
    if (!self.target || self.target.hidden || UIApplication.sharedApplication.applicationState!=UIApplicationStateActive) {
        [self cancel]; return;
    }
    CFTimeInterval now=CACurrentMediaTime();
    CGFloat dt=MAX(0.001,MIN(0.035,now-self.lastFrame));
    self.lastFrame=now;
    CGFloat limit=self.released ? MAX(self.minDistance,self.distance) : self.maxDistance;
    CGFloat next=MIN(limit,self.distance+dt*850);
    if (next>self.distance) {
        CGPoint point=CGPointMake(self.origin.x+self.direction.dx*next,self.origin.y+self.direction.dy*next);
        @try {
            SEL location=NSSelectorFromString(@"_setLocationInWindow:resetPrevious:");
            ((void(*)(id,SEL,CGPoint,BOOL))objc_msgSend)(self.touch,location,point,NO);
            self.point=point;
            if (!P14BoostDeliver(self.touch,UITouchPhaseMoved,point,self.identity)) {
                [self cancel]; return;
            }
            self.distance=next;
        } @catch(NSException *e) {
            NSLog(@"[P14Menu DPad] move failed: %@",e.reason);
            [self cancel]; return;
        }
    }
    if (self.released && self.distance>=self.minDistance) [self finish:UITouchPhaseEnded];
    // At the edge, keep the same contact active until release; never teleport.
}
- (void)releaseFinger {
    if(!self.touch) return;
    self.released=YES;
    if(self.distance>=self.minDistance) [self finish:UITouchPhaseEnded];
}
- (void)finish:(UITouchPhase)phase {
    [self.link invalidate]; self.link=nil;
    UITouch *touch=self.touch;
    if (!touch) return;
    self.touch=nil; self.target=nil;
    BOOL sent=P14BoostDeliver(touch,phase,self.point,self.identity);
    if(gDPadTouchCount) --gDPadTouchCount;
    NSLog(@"[P14Menu DPad] %@ id=%u distance=%.1f sent=%d",phase==UITouchPhaseEnded?@"ended":@"cancelled",self.identity,self.distance,sent);
}
- (void)cancel { [self finish:UITouchPhaseCancelled]; }
@end

__attribute__((objc_runtime_name("VT14V1_P14DPadOverlay")))
@interface P14DPadOverlay : UIView
@property(nonatomic,strong) NSArray<UIButton *> *arrows;
@property(nonatomic,strong) UIButton *moveButton,*resizeButton;
@property(nonatomic,strong) NSArray<P14DPadDrag *> *dragSessions;
@property(nonatomic,strong) NSMutableIndexSet *pressedDirections;
@property(nonatomic,strong) NSMutableArray<NSNumber *> *requestTokens;
@property(nonatomic) CGFloat resizeStart;
- (void)clamp;
- (void)cancelDrag;
- (void)saveLayout;
@end

@implementation P14DPadOverlay
- (UIButton *)makeButton:(NSString *)symbol label:(NSString *)label {
    UIButton *b=[UIButton buttonWithType:UIButtonTypeCustom];
    b.backgroundColor=[UIColor colorWithRed:0.12 green:0.08 blue:0.09 alpha:0.90];
    b.layer.borderColor=[UIColor colorWithWhite:1 alpha:0.18].CGColor;
    b.layer.borderWidth=0.8;
    b.layer.cornerCurve=kCACornerCurveContinuous;
    b.tintColor=UIColor.whiteColor;
    [b setImage:[UIImage systemImageNamed:symbol] forState:UIControlStateNormal];
    b.accessibilityLabel=label;
    b.exclusiveTouch=NO;
    return b;
}
- (instancetype)initWithFrame:(CGRect)frame {
    if(!(self=[super initWithFrame:frame])) return nil;
    self.backgroundColor=UIColor.clearColor;
    self.multipleTouchEnabled=YES;
    self.dragSessions=@[[P14DPadDrag new],[P14DPadDrag new],[P14DPadDrag new],[P14DPadDrag new]];
    self.pressedDirections=[NSMutableIndexSet indexSet];
    self.requestTokens=[@[@0,@0,@0,@0] mutableCopy];
    NSMutableArray *buttons=[NSMutableArray array];
    NSArray *icons=@[@"arrow.up",@"arrow.down",@"arrow.left",@"arrow.right"];
    NSArray *labels=@[P14T(@"Arrastar para cima"),P14T(@"Arrastar para baixo"),P14T(@"Arrastar para a esquerda"),P14T(@"Arrastar para a direita")];
    for(NSInteger i=0;i<4;i++) {
        UIButton *b=[self makeButton:icons[i] label:labels[i]];
        b.tag=i;
        [b addTarget:self action:@selector(pressDown:) forControlEvents:UIControlEventTouchDown];
        [b addTarget:self action:@selector(pressUp:) forControlEvents:UIControlEventTouchUpInside|UIControlEventTouchUpOutside];
        [b addTarget:self action:@selector(pressCancel:) forControlEvents:UIControlEventTouchCancel];
        [self addSubview:b]; [buttons addObject:b];
    }
    self.arrows=buttons.copy;
    self.moveButton=[self makeButton:@"arrow.up.and.down.and.arrow.left.and.right" label:P14T(@"Mover DPad")];
    self.resizeButton=[self makeButton:@"arrow.up.left.and.arrow.down.right" label:P14T(@"Redimensionar DPad")];
    [self addSubview:self.moveButton]; [self addSubview:self.resizeButton];
    [self.moveButton addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(move:)]];
    [self.resizeButton addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(resize:)]];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(interrupted:) name:UIApplicationWillResignActiveNotification object:nil];
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat s=MIN(self.bounds.size.width,self.bounds.size.height);
    CGFloat b=s*0.29,mid=s*0.5;
    self.arrows[0].frame=CGRectMake(mid-b/2,0,b,b);
    self.arrows[1].frame=CGRectMake(mid-b/2,s-b,b,b);
    self.arrows[2].frame=CGRectMake(0,mid-b/2,b,b);
    self.arrows[3].frame=CGRectMake(s-b,mid-b/2,b,b);
    CGFloat handle=MAX(28,MIN(38,s*0.18));
    self.moveButton.frame=CGRectMake(s-handle,0,handle,handle);
    self.resizeButton.frame=CGRectMake(s-handle,s-handle,handle,handle);
    UIImageSymbolConfiguration *arrows=[UIImageSymbolConfiguration configurationWithPointSize:b*0.46 weight:UIImageSymbolWeightBold];
    UIImageSymbolConfiguration *handles=[UIImageSymbolConfiguration configurationWithPointSize:handle*0.45 weight:UIImageSymbolWeightSemibold];
    for(UIButton *button in self.arrows) {
        button.layer.cornerRadius=b*0.24;
        [button setPreferredSymbolConfiguration:arrows forImageInState:UIControlStateNormal];
    }
    for(UIButton *button in @[self.moveButton,self.resizeButton]) {
        button.layer.cornerRadius=handle*0.27;
        [button setPreferredSymbolConfiguration:handles forImageInState:UIControlStateNormal];
    }
}
- (BOOL)pointInside:(CGPoint)p withEvent:(UIEvent *)event {
    // Empty center and gaps must not intercept the game's real gestures.
    for(UIView *v in self.subviews) if(!v.hidden && v.userInteractionEnabled && CGRectContainsPoint(v.frame,p)) return YES;
    return NO;
}
- (NSUInteger)nextToken:(NSUInteger)i {
    NSUInteger token=self.requestTokens[i].unsignedIntegerValue+1;
    self.requestTokens[i]=@(token); return token;
}
- (void)restoreButton:(NSUInteger)i {
    UIButton *button=self.arrows[i];
    button.backgroundColor=[UIColor colorWithRed:0.12 green:0.08 blue:0.09 alpha:0.90];
    [self.pressedDirections removeIndex:i];
}
- (void)pressDown:(UIButton *)button {
    NSUInteger i=(NSUInteger)button.tag;
    if(i>=self.dragSessions.count || [self.pressedDirections containsIndex:i]) return;
    [self.pressedDirections addIndex:i];
    button.backgroundColor=[UIColor colorWithWhite:0.38 alpha:0.92];
    NSUInteger token=[self nextToken:i];
    dispatch_async(dispatch_get_main_queue(),^{
        if(token!=self.requestTokens[i].unsignedIntegerValue || ![self.pressedDirections containsIndex:i] || !self.window) return;
        if (![self.dragSessions[i] begin:(P14DPadDirection)i overlay:self.window]) {
            button.backgroundColor=[UIColor colorWithRed:0.45 green:0.14 blue:0.16 alpha:0.92];
            button.accessibilityValue=P14T(@"Envio indisponível");
            NSLog(@"[P14Menu DPad] direction %lu unavailable",(unsigned long)i);
        } else button.accessibilityValue=nil;
    });
}
- (void)pressUp:(UIButton *)button {
    NSUInteger i=(NSUInteger)button.tag;
    if(i>=self.dragSessions.count) return;
    NSUInteger token=self.requestTokens[i].unsignedIntegerValue;
    dispatch_async(dispatch_get_main_queue(),^{
        if(token!=self.requestTokens[i].unsignedIntegerValue || ![self.pressedDirections containsIndex:i]) return;
        [self.dragSessions[i] releaseFinger]; [self restoreButton:i];
    });
}
- (void)pressCancel:(UIButton *)button {
    NSUInteger i=(NSUInteger)button.tag;
    if(i>=self.dragSessions.count) return;
    NSUInteger token=[self nextToken:i];
    [self restoreButton:i];
    dispatch_async(dispatch_get_main_queue(),^{
        if(token==self.requestTokens[i].unsignedIntegerValue) [self.dragSessions[i] cancel];
    });
}
- (void)cancelDrag {
    for(NSUInteger i=0;i<self.dragSessions.count;i++) {
        [self nextToken:i]; [self.dragSessions[i] cancel]; [self restoreButton:i];
    }
}
- (void)interrupted:(NSNotification *)note { [self cancelDrag]; }
- (void)clamp {
    if(!self.superview) return;
    CGRect safe=UIEdgeInsetsInsetRect(self.superview.bounds,self.superview.safeAreaInsets);
    CGFloat maximum=MIN(320,MIN(safe.size.width,safe.size.height));
    if(maximum<1) return;
    CGFloat size=MIN(maximum,MAX(MIN(110,maximum),self.bounds.size.width));
    self.bounds=CGRectMake(0,0,size,size);
    CGFloat half=size/2;
    self.center=CGPointMake(MAX(CGRectGetMinX(safe)+half,MIN(self.center.x,CGRectGetMaxX(safe)-half)),
                            MAX(CGRectGetMinY(safe)+half,MIN(self.center.y,CGRectGetMaxY(safe)-half)));
    [self setNeedsLayout];
}
- (void)saveLayout {
    if(!self.superview) return;
    CGRect safe=UIEdgeInsetsInsetRect(self.superview.bounds,self.superview.safeAreaInsets);
    if(safe.size.width<=0 || safe.size.height<=0) return;
    NSUserDefaults *d=NSUserDefaults.standardUserDefaults;
    [d setDouble:self.bounds.size.width forKey:@"VT14.DPad.Size"];
    [d setDouble:(self.center.x-safe.origin.x)/safe.size.width forKey:@"VT14.DPad.X"];
    [d setDouble:(self.center.y-safe.origin.y)/safe.size.height forKey:@"VT14.DPad.Y"];
}
- (void)move:(UIPanGestureRecognizer *)g {
    if(!self.superview) return;
    if(g.state==UIGestureRecognizerStateBegan) [self cancelDrag];
    CGPoint d=[g translationInView:self.superview];
    self.center=CGPointMake(self.center.x+d.x,self.center.y+d.y);
    [g setTranslation:CGPointZero inView:self.superview]; [self clamp];
    if(g.state==UIGestureRecognizerStateEnded || g.state==UIGestureRecognizerStateCancelled) [self saveLayout];
}
- (void)resize:(UIPanGestureRecognizer *)g {
    if(!self.superview) return;
    if(g.state==UIGestureRecognizerStateBegan) { [self cancelDrag]; self.resizeStart=self.bounds.size.width; }
    CGPoint d=[g translationInView:self.superview];
    CGFloat size=MAX(110,MIN(320,self.resizeStart+(d.x+d.y)*0.5));
    self.bounds=CGRectMake(0,0,size,size); [self clamp];
    if(g.state==UIGestureRecognizerStateEnded || g.state==UIGestureRecognizerStateCancelled) [self saveLayout];
}
- (void)dealloc { [NSNotificationCenter.defaultCenter removeObserver:self]; }
@end

__attribute__((objc_runtime_name("VT14V1_P14DPadController")))
@interface P14DPadController : UIViewController
@property(nonatomic,strong) P14DPadOverlay *pad;
@end
@implementation P14DPadController
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews]; [self.pad clamp];
}
@end

static P14Window *gDPadWindow;
static P14DPadOverlay *gDPadOverlay;
static void P14DPadStart(void) {
    if(gDPadWindow) { gDPadWindow.hidden=NO; return; }
    UIWindowScene *scene=P14ForegroundWindowScene();
    if(!scene && !UIApplication.sharedApplication.keyWindow) return;
    P14Window *window=scene?[[P14Window alloc] initWithWindowScene:scene]:[[P14Window alloc] initWithFrame:UIScreen.mainScreen.bounds];
    window.windowLevel=UIWindowLevelAlert+95;
    window.backgroundColor=UIColor.clearColor;
    P14DPadController *vc=[P14DPadController new];
    vc.view.backgroundColor=UIColor.clearColor;
    window.rootViewController=vc;
    [P14EmbeddedWindows() addObject:window];
    CGRect safe=UIEdgeInsetsInsetRect(vc.view.bounds,vc.view.safeAreaInsets);
    NSUserDefaults *d=NSUserDefaults.standardUserDefaults;
    [d registerDefaults:@{@"VT14.DPad.Size":@168,@"VT14.DPad.X":@0.30,@"VT14.DPad.Y":@0.76}];
    CGFloat size=MAX(110,MIN(320,[d doubleForKey:@"VT14.DPad.Size"]));
    P14DPadOverlay *pad=[[P14DPadOverlay alloc] initWithFrame:CGRectMake(0,0,size,size)];
    pad.center=CGPointMake(safe.origin.x+safe.size.width*[d doubleForKey:@"VT14.DPad.X"],
                           safe.origin.y+safe.size.height*[d doubleForKey:@"VT14.DPad.Y"]);
    [vc.view addSubview:pad]; vc.pad=pad;
    gDPadWindow=window; gDPadOverlay=pad;
    window.hidden=NO;
    [pad clamp];
}
static void P14DPadStop(void) {
    [gDPadOverlay cancelDrag];
    [gDPadOverlay saveLayout];
    [gDPadOverlay removeFromSuperview]; gDPadOverlay=nil;
    gDPadWindow.hidden=YES;
    gDPadWindow.rootViewController=nil;
    [P14EmbeddedWindows() removeObject:gDPadWindow];
    gDPadWindow=nil;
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



#pragma mark - Runtime Game Tuning

// Best-effort native tuning for games that use UIKit + Core Animation + Metal.
// Engine-owned render loops and GPU post-processing still require an engine adapter.
static IMP P14OriginalMetalSetDrawableSize = NULL;
static IMP P14OriginalDisplayLinkSetRange = NULL;
static IMP P14OriginalDisplayLinkSetFPS = NULL;
static IMP P14OriginalDisplayLinkAddToRunLoop = NULL;
static IMP P14OriginalScrollSetDelay = NULL;
static IMP P14OriginalViewDidMoveToWindow = NULL;
static char P14OriginalDrawableSizeKey;
static char P14OriginalLayerFiltersKey;
static char P14OriginalScrollDelayKey;
static char P14OriginalMultipleTouchKey;
static char P14OriginalExclusiveTouchKey;
static char P14OriginalGestureDelayBeganKey;
static char P14OriginalGestureDelayEndedKey;
static char P14OriginalDisplayRangeKey;
static char P14OriginalDisplayFPSKey;
static NSHashTable<CADisplayLink *> *P14TrackedDisplayLinks;
static BOOL P14RuntimeHooksInstalled = NO;

static BOOL P14GameWindow(UIWindow *window) {
    return window && window.windowLevel <= UIWindowLevelNormal + 0.01;
}
static BOOL P14TouchTuningEnabled(void) {
    id value=[NSUserDefaults.standardUserDefaults objectForKey:@"VT14.Game.TouchResponsive"];
    return value ? [value boolValue] : YES;
}
static BOOL P14MaxFPSRequested(void) {
    return [NSUserDefaults.standardUserDefaults boolForKey:@"VT14.Game.MaxFPS"];
}
static CGFloat P14QualityScale(void) {
    return [NSUserDefaults.standardUserDefaults integerForKey:@"VT14.Game.Quality"]==0 ? 0.72 : 1.0;
}
static CGSize P14AdjustedDrawableSize(CAMetalLayer *layer, CGSize requested) {
    if(requested.width<=0 || requested.height<=0) return requested;
    CGFloat scale=P14QualityScale();
    NSInteger mode=[NSUserDefaults.standardUserDefaults integerForKey:@"VT14.Game.Resolution"];
    CGFloat intensity=MAX(0,MIN(100,[NSUserDefaults.standardUserDefaults floatForKey:@"VT14.Game.Stretch"]))/100.0;
    CGFloat ratios[]={0.0,4.0/3.0,16.0/9.0,19.5/9.0,21.0/9.0};
    CGFloat ratio=requested.width/requested.height;
    if(mode>0 && mode<5 && intensity>0) {
        CGFloat target=ratios[mode];
        ratio=ratio+(target-ratio)*intensity;
    }
    CGFloat area=requested.width*requested.height*scale*scale;
    CGFloat width=sqrt(area*ratio);
    CGFloat height=sqrt(area/ratio);
    // CAMetalLayer não expõe maximumDrawableSize no SDK público.
    // O drawable é limitado pelo tamanho solicitado e pelo sistema; não
    // consultamos seletores privados adicionais no caminho de renderização.
    return CGSizeMake(MAX(1,round(width)),MAX(1,round(height)));
}
static void P14ApplyMetalLayer(CAMetalLayer *layer) {
    if(!layer || !P14OriginalMetalSetDrawableSize) return;
    NSValue *saved=objc_getAssociatedObject(layer,&P14OriginalDrawableSizeKey);
    // Camadas que já existiam antes da instalação dos hooks não passaram
    // pelo setter interceptado. Captura o drawable atual como baseline.
    if(!saved) {
        CGSize current=layer.drawableSize;
        if(current.width<=0 || current.height<=0) return;
        saved=[NSValue valueWithCGSize:current];
        objc_setAssociatedObject(layer,&P14OriginalDrawableSizeKey,saved,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    CGSize original=saved.CGSizeValue;
    CGSize adjusted=P14AdjustedDrawableSize(layer,original);
    ((void(*)(id,SEL,CGSize))P14OriginalMetalSetDrawableSize)(layer,@selector(setDrawableSize:),adjusted);
}
static void P14HookMetalSetDrawableSize(CAMetalLayer *layer, SEL command, CGSize size) {
    if(!P14OriginalMetalSetDrawableSize) return;
    id delegate=layer.delegate;
    UIWindow *window=[delegate isKindOfClass:UIView.class] ? [(UIView *)delegate window] : nil;
    if(!P14GameWindow(window)) {
        ((void(*)(id,SEL,CGSize))P14OriginalMetalSetDrawableSize)(layer,command,size);
        return;
    }
    objc_setAssociatedObject(layer,&P14OriginalDrawableSizeKey,[NSValue valueWithCGSize:size],OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    CGSize adjusted=P14AdjustedDrawableSize(layer,size);
    ((void(*)(id,SEL,CGSize))P14OriginalMetalSetDrawableSize)(layer,command,adjusted);
}
static void P14ApplyMetalLayerTree(CALayer *layer) {
    if(!layer) return;
    if([layer isKindOfClass:CAMetalLayer.class]) P14ApplyMetalLayer((CAMetalLayer *)layer);
    for(CALayer *child in layer.sublayers) P14ApplyMetalLayerTree(child);
}
static void P14ApplyMetalLayersInView(UIView *view) {
    if(!view) return;
    P14ApplyMetalLayerTree(view.layer);
    for(UIView *child in view.subviews) P14ApplyMetalLayersInView(child);
}
static void P14ApplySaturationToWindow(UIWindow *window) {
    if(!P14GameWindow(window)) return;
    CGFloat saturation=[NSUserDefaults.standardUserDefaults objectForKey:@"VT14.Game.Saturation"] ?
        [NSUserDefaults.standardUserDefaults floatForKey:@"VT14.Game.Saturation"]/100.0 : 1.0;
    saturation=MAX(0,MIN(3,saturation));
    CALayer *layer=window.layer;
    NSArray *original=objc_getAssociatedObject(layer,&P14OriginalLayerFiltersKey);
    if(!original) {
        @try { original=[layer valueForKey:@"filters"] ?: @[]; objc_setAssociatedObject(layer,&P14OriginalLayerFiltersKey,original,OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
        @catch(NSException *exception) { NSLog(@"[P14Menu] CA layer filters indisponíveis: %@",exception); return; }
    }
    if(fabs(saturation-1.0)<0.01) {
        @try { [layer setValue:original forKey:@"filters"]; } @catch(NSException *exception) { NSLog(@"[P14Menu] Não foi possível restaurar filtros: %@",exception); }
        return;
    }
    Class filterClass=NSClassFromString(@"CAFilter");
    SEL factory=NSSelectorFromString(@"filterWithType:");
    if(!filterClass || ![filterClass respondsToSelector:factory]) {
        NSLog(@"[P14Menu] CAFilter colorMatrix não disponível nesta versão do sistema.");
        return;
    }
    id (*makeFilter)(id,SEL,id)=(id(*)(id,SEL,id))[filterClass methodForSelector:factory];
    id filter=makeFilter(filterClass,factory,@"colorMatrix");
    if(!filter) return;
    CGFloat s=saturation;
    NSArray *r=@[@(0.213+0.787*s),@(0.715-0.715*s),@(0.072-0.072*s),@0];
    NSArray *g=@[@(0.213-0.213*s),@(0.715+0.285*s),@(0.072-0.072*s),@0];
    NSArray *b=@[@(0.213-0.213*s),@(0.715-0.715*s),@(0.072+0.928*s),@0];
    @try {
        [filter setValue:r forKey:@"inputRVector"];
        [filter setValue:g forKey:@"inputGVector"];
        [filter setValue:b forKey:@"inputBVector"];
        [filter setValue:@[@0,@0,@0,@1] forKey:@"inputAVector"];
        [filter setValue:@[@0,@0,@0,@0] forKey:@"inputBiasVector"];
        [layer setValue:[original arrayByAddingObject:filter] forKey:@"filters"];
    } @catch(NSException *exception) {
        NSLog(@"[P14Menu] Falha ao aplicar matriz de saturação: %@",exception);
    }
}
static void P14ApplyTrackedDisplayLinks(void) {
    if(!P14TrackedDisplayLinks) return;
    for(CADisplayLink *link in P14TrackedDisplayLinks.allObjects) {
        if(P14MaxFPSRequested()) {
            if(@available(iOS 15.0,*)) {
                if(!objc_getAssociatedObject(link,&P14OriginalDisplayRangeKey)) {
                    CAFrameRateRange old=link.preferredFrameRateRange;
                    objc_setAssociatedObject(link,&P14OriginalDisplayRangeKey,[NSValue value:&old withObjCType:@encode(CAFrameRateRange)],OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                }
                NSInteger hz=MAX(60,MIN(120,UIScreen.mainScreen.maximumFramesPerSecond));
                CAFrameRateRange forced={60.0,(float)hz,(float)hz};
                if(P14OriginalDisplayLinkSetRange) ((void(*)(id,SEL,CAFrameRateRange))P14OriginalDisplayLinkSetRange)(link,@selector(setPreferredFrameRateRange:),forced);
            } else {
                if(!objc_getAssociatedObject(link,&P14OriginalDisplayFPSKey)) objc_setAssociatedObject(link,&P14OriginalDisplayFPSKey,@(link.preferredFramesPerSecond),OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                if(P14OriginalDisplayLinkSetFPS) ((void(*)(id,SEL,NSInteger))P14OriginalDisplayLinkSetFPS)(link,@selector(setPreferredFramesPerSecond:),MIN(120,UIScreen.mainScreen.maximumFramesPerSecond));
            }
        } else {
            NSValue *savedRange=objc_getAssociatedObject(link,&P14OriginalDisplayRangeKey);
            if(savedRange && P14OriginalDisplayLinkSetRange) { CAFrameRateRange old; [savedRange getValue:&old]; ((void(*)(id,SEL,CAFrameRateRange))P14OriginalDisplayLinkSetRange)(link,@selector(setPreferredFrameRateRange:),old); objc_setAssociatedObject(link,&P14OriginalDisplayRangeKey,nil,OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
            NSNumber *savedFPS=objc_getAssociatedObject(link,&P14OriginalDisplayFPSKey);
            if(savedFPS && P14OriginalDisplayLinkSetFPS) { ((void(*)(id,SEL,NSInteger))P14OriginalDisplayLinkSetFPS)(link,@selector(setPreferredFramesPerSecond:),savedFPS.integerValue); objc_setAssociatedObject(link,&P14OriginalDisplayFPSKey,nil,OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
        }
    }
}
static void P14ApplyTouchToViewTree(UIView *root) {
    if(!root) return;
    NSMutableArray<UIView *> *stack=[NSMutableArray arrayWithObject:root];
    while(stack.count) {
        UIView *view=stack.lastObject; [stack removeLastObject];
        if(P14TouchTuningEnabled()) {
            // Guarda os valores do jogo uma vez para que desativar o ajuste
            // restaure exatamente o comportamento anterior.
            if(!objc_getAssociatedObject(view,&P14OriginalMultipleTouchKey))
                objc_setAssociatedObject(view,&P14OriginalMultipleTouchKey,@(view.multipleTouchEnabled),OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            if(!objc_getAssociatedObject(view,&P14OriginalExclusiveTouchKey))
                objc_setAssociatedObject(view,&P14OriginalExclusiveTouchKey,@(view.exclusiveTouch),OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            view.multipleTouchEnabled=YES;
            view.exclusiveTouch=NO;
            if([view isKindOfClass:UIScrollView.class]) {
                UIScrollView *scroll=(UIScrollView *)view;
                NSNumber *saved=objc_getAssociatedObject(scroll,&P14OriginalScrollDelayKey);
                if(!saved) {
                    saved=@(scroll.delaysContentTouches);
                    objc_setAssociatedObject(scroll,&P14OriginalScrollDelayKey,saved,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                }
                scroll.delaysContentTouches=NO;
                scroll.canCancelContentTouches=YES;
            }
            for(UIGestureRecognizer *gesture in view.gestureRecognizers) {
                if(!objc_getAssociatedObject(gesture,&P14OriginalGestureDelayBeganKey))
                    objc_setAssociatedObject(gesture,&P14OriginalGestureDelayBeganKey,@(gesture.delaysTouchesBegan),OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                if(!objc_getAssociatedObject(gesture,&P14OriginalGestureDelayEndedKey))
                    objc_setAssociatedObject(gesture,&P14OriginalGestureDelayEndedKey,@(gesture.delaysTouchesEnded),OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                gesture.delaysTouchesBegan=NO;
                gesture.delaysTouchesEnded=NO;
            }
        } else {
            NSNumber *multi=objc_getAssociatedObject(view,&P14OriginalMultipleTouchKey);
            NSNumber *exclusive=objc_getAssociatedObject(view,&P14OriginalExclusiveTouchKey);
            if(multi) view.multipleTouchEnabled=multi.boolValue;
            if(exclusive) view.exclusiveTouch=exclusive.boolValue;
            for(UIGestureRecognizer *gesture in view.gestureRecognizers) {
                NSNumber *began=objc_getAssociatedObject(gesture,&P14OriginalGestureDelayBeganKey);
                NSNumber *ended=objc_getAssociatedObject(gesture,&P14OriginalGestureDelayEndedKey);
                if(began) gesture.delaysTouchesBegan=began.boolValue;
                if(ended) gesture.delaysTouchesEnded=ended.boolValue;
            }
            if([view isKindOfClass:UIScrollView.class]) {
                UIScrollView *scroll=(UIScrollView *)view;
                NSNumber *saved=objc_getAssociatedObject(scroll,&P14OriginalScrollDelayKey);
                if(saved) scroll.delaysContentTouches=saved.boolValue;
            }
        }
        [stack addObjectsFromArray:view.subviews];
    }
}
static void P14ApplyRuntimeGameTuning(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        P14ApplyTrackedDisplayLinks();
        for(UIWindow *window in P14AllWindows()) {
            if(!P14GameWindow(window) || [P14EmbeddedWindows() containsObject:window]) continue;
            P14ApplySaturationToWindow(window);
            P14ApplyMetalLayersInView(window);
            P14ApplyTouchToViewTree(window);
        }
    });
}
static void P14HookDisplayLinkSetRange(CADisplayLink *link, SEL command, CAFrameRateRange range) {
    if(P14OriginalDisplayLinkSetRange) {
        if(P14MaxFPSRequested()) {
            objc_setAssociatedObject(link,&P14OriginalDisplayRangeKey,[NSValue value:&range withObjCType:@encode(CAFrameRateRange)],OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            NSInteger maxHz=MAX(60,MIN(120,UIScreen.mainScreen.maximumFramesPerSecond));
            CAFrameRateRange forced={60.0,(float)maxHz,(float)maxHz};
            ((void(*)(id,SEL,CAFrameRateRange))P14OriginalDisplayLinkSetRange)(link,command,forced);
        } else ((void(*)(id,SEL,CAFrameRateRange))P14OriginalDisplayLinkSetRange)(link,command,range);
    }
}
static void P14HookDisplayLinkSetFPS(CADisplayLink *link, SEL command, NSInteger fps) {
    if(P14OriginalDisplayLinkSetFPS) {
        if(P14MaxFPSRequested()) objc_setAssociatedObject(link,&P14OriginalDisplayFPSKey,@(fps),OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        NSInteger requested=P14MaxFPSRequested() ? MIN(120,UIScreen.mainScreen.maximumFramesPerSecond) : fps;
        ((void(*)(id,SEL,NSInteger))P14OriginalDisplayLinkSetFPS)(link,command,requested);
    }
}
static void P14HookDisplayLinkAdd(CADisplayLink *link, SEL command, NSRunLoop *runLoop, NSRunLoopMode mode) {
    if(!P14TrackedDisplayLinks) P14TrackedDisplayLinks=[NSHashTable weakObjectsHashTable];
    [P14TrackedDisplayLinks addObject:link];
    if(P14MaxFPSRequested()) {
        if(@available(iOS 15.0,*)) {
            NSInteger maxHz=MAX(60,MIN(120,UIScreen.mainScreen.maximumFramesPerSecond));
            CAFrameRateRange forced={60.0,(float)maxHz,(float)maxHz};
            if(P14OriginalDisplayLinkSetRange)
                ((void(*)(id,SEL,CAFrameRateRange))P14OriginalDisplayLinkSetRange)(link,@selector(setPreferredFrameRateRange:),forced);
        } else if(P14OriginalDisplayLinkSetFPS) {
            ((void(*)(id,SEL,NSInteger))P14OriginalDisplayLinkSetFPS)(link,@selector(setPreferredFramesPerSecond:),MIN(120,UIScreen.mainScreen.maximumFramesPerSecond));
        }
    }
    if(P14OriginalDisplayLinkAddToRunLoop)
        ((void(*)(id,SEL,id,id))P14OriginalDisplayLinkAddToRunLoop)(link,command,runLoop,mode);
}
static void P14HookScrollSetDelay(UIScrollView *scroll, SEL command, BOOL delayed) {
    BOOL shouldDelay=P14TouchTuningEnabled() ? NO : delayed;
    if(P14OriginalScrollSetDelay) ((void(*)(id,SEL,BOOL))P14OriginalScrollSetDelay)(scroll,command,shouldDelay);
}
static void P14HookViewDidMoveToWindow(UIView *view, SEL command) {
    if(P14OriginalViewDidMoveToWindow) ((void(*)(id,SEL))P14OriginalViewDidMoveToWindow)(view,command);
    UIWindow *window=view.window;
    if(window && P14GameWindow(window) && ![P14EmbeddedWindows() containsObject:window]) {
        // Coalesce layer/view discovery; never walk the hierarchy on a render thread.
        static CFTimeInterval last=0;
        CFTimeInterval now=CACurrentMediaTime();
        if(now-last>0.08) { last=now; P14ApplyRuntimeGameTuning(); }
    }
}
static void P14InstallRuntimeGameTuningHooks(void) {
    if(P14RuntimeHooksInstalled) return;
    P14RuntimeHooksInstalled=YES;
    Method metal=class_getInstanceMethod(CAMetalLayer.class,@selector(setDrawableSize:));
    if(metal) P14OriginalMetalSetDrawableSize=method_setImplementation(metal,(IMP)P14HookMetalSetDrawableSize);
    Method range=class_getInstanceMethod(CADisplayLink.class,@selector(setPreferredFrameRateRange:));
    if(range) P14OriginalDisplayLinkSetRange=method_setImplementation(range,(IMP)P14HookDisplayLinkSetRange);
    Method fps=class_getInstanceMethod(CADisplayLink.class,@selector(setPreferredFramesPerSecond:));
    if(fps) P14OriginalDisplayLinkSetFPS=method_setImplementation(fps,(IMP)P14HookDisplayLinkSetFPS);
    P14TrackedDisplayLinks=[NSHashTable weakObjectsHashTable];
    Method add=class_getInstanceMethod(CADisplayLink.class,@selector(addToRunLoop:forMode:));
    if(add) P14OriginalDisplayLinkAddToRunLoop=method_setImplementation(add,(IMP)P14HookDisplayLinkAdd);
    Method delay=class_getInstanceMethod(UIScrollView.class,@selector(setDelaysContentTouches:));
    if(delay) P14OriginalScrollSetDelay=method_setImplementation(delay,(IMP)P14HookScrollSetDelay);
    Method moved=class_getInstanceMethod(UIView.class,@selector(didMoveToWindow));
    if(moved) P14OriginalViewDidMoveToWindow=method_setImplementation(moved,(IMP)P14HookViewDidMoveToWindow);
    P14ApplyRuntimeGameTuning();
}


#pragma mark - Game Studio (configuração visual independente)

__attribute__((objc_runtime_name("VT14V1_P14GameStudio")))
@interface P14GameStudio : NSObject <UITextFieldDelegate>
@property(nonatomic,strong) P14Window *window;
@property(nonatomic,strong) UIScrollView *scroll;
@property(nonatomic,strong) UILabel *preview;
@property(nonatomic,strong) UIWindow *textWindow;
@property(nonatomic,strong) UILabel *gameText;
@property(nonatomic,strong) UITextField *messageField;
@property(nonatomic,strong) UITextField *soundField;
@property(nonatomic,strong) WKWebView *soundPlayer;
@property(nonatomic,strong) UIView *soundCard;
@property(nonatomic,strong) CAGradientLayer *textGradient;
@property(nonatomic,strong) UIButton *textCloseButton;
@property(nonatomic,strong) UIButton *mediaCloseButton;
+ (instancetype)shared;
- (void)open;
- (void)close;
@end

@implementation P14GameStudio
+ (instancetype)shared { static P14GameStudio *s; static dispatch_once_t once; dispatch_once(&once,^{s=[P14GameStudio new];}); return s; }

- (UILabel *)label:(NSString *)text y:(CGFloat)y parent:(UIView *)parent {
    UILabel *l=[[UILabel alloc] initWithFrame:CGRectMake(16,y,250,23)];
    l.text=text; l.textColor=UIColor.whiteColor; l.font=[UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    [parent addSubview:l]; return l;
}
- (UISegmentedControl *)segments:(NSArray *)items y:(CGFloat)y parent:(UIView *)parent action:(SEL)action {
    UISegmentedControl *s=[[UISegmentedControl alloc] initWithItems:items];
    s.frame=CGRectMake(16,y,258,32); s.selectedSegmentIndex=0; s.tintColor=P14Accent();
    [s addTarget:self action:action forControlEvents:UIControlEventValueChanged]; [parent addSubview:s]; return s;
}
- (UISlider *)slider:(CGFloat)min max:(CGFloat)max value:(CGFloat)value y:(CGFloat)y parent:(UIView *)parent action:(SEL)action {
    UISlider *s=[[UISlider alloc] initWithFrame:CGRectMake(16,y,258,30)];
    s.minimumValue=min; s.maximumValue=max; s.value=value; s.tintColor=P14Accent();
    [s addTarget:self action:action forControlEvents:UIControlEventValueChanged]; [parent addSubview:s]; return s;
}
- (CGFloat)buildInlineAtY:(CGFloat)y parent:(UIView *)parent {
    NSUserDefaults *d=NSUserDefaults.standardUserDefaults;
    UILabel *heading=[self label:@"GAME STUDIO · TEXTO NA TELA" y:y parent:parent]; heading.frame=CGRectMake(14,y,286,24); y+=30;

    // Ajustes gráficos e de exibição ficam disponíveis na mesma aba do menu.
    [self label:@"Toque responsivo · sem atraso em UIScrollView" y:y parent:parent]; y+=24;
    UISwitch *inlineTouch=[UISwitch new]; inlineTouch.frame=CGRectMake(236,y,50,30); inlineTouch.on=P14TouchTuningEnabled(); [inlineTouch addTarget:self action:@selector(touchChanged:) forControlEvents:UIControlEventValueChanged]; [parent addSubview:inlineTouch]; y+=39;
    [self label:@"Qualidade gráfica" y:y parent:parent]; y+=25;
    UISegmentedControl *inlineQuality=[self segments:@[@"LOW",@"HIGH"] y:y parent:parent action:@selector(qualityChanged:)];
    inlineQuality.selectedSegmentIndex=[d integerForKey:@"VT14.Game.Quality"]; y+=38;
    [self label:@"Saturação" y:y parent:parent]; y+=24;
    UISlider *inlineSat=[self slider:0 max:300 value:[d objectForKey:@"VT14.Game.Saturation"]?[d floatForKey:@"VT14.Game.Saturation"]:100 y:y parent:parent action:@selector(saturationChanged:)];
    inlineSat.tag=101; y+=34;
    [self label:@"Performance máxima (até 120 Hz, se suportado)" y:y parent:parent]; y+=24;
    UISwitch *inlineFPS=[UISwitch new]; inlineFPS.frame=CGRectMake(236,y,50,30); inlineFPS.on=[d boolForKey:@"VT14.Game.MaxFPS"];
    [inlineFPS addTarget:self action:@selector(maxFPSChanged:) forControlEvents:UIControlEventValueChanged]; [parent addSubview:inlineFPS]; y+=40;
    [self label:@"Resolução esticada" y:y parent:parent]; y+=25;
    UISegmentedControl *inlineResolution=[self segments:@[@"Off",@"4:3",@"16:9",@"19.5:9",@"21:9"] y:y parent:parent action:@selector(resolutionChanged:)];
    inlineResolution.selectedSegmentIndex=MAX(0,MIN(4,(NSInteger)[d integerForKey:@"VT14.Game.Resolution"])); y+=38;
    [self label:@"Intensidade do esticamento" y:y parent:parent]; y+=23;
    [self slider:0 max:100 value:[d floatForKey:@"VT14.Game.Stretch"] y:y parent:parent action:@selector(stretchChanged:)]; y+=38;

    self.messageField=[[UITextField alloc] initWithFrame:CGRectMake(14,y,286,38)];
    self.messageField.borderStyle=UITextBorderStyleRoundedRect; self.messageField.backgroundColor=UIColor.whiteColor; self.messageField.textColor=UIColor.blackColor; self.messageField.placeholder=@"Digite o texto (até 200 caracteres)"; self.messageField.text=[d stringForKey:@"VT14.Game.Text"]?:@""; self.messageField.delegate=self;
    [self.messageField addTarget:self action:@selector(textChanged:) forControlEvents:UIControlEventEditingChanged]; [parent addSubview:self.messageField]; y+=46;
    [self label:@"Fonte" y:y parent:parent]; y+=24;
    UISegmentedControl *font=[self segments:@[@"Bold",@"Classic",@"Comic",@"Freehand"] y:y parent:parent action:@selector(fontChanged:)]; font.selectedSegmentIndex=[d integerForKey:@"VT14.Game.Font"]; y+=38;
    UISegmentedControl *font2=[self segments:@[@"Moderna",@"Rústica",@"Serif",@"Typewriter"] y:y parent:parent action:@selector(fontChanged:)]; font2.tag=2; font2.selectedSegmentIndex=MAX(0,(NSInteger)[d integerForKey:@"VT14.Game.Font"]-4); y+=40;
    [self label:@"Estilo e tamanho" y:y parent:parent]; y+=24;
    UISegmentedControl *style=[self segments:@[@"Regular",@"Bold",@"Itálico"] y:y parent:parent action:@selector(styleChanged:)]; style.selectedSegmentIndex=[d integerForKey:@"VT14.Game.Style"]; y+=38;
    UISegmentedControl *size=[self segments:@[@"16",@"20",@"32",@"48"] y:y parent:parent action:@selector(sizeChanged:)]; size.selectedSegmentIndex=[d integerForKey:@"VT14.Game.Size"]; y+=40;
    [self label:@"Cor" y:y parent:parent]; y+=24;
    UISegmentedControl *color=[self segments:@[@"Branco",@"Gradiente"] y:y parent:parent action:@selector(colorModeChanged:)]; color.selectedSegmentIndex=[d integerForKey:@"VT14.Game.ColorMode"]; y+=40;
    UISegmentedControl *marks=[self segments:@[@"Negrito",@"Itálico",@"Tachado",@"Sublinhado"] y:y parent:parent action:@selector(inlineMarkChanged:)]; marks.tag=77; y+=40;
    UIButton *show=[UIButton buttonWithType:UIButtonTypeSystem]; show.frame=CGRectMake(14,y,286,36); [show setTitle:@"Mostrar / atualizar texto no jogo" forState:UIControlStateNormal]; [show setTitleColor:UIColor.whiteColor forState:UIControlStateNormal]; show.backgroundColor=P14Accent(); show.layer.cornerRadius=9; [show addTarget:self action:@selector(showText) forControlEvents:UIControlEventTouchUpInside]; [parent addSubview:show]; y+=46;
    [self label:@"MEDIA CENTER" y:y parent:parent]; y+=28;
    UISegmentedControl *provider=[self segments:@[@"SoundCloud",@"Spotify",@"YouTube"] y:y parent:parent action:@selector(providerChanged:)]; provider.tag=88; provider.selectedSegmentIndex=[d integerForKey:@"VT14.Game.MediaProvider"]; y+=40;
    self.soundField=[[UITextField alloc] initWithFrame:CGRectMake(14,y,286,38)]; self.soundField.borderStyle=UITextBorderStyleRoundedRect; self.soundField.backgroundColor=UIColor.whiteColor; self.soundField.textColor=UIColor.blackColor; self.soundField.placeholder=@"Cole o link da faixa / playlist / vídeo"; self.soundField.text=[d stringForKey:@"VT14.Game.SoundURL"]?:@""; [parent addSubview:self.soundField]; y+=44;
    UIButton *play=[UIButton buttonWithType:UIButtonTypeSystem]; play.frame=CGRectMake(14,y,286,36); [play setTitle:@"Carregar player" forState:UIControlStateNormal]; [play setTitleColor:UIColor.whiteColor forState:UIControlStateNormal]; play.backgroundColor=P14Accent(); play.layer.cornerRadius=9; [play addTarget:self action:@selector(loadSelectedMedia) forControlEvents:UIControlEventTouchUpInside]; [parent addSubview:play]; y+=42;
    UIView *card=[[UIView alloc] initWithFrame:CGRectMake(12,y,290,166)]; card.backgroundColor=UIColor.whiteColor; card.layer.cornerRadius=8; [parent addSubview:card]; self.soundCard=card;
    self.soundPlayer=[[WKWebView alloc] initWithFrame:card.bounds]; self.soundPlayer.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight; [card addSubview:self.soundPlayer];
    UIButton *mediaClose=[UIButton buttonWithType:UIButtonTypeSystem]; mediaClose.frame=CGRectMake(250,4,34,30); [mediaClose setTitle:@"×" forState:UIControlStateNormal]; mediaClose.titleLabel.font=[UIFont systemFontOfSize:25 weight:UIFontWeightBold]; [mediaClose setTitleColor:UIColor.blackColor forState:UIControlStateNormal]; [mediaClose addTarget:self action:@selector(closeMedia) forControlEvents:UIControlEventTouchUpInside]; [card addSubview:mediaClose]; self.mediaCloseButton=mediaClose;
    y+=176;
    return y;
}
- (void)inlineMarkChanged:(UISegmentedControl *)s {
    NSInteger idx=s.selectedSegmentIndex; NSString *key=[NSString stringWithFormat:@"VT14.Game.Mark.%ld",(long)idx];
    [NSUserDefaults.standardUserDefaults setBool:![NSUserDefaults.standardUserDefaults boolForKey:key] forKey:key]; [self applyTextStyle];
}
- (void)providerChanged:(UISegmentedControl *)s { [NSUserDefaults.standardUserDefaults setInteger:s.selectedSegmentIndex forKey:@"VT14.Game.MediaProvider"]; }
- (void)loadSelectedMedia {
    NSString *raw=[self.soundField.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    NSURLComponents *c=[NSURLComponents componentsWithString:raw]; NSString *host=c.host.lowercaseString;
    if(!c || !host.length) return;
    NSInteger provider=[NSUserDefaults.standardUserDefaults integerForKey:@"VT14.Game.MediaProvider"];
    NSString *embed=nil;
    if(provider==0 && ([host isEqualToString:@"soundcloud.com"] || [host isEqualToString:@"www.soundcloud.com"] || [host isEqualToString:@"on.soundcloud.com"])) {
        NSString *q=[raw stringByAddingPercentEncodingWithAllowedCharacters:NSCharacterSet.URLQueryAllowedCharacterSet];
        embed=[NSString stringWithFormat:@"https://w.soundcloud.com/player/?url=%@&color=%%23a970ff",q];
    } else if(provider==1 && ([host isEqualToString:@"open.spotify.com"] || [host isEqualToString:@"www.spotify.com"])) {
        NSString *path=c.path ?: @""; if([path hasPrefix:@"/embed/"]) embed=[@"https://open.spotify.com" stringByAppendingString:path]; else if(path.length>1) embed=[NSString stringWithFormat:@"https://open.spotify.com/embed%@",path];
    } else if(provider==2 && ([host isEqualToString:@"youtu.be"] || [host isEqualToString:@"www.youtube.com"] || [host isEqualToString:@"youtube.com"] || [host isEqualToString:@"m.youtube.com"])) {
        NSString *video=nil;
        if([host containsString:@"youtu.be"]) video=[c.path stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"/"]];
        else if([c.path containsString:@"/shorts/"] || [c.path containsString:@"/live/"] || [c.path containsString:@"/embed/"]) video=[[c.path componentsSeparatedByString:@"/"] lastObject];
        else if([c.path isEqualToString:@"/watch"]) for(NSURLQueryItem *item in c.queryItems) if([item.name isEqualToString:@"v"]) video=item.value;
        if(video.length) embed=[NSString stringWithFormat:@"https://www.youtube.com/embed/%@",video];
    }
    if(!embed.length) { NSLog(@"[P14Menu] URL incompatível com o player selecionado"); return; }
    NSURL *embedURL=[NSURL URLWithString:embed];
    if(!embedURL || ![@[@"https"] containsObject:embedURL.scheme.lowercaseString]) return;
    [NSUserDefaults.standardUserDefaults setObject:raw forKey:@"VT14.Game.SoundURL"];
    self.soundCard.hidden=NO;
    [self.soundPlayer loadRequest:[NSURLRequest requestWithURL:embedURL cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:20]];
}
- (void)closeMedia {
    [self.soundPlayer stopLoading];
    [self.soundPlayer loadHTMLString:@"<html><body style='background:#fff'></body></html>" baseURL:nil];
    self.soundCard.hidden=YES;
}
- (void)closeText {
    [self.textGradient removeFromSuperlayer]; self.textGradient=nil;
    self.textWindow.hidden=YES; self.textWindow.rootViewController=nil; self.textWindow=nil;
    self.gameText=nil; self.textCloseButton=nil;
}
- (void)dragText:(UIPanGestureRecognizer *)gesture {
    if(!self.gameText || !self.textWindow) return;
    CGPoint delta=[gesture translationInView:self.textWindow];
    CGPoint center=self.gameText.center; center.x+=delta.x; center.y+=delta.y;
    CGSize size=self.gameText.bounds.size; CGRect safe=UIEdgeInsetsInsetRect(self.textWindow.bounds,self.textWindow.safeAreaInsets);
    center.x=MAX(CGRectGetMinX(safe)+size.width/2,MIN(center.x,CGRectGetMaxX(safe)-size.width/2));
    center.y=MAX(CGRectGetMinY(safe)+size.height/2,MIN(center.y,CGRectGetMaxY(safe)-size.height/2));
    self.gameText.center=center; [gesture setTranslation:CGPointZero inView:self.textWindow];
    if(gesture.state==UIGestureRecognizerStateEnded) {
        NSUserDefaults *d=NSUserDefaults.standardUserDefaults;
        [d setFloat:center.x forKey:@"VT14.Game.TextCenterX"]; [d setFloat:center.y forKey:@"VT14.Game.TextCenterY"];
    }
}
- (void)open {
    if(self.window) { self.window.hidden=NO; return; }
    UIWindowScene *scene=P14ForegroundWindowScene();
    CGRect bounds=UIScreen.mainScreen.bounds;
    self.window=scene?[[P14Window alloc] initWithWindowScene:scene]:[[P14Window alloc] initWithFrame:bounds];
    self.window.frame=bounds; self.window.windowLevel=UIWindowLevelAlert+20;
    self.window.backgroundColor=UIColor.clearColor;
    UIViewController *vc=[UIViewController new]; vc.view.backgroundColor=[UIColor colorWithWhite:0 alpha:0.52];
    self.window.rootViewController=vc; self.window.hidden=NO; [P14EmbeddedWindows() addObject:self.window];

    CGFloat w=290, h=MIN(650,bounds.size.height-36);
    UIView *card=[[UIView alloc] initWithFrame:CGRectMake((bounds.size.width-w)/2,(bounds.size.height-h)/2,w,h)];
    card.backgroundColor=[UIColor colorWithWhite:0.055 alpha:0.98]; card.layer.cornerRadius=20; card.clipsToBounds=YES;
    [vc.view addSubview:card];
    UILabel *title=[[UILabel alloc] initWithFrame:CGRectMake(16,10,205,32)];
    title.text=@"Game Studio"; title.textColor=UIColor.whiteColor; title.font=[UIFont systemFontOfSize:21 weight:UIFontWeightBold]; [card addSubview:title];
    UIButton *done=[UIButton buttonWithType:UIButtonTypeSystem]; done.frame=CGRectMake(w-58,8,48,34);
    [done setTitle:@"OK" forState:UIControlStateNormal]; [done setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [done addTarget:self action:@selector(close) forControlEvents:UIControlEventTouchUpInside]; [card addSubview:done];

    self.scroll=[[UIScrollView alloc] initWithFrame:CGRectMake(0,48,w,h-58)];
    [card addSubview:self.scroll];
    UIView *content=[[UIView alloc] initWithFrame:CGRectMake(0,0,w,1190)];
    [self.scroll addSubview:content]; self.scroll.contentSize=content.bounds.size;
    NSUserDefaults *d=NSUserDefaults.standardUserDefaults;
    CGFloat y=8;

    [self label:@"Toque responsivo · sem atraso em UIScrollView" y:y parent:content]; y+=25;
    UISwitch *touch=[UISwitch new]; touch.frame=CGRectMake(220,y,50,30); touch.on=P14TouchTuningEnabled(); [touch addTarget:self action:@selector(touchChanged:) forControlEvents:UIControlEventValueChanged]; [content addSubview:touch]; y+=40;
    [self label:@"Qualidade gráfica" y:y parent:content]; y+=26;
    UISegmentedControl *quality=[self segments:@[@"LOW",@"HIGH"] y:y parent:content action:@selector(qualityChanged:)];
    quality.selectedSegmentIndex=[d integerForKey:@"VT14.Game.Quality"]; y+=42;
    [self label:@"LOW: perfil econômico · HIGH: perfil máximo" y:y parent:content].font=[UIFont systemFontOfSize:10]; y+=28;

    [self label:@"Saturação" y:y parent:content]; y+=24;
    UISlider *sat=[self slider:0 max:300 value:[d objectForKey:@"VT14.Game.Saturation"]?[d floatForKey:@"VT14.Game.Saturation"]:100 y:y parent:content action:@selector(saturationChanged:)];
    sat.tag=101; y+=34;

    [self label:@"Performance máxima (limite solicitado: 120 Hz)" y:y parent:content]; y+=24;
    UISwitch *fps=[UISwitch new]; fps.frame=CGRectMake(220,y,50,30); fps.on=[d boolForKey:@"VT14.Game.MaxFPS"];
    [fps addTarget:self action:@selector(maxFPSChanged:) forControlEvents:UIControlEventValueChanged]; [content addSubview:fps]; y+=42;

    [self label:@"Resolução esticada" y:y parent:content]; y+=26;
    UISegmentedControl *res=[self segments:@[@"Off",@"4:3",@"16:9",@"19.5:9",@"21:9"] y:y parent:content action:@selector(resolutionChanged:)];
    res.selectedSegmentIndex=[d integerForKey:@"VT14.Game.Resolution"]; y+=42;
    [self label:@"Intensidade do esticamento" y:y parent:content]; y+=24;
    [self slider:0 max:100 value:[d floatForKey:@"VT14.Game.Stretch"] y:y parent:content action:@selector(stretchChanged:)]; y+=42;

    [self label:@"Texto na tela (máximo 200 caracteres)" y:y parent:content]; y+=26;
    self.messageField=[[UITextField alloc] initWithFrame:CGRectMake(16,y,258,38)];
    self.messageField.borderStyle=UITextBorderStyleRoundedRect; self.messageField.backgroundColor=UIColor.whiteColor;
    self.messageField.textColor=UIColor.blackColor; self.messageField.placeholder=@"Digite seu texto";
    self.messageField.text=[d stringForKey:@"VT14.Game.Text"]?:@""; self.messageField.delegate=self;
    [self.messageField addTarget:self action:@selector(textChanged:) forControlEvents:UIControlEventEditingChanged]; [content addSubview:self.messageField]; y+=46;

    [self label:@"Fonte" y:y parent:content]; y+=25;
    UISegmentedControl *font=[self segments:@[@"Bold",@"Classic",@"Comic",@"Freehand"] y:y parent:content action:@selector(fontChanged:)];
    font.selectedSegmentIndex=[d integerForKey:@"VT14.Game.Font"]; y+=38;
    UISegmentedControl *font2=[self segments:@[@"Moderna",@"Rústica",@"Serif",@"Typewriter"] y:y parent:content action:@selector(fontChanged:)];
    font2.tag=2; font2.selectedSegmentIndex=MAX(0,(NSInteger)[d integerForKey:@"VT14.Game.Font"]-4); y+=42;
    [self label:@"Estilo" y:y parent:content]; y+=25;
    UISegmentedControl *style=[self segments:@[@"Regular",@"Bold",@"Bold Italic"] y:y parent:content action:@selector(styleChanged:)];
    style.selectedSegmentIndex=[d integerForKey:@"VT14.Game.Style"]; y+=42;
    [self label:@"Tamanho" y:y parent:content]; y+=25;
    UISegmentedControl *size=[self segments:@[@"16",@"20",@"32",@"48"] y:y parent:content action:@selector(sizeChanged:)];
    size.selectedSegmentIndex=[d integerForKey:@"VT14.Game.Size"]; y+=42;
    [self label:@"Marcação" y:y parent:content]; y+=25;
    NSArray *marks=@[@"Negrito",@"Itálico",@"Tachado",@"Sublinhado"];
    for(NSInteger i=0;i<4;i++) {
        UISwitch *sw=[UISwitch new]; sw.frame=CGRectMake(218,y,52,30); sw.tag=i;
        sw.on=[d boolForKey:[NSString stringWithFormat:@"VT14.Game.Mark.%ld",(long)i]];
        [sw addTarget:self action:@selector(markChanged:) forControlEvents:UIControlEventValueChanged];
        [content addSubview:sw]; UILabel *ml=[self label:marks[i] y:y+3 parent:content]; ml.font=[UIFont systemFontOfSize:13]; y+=35;
    }
    [self label:@"Cor do texto" y:y parent:content]; y+=25;
    UISegmentedControl *color=[self segments:@[@"Sólido",@"Gradiente"] y:y parent:content action:@selector(colorModeChanged:)];
    color.selectedSegmentIndex=[d integerForKey:@"VT14.Game.ColorMode"]; y+=44;
    UIButton *show=[UIButton buttonWithType:UIButtonTypeSystem]; show.frame=CGRectMake(16,y,258,36);
    [show setTitle:@"Mostrar / atualizar texto no jogo" forState:UIControlStateNormal]; [show setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    show.backgroundColor=P14Accent(); show.layer.cornerRadius=9; [show addTarget:self action:@selector(showText) forControlEvents:UIControlEventTouchUpInside];
    [content addSubview:show]; y+=48;

    [self label:@"SoundCloud Player" y:y parent:content]; y+=27;
    self.soundField=[[UITextField alloc] initWithFrame:CGRectMake(16,y,258,38)];
    self.soundField.borderStyle=UITextBorderStyleRoundedRect; self.soundField.backgroundColor=UIColor.whiteColor;
    self.soundField.textColor=UIColor.blackColor; self.soundField.placeholder=@"Cole a URL de uma faixa ou playlist";
    self.soundField.text=[d stringForKey:@"VT14.Game.SoundURL"]?:@""; [content addSubview:self.soundField]; y+=44;
    UIButton *play=[UIButton buttonWithType:UIButtonTypeSystem]; play.frame=CGRectMake(16,y,258,36);
    [play setTitle:@"Carregar player SoundCloud" forState:UIControlStateNormal]; [play setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    play.backgroundColor=P14Accent(); play.layer.cornerRadius=9; [play addTarget:self action:@selector(loadSoundCloud) forControlEvents:UIControlEventTouchUpInside];
    [content addSubview:play]; y+=44;
    self.soundCard=[[UIView alloc] initWithFrame:CGRectMake(12,y,266,166)]; self.soundCard.backgroundColor=UIColor.whiteColor; self.soundCard.layer.cornerRadius=8;
    [content addSubview:self.soundCard];
    self.soundPlayer=[[WKWebView alloc] initWithFrame:self.soundCard.bounds]; self.soundPlayer.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
    [self.soundCard addSubview:self.soundPlayer];
    UIButton *mediaClose=[UIButton buttonWithType:UIButtonTypeSystem]; mediaClose.frame=CGRectMake(226,4,34,30); [mediaClose setTitle:@"×" forState:UIControlStateNormal]; mediaClose.titleLabel.font=[UIFont systemFontOfSize:25 weight:UIFontWeightBold]; [mediaClose setTitleColor:UIColor.blackColor forState:UIControlStateNormal]; [mediaClose addTarget:self action:@selector(closeMedia) forControlEvents:UIControlEventTouchUpInside]; [self.soundCard addSubview:mediaClose]; self.mediaCloseButton=mediaClose;
    y+=174;
    content.frame=CGRectMake(0,0,w,y+12); self.scroll.contentSize=content.bounds.size;
    [self applyTextStyle];
}
- (void)close {
    [self.window resignKeyWindow]; self.window.hidden=YES; self.window.rootViewController=nil; self.window=nil;
}
- (void)qualityChanged:(UISegmentedControl *)s {
    [NSUserDefaults.standardUserDefaults setInteger:s.selectedSegmentIndex forKey:@"VT14.Game.Quality"];
    P14ApplyRuntimeGameTuning();
    NSLog(@"[P14Menu] Perfil gráfico %@ aplicado às superfícies Metal detectadas.",s.selectedSegmentIndex==0?@"LOW (72%)":@"HIGH (100%)");
}
- (void)saturationChanged:(UISlider *)s { [NSUserDefaults.standardUserDefaults setFloat:s.value forKey:@"VT14.Game.Saturation"]; P14ApplyRuntimeGameTuning(); }
- (void)maxFPSChanged:(UISwitch *)s {
    [NSUserDefaults.standardUserDefaults setBool:s.on forKey:@"VT14.Game.MaxFPS"];
    P14ApplyRuntimeGameTuning();
    NSInteger hz=UIScreen.mainScreen.maximumFramesPerSecond;
    BOOL plistAllows=[NSBundle.mainBundle objectForInfoDictionaryKey:@"CADisableMinimumFrameDurationOnPhone"] ? [[NSBundle.mainBundle objectForInfoDictionaryKey:@"CADisableMinimumFrameDurationOnPhone"] boolValue] : NO;
    NSString *msg=s.on?(hz<120?@"Este dispositivo/tela não informa suporte a 120 Hz.":(plistAllows?@"Pedido de até 120 Hz aplicado aos CADisplayLinks detectados. O jogo e o iOS ainda controlam o FPS real.":@"Pedido de 120 Hz enviado aos CADisplayLinks. Para liberar acima de 60 Hz, o Info.plist do jogo precisa conter CADisableMinimumFrameDurationOnPhone = YES.")):@"Limite máximo desativado.";
    UIAlertController *a=[UIAlertController alertControllerWithTitle:@"Performance" message:msg preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    UIViewController *host=self.messageField.window.rootViewController;
    if(host && !host.presentedViewController) [host presentViewController:a animated:YES completion:nil];
}
- (void)resolutionChanged:(UISegmentedControl *)s { [NSUserDefaults.standardUserDefaults setInteger:s.selectedSegmentIndex forKey:@"VT14.Game.Resolution"]; P14ApplyRuntimeGameTuning(); }
- (void)stretchChanged:(UISlider *)s { [NSUserDefaults.standardUserDefaults setFloat:s.value forKey:@"VT14.Game.Stretch"]; P14ApplyRuntimeGameTuning(); }
- (void)touchChanged:(UISwitch *)s { [NSUserDefaults.standardUserDefaults setBool:s.on forKey:@"VT14.Game.TouchResponsive"]; P14ApplyRuntimeGameTuning(); }
- (void)textChanged:(UITextField *)f { if(f.text.length>200) f.text=[f.text substringToIndex:200]; [NSUserDefaults.standardUserDefaults setObject:f.text?:@"" forKey:@"VT14.Game.Text"]; }
- (BOOL)textField:(UITextField *)f shouldChangeCharactersInRange:(NSRange)r replacementString:(NSString *)s {
    return f!=self.messageField || (f.text.length-r.length+s.length)<=200;
}
- (void)fontChanged:(UISegmentedControl *)s {
    NSInteger v=s.tag==2?4+s.selectedSegmentIndex:s.selectedSegmentIndex;
    [NSUserDefaults.standardUserDefaults setInteger:v forKey:@"VT14.Game.Font"]; [self applyTextStyle];
}
- (void)styleChanged:(UISegmentedControl *)s { [NSUserDefaults.standardUserDefaults setInteger:s.selectedSegmentIndex forKey:@"VT14.Game.Style"]; [self applyTextStyle]; }
- (void)sizeChanged:(UISegmentedControl *)s { [NSUserDefaults.standardUserDefaults setInteger:s.selectedSegmentIndex forKey:@"VT14.Game.Size"]; [self applyTextStyle]; }
- (void)markChanged:(UISwitch *)s { [NSUserDefaults.standardUserDefaults setBool:s.on forKey:[NSString stringWithFormat:@"VT14.Game.Mark.%ld",(long)s.tag]]; [self applyTextStyle]; }
- (void)colorModeChanged:(UISegmentedControl *)s { [NSUserDefaults.standardUserDefaults setInteger:s.selectedSegmentIndex forKey:@"VT14.Game.ColorMode"]; [self applyTextStyle]; }
- (void)applyTextStyle {
    if(!self.gameText) return;
    NSUserDefaults *d=NSUserDefaults.standardUserDefaults;
    NSArray *names=@[@"AvenirNext-Bold",@"AvenirNext-Regular",@"MarkerFelt-Wide",@"SnellRoundhand",@"AvenirNext-Medium",@"Papyrus",@"Georgia",@"Courier"];
    NSArray *sizes=@[@16,@20,@32,@48]; CGFloat size=[sizes[MAX(0,MIN(3,[d integerForKey:@"VT14.Game.Size"]))] floatValue];
    NSString *fontName=names[MAX(0,MIN(7,[d integerForKey:@"VT14.Game.Font"]))];
    UIFont *font=[UIFont fontWithName:fontName size:size]?:[UIFont systemFontOfSize:size];
    NSInteger style=[d integerForKey:@"VT14.Game.Style"];
    if(style==1) font=[UIFont boldSystemFontOfSize:size];
    if(style==2) font=[UIFont italicSystemFontOfSize:size];
    NSMutableDictionary *attrs=[NSMutableDictionary dictionaryWithObject:font forKey:NSFontAttributeName];
    if([d boolForKey:@"VT14.Game.Mark.1"] || style==2) attrs[NSObliquenessAttributeName]=@0.22;
    if([d boolForKey:@"VT14.Game.Mark.2"]) attrs[NSStrikethroughStyleAttributeName]=@(NSUnderlineStyleSingle);
    if([d boolForKey:@"VT14.Game.Mark.3"]) attrs[NSUnderlineStyleAttributeName]=@(NSUnderlineStyleSingle);
    self.gameText.attributedText=[[NSAttributedString alloc] initWithString:[d stringForKey:@"VT14.Game.Text"]?:@"" attributes:attrs];
    [self.textGradient removeFromSuperlayer]; self.textGradient=nil;
    if([d integerForKey:@"VT14.Game.ColorMode"]==1 && self.textWindow) {
        UILabel *mask=[[UILabel alloc] initWithFrame:self.gameText.bounds];
        mask.backgroundColor=UIColor.clearColor; mask.textAlignment=self.gameText.textAlignment;
        mask.numberOfLines=self.gameText.numberOfLines; mask.attributedText=self.gameText.attributedText;
        self.textGradient=[CAGradientLayer layer];
        self.textGradient.frame=self.gameText.frame;
        self.textGradient.colors=@[(id)[UIColor colorWithRed:0.25 green:0.85 blue:1 alpha:1].CGColor,
                                   (id)[UIColor colorWithRed:0.78 green:0.35 blue:1 alpha:1].CGColor];
        self.textGradient.startPoint=CGPointMake(0,0.5); self.textGradient.endPoint=CGPointMake(1,0.5);
        self.textGradient.mask=mask.layer;
        [self.textWindow.rootViewController.view.layer addSublayer:self.textGradient];
        self.gameText.textColor=UIColor.clearColor;
    } else { self.gameText.textColor=UIColor.whiteColor; }
}
- (void)showText {
    if(!self.textWindow) {
        UIWindowScene *scene=P14ForegroundWindowScene(); CGRect b=UIScreen.mainScreen.bounds;
        self.textWindow=scene?[[P14Window alloc] initWithWindowScene:scene]:[[P14Window alloc] initWithFrame:b];
        self.textWindow.frame=b;
        self.textWindow.windowLevel=UIWindowLevelAlert+1001;
        self.textWindow.backgroundColor=UIColor.clearColor;
        self.textWindow.opaque=NO;
        self.textWindow.hidden=NO;
        UIViewController *vc=[UIViewController new]; vc.view.backgroundColor=UIColor.clearColor; vc.view.opaque=NO; self.textWindow.rootViewController=vc;
        self.gameText=[[UILabel alloc] initWithFrame:CGRectMake(12,90,b.size.width-24,80)];
        self.gameText.textAlignment=NSTextAlignmentCenter;
        self.gameText.numberOfLines=0;
        self.gameText.userInteractionEnabled=NO;
        self.gameText.backgroundColor=UIColor.clearColor;
        self.gameText.textColor=UIColor.whiteColor;
        self.gameText.adjustsFontSizeToFitWidth=YES;
        self.gameText.minimumScaleFactor=0.35;
        self.gameText.layer.zPosition=1002;
        [vc.view addSubview:self.gameText];
        UIPanGestureRecognizer *move=[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(dragText:)]; [self.gameText addGestureRecognizer:move]; self.gameText.userInteractionEnabled=YES;
        UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem]; close.frame=CGRectMake(b.size.width-64,44,52,32); close.backgroundColor=[UIColor colorWithWhite:0 alpha:0.55]; close.layer.cornerRadius=8; [close setTitle:@"Fechar" forState:UIControlStateNormal]; [close setTitleColor:UIColor.whiteColor forState:UIControlStateNormal]; [close addTarget:self action:@selector(closeText) forControlEvents:UIControlEventTouchUpInside]; [vc.view addSubview:close]; self.textCloseButton=close;
        [P14EmbeddedWindows() addObject:self.textWindow];
    }
    self.textWindow.hidden=NO;
    CGFloat savedX=[NSUserDefaults.standardUserDefaults floatForKey:@"VT14.Game.TextCenterX"], savedY=[NSUserDefaults.standardUserDefaults floatForKey:@"VT14.Game.TextCenterY"];
    if(savedX>0 && savedY>0) self.gameText.center=CGPointMake(MIN(self.textWindow.bounds.size.width-12,MAX(12,savedX)),MIN(self.textWindow.bounds.size.height-40,MAX(40,savedY)));
    [self.textWindow setNeedsLayout];
    [self.textWindow layoutIfNeeded];
    [self.textWindow.rootViewController.view bringSubviewToFront:self.gameText];
    [self applyTextStyle];
}
- (void)loadSoundCloud {
    NSString *url=[self.soundField.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if(!url.length) return;
    [NSUserDefaults.standardUserDefaults setObject:url forKey:@"VT14.Game.SoundURL"];
    NSString *escaped=[url stringByAddingPercentEncodingWithAllowedCharacters:NSCharacterSet.URLQueryAllowedCharacterSet];
    NSString *html=[NSString stringWithFormat:@"<html><meta name='viewport' content='width=device-width,initial-scale=1'><body style='margin:0;background:#fff'><iframe width='100%%' height='166' scrolling='no' frameborder='0' allow='autoplay' src='https://w.soundcloud.com/player/?url=%@&color=%%23a970ff&auto_play=false'></iframe></body></html>",escaped];
    self.soundCard.hidden=NO;
    NSURL *playerURL=[NSURL URLWithString:[NSString stringWithFormat:@"https://w.soundcloud.com/player/?url=%@&color=%%23a970ff&auto_play=false",escaped]];
    if(playerURL) [self.soundPlayer loadRequest:[NSURLRequest requestWithURL:playerURL cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:20]];
}
@end


#pragma mark - Menu

__attribute__((objc_runtime_name("VT14V1_P14Menu")))
@interface P14Menu : UIViewController

@property (nonatomic, strong) NSArray<P14Module *> *modules;
@property (nonatomic, strong) UIImageView *icon;
@property (nonatomic, strong) UIVisualEffectView *panel;
@property (nonatomic, strong) UIScrollView *panelScroll;
@property (nonatomic, strong) UILabel *toast;
@property (nonatomic, strong) UIView *languageOverlay;
@property (nonatomic, strong) UIScrollView *languageCard;
@property (nonatomic, strong) UILabel *languageTitle;
@property (nonatomic, strong) UIButton *languageButton;
- (void)showLanguagePicker;
- (void)chooseLanguage:(UIButton *)sender;
@property (nonatomic, strong) P14Window *window;

@property (nonatomic, assign) BOOL panelVisible;
@property (nonatomic, assign) BOOL isBooting;

@end

static P14Menu *gMenu;

@implementation P14Menu

#pragma mark Inicialização

+ (void)bootAttempt:(NSInteger)attempt {
    if (gMenu || attempt > 120) {
        return;
    }

    UIWindowScene *scene = P14ForegroundWindowScene();

    UIWindow *legacyWindow = UIApplication.sharedApplication.keyWindow;
    if (!scene && (!legacyWindow || UIApplication.sharedApplication.connectedScenes.count > 0)) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                      (int64_t)(0.5 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            [self bootAttempt:attempt + 1];
        });
        return;
    }

    P14Menu *menu = [P14Menu new];

    P14Window *window = scene ? [[P14Window alloc] initWithWindowScene:scene] :
        [[P14Window alloc] initWithFrame:legacyWindow.bounds];
    window.windowLevel = UIWindowLevelAlert + 1000.0;
    window.backgroundColor = UIColor.clearColor;
    window.opaque = NO;
    window.rootViewController = menu;
    window.hidden = NO;

    menu.window = window;
    gMenu = menu;

    // Dylibs que já abriram junto com o app ficam escondidos até "Ativar".
    for (P14Module *module in menu.modules) {
        if (module.file.length) { [menu startPreloadedScan]; break; }
    }

    if (![P14LanguageCodes() containsObject:[NSUserDefaults.standardUserDefaults stringForKey:P14LanguageKey] ?: @""]) {
        [menu showLanguagePicker];
    }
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
    p14TimerHost = self.view;
    vtimer.startBlock = ^{ P14VTimerStart(); };
    vtimer.stopBlock = ^{ P14VTimerStop(); };

    P14Module *autoBoost = P14MakeModule(@"AutoBoost", nil, NO, NO);
    autoBoost.startBlock = ^{ P14AutoBoostStart(); };
    autoBoost.stopBlock = ^{ P14AutoBoostStop(); };

    P14Module *stopwatch=P14MakeModule(@"Floating Stopwatch",nil,YES,NO);
    stopwatch.startBlock=^{P14StopwatchStart();};
    stopwatch.stopBlock=^{P14StopwatchStop();};
    P14Module *dpad=P14MakeModule(@"DPad",nil,NO,NO);
    dpad.startBlock=^{P14DPadStart();};
    dpad.stopBlock=^{P14DPadStop();};
    self.modules = @[liveSplit, chrono, satella, floatingClock, dsDigital, fpsCounter, pipFloat, vtimer, autoBoost, stopwatch, dpad];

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
    self.icon.layer.borderWidth = 0.5;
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
    versionTag.text = @"v1.0"; versionTag.textAlignment=NSTextAlignmentCenter;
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
    CGFloat w = P14PanelWidth;
    self.panel = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark]];
    self.panel.bounds = CGRectMake(0, 0, w, 500);
    self.panel.hidden = YES;
    self.panel.layer.cornerRadius = 20;
    self.panel.layer.cornerCurve = kCACornerCurveContinuous;
    self.panel.clipsToBounds = YES;
    UIView *body = self.panel.contentView;
    body.backgroundColor = [UIColor colorWithWhite:0.055 alpha:0.95];
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(18, 13, w-72, 27)];
    title.text = @"P14Menu v1.0";
    title.textColor=UIColor.whiteColor;
    title.font=[UIFont systemFontOfSize:22 weight:UIFontWeightBold];
    [body addSubview:title];
    self.languageButton=[UIButton buttonWithType:UIButtonTypeSystem];
    self.languageButton.frame=CGRectMake(18,41,w-72,25);
    self.languageButton.contentHorizontalAlignment=UIControlContentHorizontalAlignmentLeft;
    self.languageButton.titleLabel.font=[UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    [self.languageButton setTitle:[NSString stringWithFormat:@"%@ · %@",P14T(@"Idioma"),P14LanguageNames()[[P14LanguageCodes() indexOfObject:P14Language()]]] forState:UIControlStateNormal];
    [self.languageButton setTitleColor:P14Accent() forState:UIControlStateNormal];
    [self.languageButton addTarget:self action:@selector(showLanguagePicker) forControlEvents:UIControlEventTouchUpInside];
    [body addSubview:self.languageButton];
    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(w - 51, 13, 44, 44);
    close.accessibilityLabel = P14T(@"Fechar menu");
    close.tintColor = UIColor.whiteColor;
    [close setImage:[UIImage systemImageNamed:@"xmark"] forState:UIControlStateNormal];
    [close addTarget:self action:@selector(tapIcon) forControlEvents:UIControlEventTouchUpInside];
    [body addSubview:close];

    self.panelScroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 74, w, 426)];
    self.panelScroll.autoresizingMask = UIViewAutoresizingFlexibleHeight | UIViewAutoresizingFlexibleWidth;
    [body addSubview:self.panelScroll];
    NSDictionary *icons = @{@"LiveSplit":@"flag.fill", @"Chrono":@"timer", @"Floating Clock":@"clock", @"Floating Stopwatch":@"stopwatch.fill", @"IOSTimer":@"stopwatch", @"PiP Float":@"pip", @"VTimer":@"slider.horizontal.3", @"FPS Counter":@"waveform.path.ecg", @"AutoBoost":@"bolt", @"DPad":@"dpad.fill", @"Satella":@"arrow.up.right.square"};
    NSArray *groups = @[@[@"VTimer", @"LiveSplit", @"Chrono", @"Floating Clock", @"Floating Stopwatch", @"PiP Float", @"IOSTimer"], @[@"FPS Counter", @"DPad", @"AutoBoost", @"Satella"]];
    CGFloat y = 0;
    for (NSArray *group in groups) {
        UILabel *heading = [[UILabel alloc] initWithFrame:CGRectMake(18, y, w - 36, 24)];
        heading.text = P14T(group == groups.firstObject ? @"CRONÔMETROS" : @"FERRAMENTAS");
        heading.font = [UIFont systemFontOfSize:10 weight:UIFontWeightBold];
        heading.textColor = [UIColor colorWithWhite:0.65 alpha:1];
        [self.panelScroll addSubview:heading];
        y += 26;
        for (NSString *name in group) {
            NSUInteger index = [self.modules indexOfObjectPassingTest:^BOOL(P14Module *entry, NSUInteger i, BOOL *stop) {
                return [entry.title isEqualToString:name];
            }];
            if (index == NSNotFound) continue;
            P14Module *module = self.modules[index];
            UIButton *row = [UIButton buttonWithType:UIButtonTypeCustom];
            row.frame = CGRectMake(8, y, w - 16, P14RowHeight);
            row.tag = index;
            row.accessibilityLabel = name;
            [row addTarget:self action:@selector(tapModule:) forControlEvents:UIControlEventTouchUpInside];
            [self.panelScroll addSubview:row];
            UIImageView *symbol = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:icons[name]]];
            symbol.frame = CGRectMake(12, 14, 20, 20);
            symbol.contentMode = UIViewContentModeScaleAspectFit;
            symbol.tintColor = UIColor.whiteColor;
            [row addSubview:symbol];
            UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(45, 0, 165, P14RowHeight)];
            label.text = name;
            label.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
            label.textColor = UIColor.whiteColor;
            [row addSubview:label];
            row.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
            row.contentEdgeInsets = UIEdgeInsetsMake(0, 0, 0, 12);
            row.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
            UIView *line = [[UIView alloc] initWithFrame:CGRectMake(45, P14RowHeight-1, w-86, 0.5)];
            line.backgroundColor = [UIColor colorWithWhite:1 alpha:0.12];
            [row addSubview:line];
            module.button = row;
            y += P14RowHeight;
        }
        y += 8;
    }
    y += 8;
    y = [[P14GameStudio shared] buildInlineAtY:y parent:self.panelScroll];
    UIButton *discord = [UIButton buttonWithType:UIButtonTypeSystem];
    discord.frame = CGRectMake(8,y,w-16,40);
    [discord setTitle:@"Discord SurfVT14" forState:UIControlStateNormal];
    [discord setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [discord addTarget:self action:@selector(openDiscord) forControlEvents:UIControlEventTouchUpInside];
    [self.panelScroll addSubview:discord];
    self.panelScroll.contentSize = CGSizeMake(w,y+50);
    [self.view addSubview:self.panel];
    [self refreshButtons];
}

- (void)showLanguagePicker {
    if(self.languageOverlay) return;
    UIView *overlay=[[UIView alloc] initWithFrame:self.view.bounds];
    overlay.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
    overlay.backgroundColor=[UIColor colorWithWhite:0 alpha:0.64];
    overlay.accessibilityViewIsModal=YES;
    self.languageOverlay=overlay;
    UIScrollView *card=[[UIScrollView alloc] initWithFrame:CGRectMake(0,0,280,360)];
    card.backgroundColor=[UIColor colorWithWhite:0.075 alpha:1];
    card.layer.cornerRadius=20; card.clipsToBounds=YES;
    self.languageCard=card;
    UILabel *title=[[UILabel alloc] initWithFrame:CGRectMake(14,8,252,52)];
    title.text=P14T(@"Escolha seu idioma");
    title.textColor=UIColor.whiteColor; title.textAlignment=NSTextAlignmentCenter;
    title.font=[UIFont systemFontOfSize:19 weight:UIFontWeightBold];
    title.numberOfLines=2;
    self.languageTitle=title; [card addSubview:title];
    NSArray *names=P14LanguageNames();
    for(NSUInteger i=0;i<names.count;i++) {
        UIButton *button=[UIButton buttonWithType:UIButtonTypeSystem];
        button.tag=(NSInteger)i;
        button.frame=CGRectMake(12,64+i*46,256,40);
        button.layer.cornerRadius=9;
        button.backgroundColor=[UIColor colorWithWhite:0.15 alpha:1];
        button.titleLabel.font=[UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
        [button setTitle:names[i] forState:UIControlStateNormal];
        [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [button addTarget:self action:@selector(chooseLanguage:) forControlEvents:UIControlEventTouchUpInside];
        [card addSubview:button];
    }
    CGFloat total=348;
    if([P14LanguageCodes() containsObject:[NSUserDefaults.standardUserDefaults stringForKey:P14LanguageKey] ?: @""]) {
        UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem];
        close.frame=CGRectMake(12,348,256,38);
        [close setTitle:P14T(@"Fechar") forState:UIControlStateNormal];
        [close setTitleColor:P14Accent() forState:UIControlStateNormal];
        [close addTarget:self action:@selector(closeLanguagePicker) forControlEvents:UIControlEventTouchUpInside];
        [card addSubview:close]; total=394;
    }
    card.contentSize=CGSizeMake(280,total);
    [overlay addSubview:card]; [self.view addSubview:overlay];
    [self.view setNeedsLayout]; [self.view layoutIfNeeded];
}
- (void)closeLanguagePicker {
    [self.languageOverlay removeFromSuperview]; self.languageOverlay=nil; self.languageCard=nil; self.languageTitle=nil;
}
- (void)chooseLanguage:(UIButton *)sender {
    if(sender.tag<0 || sender.tag>=P14LanguageCodes().count) return;
    NSString *old=P14Language();
    [NSUserDefaults.standardUserDefaults setObject:P14LanguageCodes()[sender.tag] forKey:P14LanguageKey];
    [self closeLanguagePicker];
    // Translate only our own views. Never rewrite the host game's UI.
    P14RelocalizeView(self.view,old);
    for(UIWindow *window in P14EmbeddedWindows().allObjects) if(window!=self.window) P14RelocalizeView(window.rootViewController.view,old);
    [self.languageButton setTitle:[NSString stringWithFormat:@"%@ · %@",P14T(@"Idioma"),P14LanguageNames()[sender.tag]] forState:UIControlStateNormal];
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
        self.panel.bounds = CGRectMake(0,0,P14PanelWidth,MIN(74+self.panelScroll.contentSize.height,available));
        self.panel.center =
            CGPointMake(CGRectGetMidX(self.view.bounds),
                        CGRectGetMidY(self.view.bounds));
    }

    if(self.languageOverlay) {
        self.languageOverlay.frame=self.view.bounds;
        CGRect safe=UIEdgeInsetsInsetRect(self.languageOverlay.bounds,self.view.safeAreaInsets);
        CGFloat height=MAX(120,MIN(self.languageCard.contentSize.height,safe.size.height-16));
        self.languageCard.frame=CGRectMake(CGRectGetMidX(safe)-140,CGRectGetMidY(safe)-height/2,280,height);
        [self.view bringSubviewToFront:self.languageOverlay];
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
            [self showToast:P14T(@"Link inválido.") duration:2.5];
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
        NSString *state = P14T(module.linkURL.length ? @"Abrir ↗" : (module.active ? @"●  Ativo" : @"Ativar"));
        [module.button setTitle:state forState:UIControlStateNormal];
        [module.button setTitleColor:module.active ? P14Accent() : UIColor.lightGrayColor forState:UIControlStateNormal];
        module.button.accessibilityValue = state;
        module.button.enabled = !(module.onlyActivate && module.active);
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
        if ([module.title isEqualToString:@"VTimer"] && !gVTimerCard.superview) {
            [self showToast:P14T(@"VTimer precisa de uma janela ativa.") duration:2];
            return;
        }
        if ([module.title isEqualToString:@"DPad"] && !gDPadOverlay.superview) {
            [self showToast:P14T(@"DPad precisa de uma janela ativa.") duration:2]; return;
        }
        if ((module.exclusive || [module.title isEqualToString:@"DPad"] || [module.title isEqualToString:@"AutoBoost"]) && self.panelVisible) [self tapIcon];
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
        [self showToast:P14T(@"Arquivo do módulo inválido.") duration:3.0];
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
    // UIKit and diagnostics run after process startup on the main queue.
    dispatch_async(dispatch_get_main_queue(), ^{
        P14InstallRuntimeGameTuningHooks();
        NSLog(@"[P14Menu] v%@ %@ UUID %@ %@", P14BuildVersion, P14Commit, P14LoadedIdentity(), P14LoadedImages());
        [P14Menu bootAttempt:0];

        [NSNotificationCenter.defaultCenter addObserverForName:UISceneDidDisconnectNotification object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *note) {
            if (!gMenu || gMenu.window.windowScene != note.object) return;
            for (P14Module *module in gMenu.modules) if (module.active) [gMenu deactivateModule:module];
            gMenu.window.hidden = YES;
            gMenu.window.rootViewController = nil;
            gMenu.window = nil;
            gMenu = nil;
            [P14Menu bootAttempt:0];
        }];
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
            P14ApplyRuntimeGameTuning();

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
