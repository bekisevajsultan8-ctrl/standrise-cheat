#import <UIKit/UIKit.h>
#include "cheat.hpp"

static UIView* g_menu = nil;
static UIButton* g_toggleBtn = nil;

static UISwitch* MakeSwitch(CGRect f, bool initial, void (^onChange)(bool)) {
    UISwitch* sw = [[UISwitch alloc] initWithFrame:f];
    sw.on = initial;
    [sw addAction:[UIAction actionWithHandler:^(__kindof UIAction* a){
        onChange(sw.isOn);
    }] forControlEvents:UIControlEventValueChanged];
    return sw;
}

static UISlider* MakeSlider(CGRect f, float mn, float mx, float val, void (^onChange)(float)) {
    UISlider* sl = [[UISlider alloc] initWithFrame:f];
    sl.minimumValue = mn; sl.maximumValue = mx; sl.value = val;
    [sl addAction:[UIAction actionWithHandler:^(__kindof UIAction* a){
        onChange(sl.value);
    }] forControlEvents:UIControlEventValueChanged];
    return sl;
}

static UILabel* MakeLabel(CGRect f, NSString* text) {
    UILabel* l = [[UILabel alloc] initWithFrame:f];
    l.text = text; l.textColor = UIColor.whiteColor; l.font = [UIFont systemFontOfSize:14];
    return l;
}

namespace SR {
    void MenuInit() {
        dispatch_async(dispatch_get_main_queue(), ^{
            UIWindow* win = UIApplication.sharedApplication.keyWindow;
            CGFloat w = 300, h = 600;
            g_menu = [[UIView alloc] initWithFrame:CGRectMake(16, 60, w, h)];
            g_menu.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.92];
            g_menu.layer.cornerRadius = 14;
            g_menu.layer.borderWidth = 1;
            g_menu.layer.borderColor = UIColor.grayColor.CGColor;

            CGFloat y = 10;
            UILabel* title = MakeLabel(CGRectMake(12, y, w-24, 24), @"KOSA • StandRise");
            title.font = [UIFont boldSystemFontOfSize:16];
            [g_menu addSubview:title]; y += 34;

            auto addSwitch = [&](NSString* name, bool init, void (^cb)(bool)) {
                [g_menu addSubview:MakeLabel(CGRectMake(12, y, 180, 24), name)];
                [g_menu addSubview:MakeSwitch(CGRectMake(w-72, y, 60, 24), init, cb)];
                y += 32;
            };
            auto addSlider = [&](NSString* name, float mn, float mx, float val, void (^cb)(float)) {
                [g_menu addSubview:MakeLabel(CGRectMake(12, y, 180, 24), name)];
                [g_menu addSubview:MakeSlider(CGRectMake(12, y+20, w-24, 20), mn, mx, val, cb)];
                y += 48;
            };

            addSwitch(@"ESP", cfg.esp, ^(bool v){ cfg.esp = v; });
            addSwitch(@"ESP Box", cfg.esp_box, ^(bool v){ cfg.esp_box = v; });
            addSwitch(@"ESP Name", cfg.esp_name, ^(bool v){ cfg.esp_name = v; });
            addSwitch(@"ESP HP", cfg.esp_hp, ^(bool v){ cfg.esp_hp = v; });
            addSwitch(@"ESP Line", cfg.esp_line, ^(bool v){ cfg.esp_line = v; });
            addSwitch(@"Draw FOV", cfg.draw_fov, ^(bool v){ cfg.draw_fov = v; });
            addSlider(@"FOV radius", 40, 400, cfg.fov_radius, ^(float v){ cfg.fov_radius = v; cfg.aim_fov = v; });
            addSwitch(@"Aimbot", cfg.aimbot, ^(bool v){ cfg.aimbot = v; });
            addSwitch(@"Auto-Aim", cfg.auto_aim, ^(bool v){ cfg.auto_aim = v; });
            addSwitch(@"Silent Aim", cfg.silent_aim, ^(bool v){ cfg.silent_aim = v; });
            addSlider(@"Aim smooth", 1, 12, cfg.aim_smooth, ^(float v){ cfg.aim_smooth = v; });
            addSwitch(@"Triggerbot", cfg.triggerbot, ^(bool v){ cfg.triggerbot = v; });
            addSlider(@"Trigger delay", 0, 200, cfg.trig_delay, ^(float v){ cfg.trig_delay = v; });

            [win addSubview:g_menu];

            g_toggleBtn = [UIButton buttonWithType:UIButtonTypeSystem];
            g_toggleBtn.frame = CGRectMake(win.bounds.size.width-56, 56, 44, 44);
            [g_toggleBtn setTitle:@"☰" forState:UIControlStateNormal];
            g_toggleBtn.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
            g_toggleBtn.layer.cornerRadius = 22;
            [g_toggleBtn addAction:[UIAction actionWithHandler:^(__kindof UIAction* a){
                cfg.menu_open = !cfg.menu_open;
                g_menu.hidden = !cfg.menu_open;
            }] forControlEvents:UIControlEventTouchUpInside];
            [win addSubview:g_toggleBtn];
        });
    }

    void MenuDraw() {}
}
