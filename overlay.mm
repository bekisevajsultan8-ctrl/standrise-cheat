#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#include "cheat.hpp"
#include <string>

static UIView*      g_view = nil;
static CGContextRef g_ctx  = nullptr;

@interface SROverlay : UIView
@end
@implementation SROverlay
- (instancetype)initWithFrame:(CGRect)f {
    self = [super initWithFrame:f];
    self.backgroundColor = UIColor.clearColor;
    self.userInteractionEnabled = YES;
    self.opaque = NO;
    return self;
}
- (void)drawRect:(CGRect)r {
    g_ctx = UIGraphicsGetCurrentContext();
    if (!g_ctx) return;
    SR::EspDraw();
    SR::FovDraw();
    SR::AimbotApply();
}
@end

static inline UIColor* Col(const float c[4]) {
    return [UIColor colorWithRed:c[0] green:c[1] blue:c[2] alpha:c[3]];
}

namespace SR {
    void OverlayStart() {
        UIWindow* win = UIApplication.sharedApplication.keyWindow;
        g_view = [[SROverlay alloc] initWithFrame:win.bounds];
        [win addSubview:g_view];
        CADisplayLink* link = [CADisplayLink displayLinkWithTarget:g_view
                                                          selector:@selector(setNeedsDisplay)];
        [link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    }

    void DrawRectF(const Vec2& a, const Vec2& b, float th, const float col[4]) {
        CGContextSetStrokeColorWithColor(g_ctx, Col(col).CGColor);
        CGContextSetLineWidth(g_ctx, th);
        CGContextStrokeRect(g_ctx, CGRectMake(a.x, a.y, b.x-a.x, b.y-a.y));
    }
    void DrawLineF(const Vec2& a, const Vec2& b, float th, const float col[4]) {
        CGContextSetStrokeColorWithColor(g_ctx, Col(col).CGColor);
        CGContextSetLineWidth(g_ctx, th);
        CGContextMoveToPoint(g_ctx, a.x, a.y);
        CGContextAddLineToPoint(g_ctx, b.x, b.y);
        CGContextStrokePath(g_ctx);
    }
    void DrawCircleF(const Vec2& c, float rad, float th, const float col[4]) {
        CGContextSetStrokeColorWithColor(g_ctx, Col(col).CGColor);
        CGContextSetLineWidth(g_ctx, th);
        CGContextStrokeEllipseInRect(g_ctx, CGRectMake(c.x-rad, c.y-rad, rad*2, rad*2));
    }
    void DrawTextF(const std::string& s, const Vec2& p, float sz, const float col[4]) {
        NSDictionary* at = @{ NSFontAttributeName: [UIFont boldSystemFontOfSize:sz],
                              NSForegroundColorAttributeName: Col(col) };
        [[NSString stringWithUTF8String:s.c_str()] drawAtPoint:CGPointMake(p.x,p.y) withAttributes:at];
    }

    void EspDraw() {
        if (!g_ctx || !cfg.esp) return;
        auto players = GetPlayers();
        auto local = GetLocalPlayer();
        if (!local) return;

        const float red[4]   = {1,0.15f,0.15f,1};
        const float green[4] = {0.2f,1,0.2f,1};
        const float white[4] = {1,1,1,1};
        const float yel[4]   = {1,1,0,0.85f};
        Vec3 lpos = GetPlayerPos(local);
        Vec2 center{ g_vp.x*0.5f, g_vp.y*0.5f };

        for (void* p : players) {
            if (!p || p == local || !IsAlive(p)) continue;
            bool enemy = IsEnemy(p);
            if (!enemy && !cfg.esp_team) continue;

            Vec3 wpos = GetPlayerPos(p);
            Vec2 sp;
            if (!WorldToScreen(wpos, sp)) continue;

            float dx=wpos.x-lpos.x, dy=wpos.y-lpos.y, dz=wpos.z-lpos.z;
            float dist = std::sqrt(dx*dx+dy*dy+dz*dz);
            if (dist > cfg.esp_max_dist) continue;

            Vec3 head = GetBonePos(p, cfg.aim_bone);
            Vec3 feet = wpos; feet.y -= 1.8f;
            Vec2 sh, sf;
            if (!WorldToScreen(head, sh) || !WorldToScreen(feet, sf)) continue;

            float h = std::fabs(sf.y - sh.y);
            if (h < 4.0f) continue;
            float w = h * 0.45f;
            Vec2 top{ sh.x - w*0.5f, sh.y };
            Vec2 bot{ sh.x + w*0.5f, sf.y };
            const float* bc = enemy ? red : green;

            if (cfg.esp_box)  DrawRectF(top, bot, 1.5f, bc);
            if (cfg.esp_name) DrawTextF(GetPlayerName(p), { top.x, top.y-14 }, 12, white);
            if (cfg.esp_dist) {
                char b[32]; snprintf(b, sizeof(b), "[%.0fm]", dist);
                DrawTextF(b, { top.x, bot.y+2 }, 11, white);
            }
            if (cfg.esp_hp) {
                float hp = GetPlayerHP(p)/100.0f; hp = hp<0?0:(hp>1?1:hp);
                float fx = top.x - 5.0f, fh = bot.y - top.y, fill = fh*hp;
                CGContextSetFillColorWithColor(g_ctx, [UIColor colorWithWhite:0 alpha:0.6].CGColor);
                CGContextFillRect(g_ctx, CGRectMake(fx, top.y, 3, fh));
                CGContextSetFillColorWithColor(g_ctx, Col(green).CGColor);
                CGContextFillRect(g_ctx, CGRectMake(fx, bot.y-fill, 3, fill));
            }
            if (cfg.esp_line) DrawLineF(center, { sh.x, sf.y }, 1.0f, yel);
        }
    }

    void FovDraw() {
        if (!g_ctx || !cfg.draw_fov) return;
        Vec2 center{ g_vp.x*0.5f, g_vp.y*0.5f };
        DrawCircleF(center, cfg.fov_radius, 1.5f, cfg.fov_color);
    }
}
