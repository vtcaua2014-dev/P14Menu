// Exercise the compiled simulator dylib through the menu's real UIKit controls.
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <objc/message.h>

static void Require(BOOL condition, NSString *message) {
    if (!condition) [NSException raise:@"SmokeFailure" format:@"%@", message];
}
static UIView *Find(UIView *view, NSString *name) {
    if ([NSStringFromClass(view.class) isEqual:name]) return view;
    for (UIView *child in view.subviews) {
        UIView *found = Find(child,name);
        if (found) return found;
    }
    return nil;
}
static void Press(UIButton *button) {
    Require(button && button.enabled, @"Missing or disabled button");
    [button sendActionsForControlEvents:UIControlEventTouchUpInside];
}
static void Run(UIViewController *menu) {
    UIView *languageOverlay=[menu valueForKey:@"languageOverlay"];
    Require(languageOverlay!=nil,@"First-run language picker missing");
    UIScrollView *card=[menu valueForKey:@"languageCard"];
    NSMutableArray *choices=[NSMutableArray array];
    for(UIView *v in card.subviews) if([v isKindOfClass:UIButton.class]) [choices addObject:v];
    Require(choices.count==6,@"Expected six language choices");
    Press(choices[2]);
    Require([[NSUserDefaults.standardUserDefaults stringForKey:@"VT14.Menu.Language"] isEqual:@"en"],@"Language not persisted");
    Require([menu valueForKey:@"languageOverlay"]==nil,@"Picker not dismissed");
    ((void(*)(id,SEL))objc_msgSend)(menu,NSSelectorFromString(@"showLanguagePicker"));
    card=[menu valueForKey:@"languageCard"];
    for(UIView *v in card.subviews) if([v isKindOfClass:UIButton.class] && [[(UIButton *)v titleForState:UIControlStateNormal] isEqual:@"Português"]) { Press((UIButton *)v); break; }
    Require([[NSUserDefaults.standardUserDefaults stringForKey:@"VT14.Menu.Language"] isEqual:@"pt"],@"Language switch failed");
    NSArray *modules = [menu valueForKey:@"modules"];
    Require(modules.count >= 8,@"Menu did not build");
    UIButton *(^button)(NSString *) = ^UIButton *(NSString *name) {
        for (id m in modules) if ([[m valueForKey:@"title"] isEqual:name]) return [m valueForKey:@"button"];
        return nil;
    };
    for (int cycle=0; cycle<3; cycle++) {
        Press(button(@"VTimer"));
        UIView *card = Find(menu.view,@"VT14V1_P14VTimerCard");
        Require(card.window != nil,@"VTimer missing from host");
        Require([card valueForKey:@"hourPill"]!=nil,@"VTimer hours missing");
        Press([card valueForKey:@"startPauseButton"]);
        Require([[card valueForKey:@"running"] boolValue],@"VTimer failed to start");
        Press([card valueForKey:@"startPauseButton"]);
        Press([card valueForKey:@"settingsButton"]);
        Require([[card valueForKey:@"settingsPanel"] superview] != nil,@"Missing appearance panel");
        [card setValue:@0 forKey:@"fontIndex"];
        [card setValue:@2 forKey:@"fontColorIndex"];
        Press([card valueForKey:@"resetButton"]);
        Press(button(@"VTimer"));
        Require(!card.superview && ![card valueForKey:@"link"],@"VTimer teardown failed");
    }
    Press(button(@"DPad"));
    UIView *pad=nil;
    for (UIWindow *w in menu.view.window.windowScene.windows) {
        pad=Find(w,@"VT14V1_P14DPadOverlay"); if(pad) break;
    }
    Require(pad!=nil,@"DPad overlay absent");
    [pad layoutIfNeeded];
    NSArray *arrows=[pad valueForKey:@"arrows"];
    Require(arrows.count==4,@"DPad missing directions");
    Require([pad valueForKey:@"moveButton"]!=nil && [pad valueForKey:@"resizeButton"]!=nil,@"DPad handles missing");
    UIButton *up=arrows[0],*down=arrows[1],*left=arrows[2],*right=arrows[3];
    Require(up.center.y<down.center.y && left.center.x<right.center.x,@"DPad geometry wrong");
    Require(![pad pointInside:CGPointMake(pad.bounds.size.width/2,pad.bounds.size.height/2) withEvent:nil],@"DPad center intercepts touches");
    Require(pad.multipleTouchEnabled && !up.exclusiveTouch && !left.exclusiveTouch,@"DPad blocks simultaneous fingers");
    NSArray *sessions=[pad valueForKey:@"dragSessions"];
    Require(sessions.count==4 && sessions[0]!=sessions[2],@"DPad shared drag sessions");
    [up sendActionsForControlEvents:UIControlEventTouchDown];
    [left sendActionsForControlEvents:UIControlEventTouchDown];
    NSIndexSet *pressed=[pad valueForKey:@"pressedDirections"];
    Require(pressed.count==2 && [pressed containsIndex:0] && [pressed containsIndex:2],@"DPad did not retain both directions");
    // Simulator validates layout, simultaneous button state and lifecycle; private input transport needs a real device.
    Press(button(@"DPad"));
    Require(!pad.superview,@"DPad teardown failed");
    for (NSString *name in @[@"Chrono",@"Floating Clock",@"Floating Stopwatch",@"PiP Float",@"IOSTimer",@"FPS Counter",@"LiveSplit"]) {
        Press(button(name));
        Require([button(name).accessibilityValue containsString:@"Ativo"],name);
        if ([name isEqual:@"Floating Stopwatch"]) {
            UIView *v=Find(menu.view,@"VT14V1_P14FloatingStopwatch");
            Require(v!=nil,@"Floating Stopwatch missing");
            ((void(*)(id,SEL))objc_msgSend)(v,NSSelectorFromString(@"tap"));
            Require([[v valueForKey:@"running"] boolValue],@"Stopwatch failed to start");
            ((void(*)(id,SEL))objc_msgSend)(v,NSSelectorFromString(@"tap"));
            Require(![[v valueForKey:@"running"] boolValue] && [[v valueForKey:@"accumulated"] doubleValue]==0,@"Stopwatch double tap reset failed");
        }
        if ([name isEqual:@"LiveSplit"]) {
            UIView *live = nil;
            for (UIWindow *w in menu.view.window.windowScene.windows) {
                live = Find(w,@"VT14V1_P14LiveView"); if (live) break;
            }
            Require(live != nil,@"LiveSplit absent");
            Require(live.bounds.size.width<=160 && live.bounds.size.height<=44,@"LiveSplit is not compact");
            for (UIView *v in live.subviews) Require(![v isKindOfClass:UIButton.class],@"Unexpected LiveSplit controls");
            ((void(*)(id,SEL))objc_msgSend)(live,NSSelectorFromString(@"toggleRun"));
            Require([[live valueForKey:@"state"] integerValue]==1,@"LiveSplit failed to start");
            Press(button(@"AutoBoost"));
            Require([button(@"AutoBoost").accessibilityValue containsString:@"Ativo"] && [button(@"LiveSplit").accessibilityValue containsString:@"Ativo"],@"AutoBoost disabled timer");
            Require([[live valueForKey:@"state"] integerValue]==1 && [live valueForKey:@"link"]!=nil,@"AutoBoost interrupted timer");
            Press(button(@"AutoBoost"));
            ((void(*)(id,SEL))objc_msgSend)(live,NSSelectorFromString(@"toggleRun"));
            Require([[live valueForKey:@"state"] integerValue]==2,@"LiveSplit failed to pause");
            ((void(*)(id,SEL))objc_msgSend)(live,NSSelectorFromString(@"resetRun"));
            Require([[live valueForKey:@"state"] integerValue]==0,@"LiveSplit failed to reset");
            ((void(*)(id,SEL))objc_msgSend)(live,NSSelectorFromString(@"onTap"));
            Require([[live valueForKey:@"state"] integerValue]==1,@"LiveSplit single tap delayed");
            ((void(*)(id,SEL))objc_msgSend)(live,NSSelectorFromString(@"onTap"));
            Require([[live valueForKey:@"state"] integerValue]==0,@"LiveSplit double tap reset failed");
        }
        Press(button(name));
    }
}
@interface SmokeScene : UIResponder <UIWindowSceneDelegate>
@property(nonatomic,strong) UIWindow *window;
@end
@implementation SmokeScene
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)options {
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    self.window.rootViewController = [UIViewController new];
    [self.window makeKeyAndVisible];
    NSString *path = [NSBundle.mainBundle.bundlePath stringByAppendingPathComponent:@"Frameworks/P14Menu.dylib"];
    [NSUserDefaults.standardUserDefaults removeObjectForKey:@"VT14.Menu.Language"];
    Require(dlopen(path.fileSystemRepresentation, RTLD_NOW | RTLD_LOCAL)!=NULL,@"Cannot load simulator dylib");
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,2*NSEC_PER_SEC),dispatch_get_main_queue(),^{
        NSString *result = @"PASS";
        @try {
            UIViewController *menu = nil;
            for (UIWindow *w in self.window.windowScene.windows)
                if ([NSStringFromClass(w.rootViewController.class) isEqual:@"VT14V1_P14Menu"]) menu = w.rootViewController;
            Require(menu != nil,@"Menu missing");
            Run(menu);
        } @catch (NSException *e) { result = e.description; }
        NSString *file = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/result.txt"];
        [result writeToFile:file atomically:YES encoding:NSUTF8StringEncoding error:nil];
    });
}
@end
@interface SmokeDelegate : UIResponder <UIApplicationDelegate>
@end
@implementation SmokeDelegate
- (UISceneConfiguration *)application:(UIApplication *)app configurationForConnectingSceneSession:(UISceneSession *)session options:(UISceneConnectionOptions *)options {
    UISceneConfiguration *config = [[UISceneConfiguration alloc] initWithName:@"Smoke" sessionRole:session.role];
    config.delegateClass = SmokeScene.class;
    return config;
}
@end
int main(int argc, char **argv) {
    @autoreleasepool { return UIApplicationMain(argc,argv,nil,NSStringFromClass(SmokeDelegate.class)); }
}
