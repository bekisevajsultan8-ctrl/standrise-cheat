#include "cheat.hpp"
#include <thread>
#include <chrono>
#include <algorithm>
#include <cstdio>

namespace SR {

Config cfg;
std::mutex g_mtx;

static Vec2 g_vp{};
static Vec2 g_target{};
static bool g_has_target = false;
static std::chrono::steady_clock::time_point g_last_trig;

void Start() {
    CGRect r = UIScreen.mainScreen.bounds;
    g_vp = { (float)r.size.width, (float)r.size.height };
    ChamsInit();
    MenuInit();
    std::thread([]{
        while (true) {
            Tick();
            std::this_thread::sleep_for(std::chrono::milliseconds(4));
        }
    }).detach();
}

void Tick() {
    std::lock_guard<std::mutex> lk(g_mtx);
    AimbotTick();
    SilentAimTick();
    TriggerTick();
}

void AimbotTick() {
    g_has_target = false;
    if (!cfg.aimbot && !cfg.auto_aim && !cfg.silent_aim && !cfg.triggerbot) return;

    auto players = GetPlayers();
    auto local   = GetLocalPlayer();
    if (!local) return;

    Vec2 center{ g_vp.x * 0.5f, g_vp.y * 0.5f };
    float best = cfg.aim_fov;
    Vec2 bestPt{};

    for (void* p : players) {
        if (!p || p == local || !IsAlive(p) || !IsEnemy(p)) continue;

        Vec3 bone = GetBonePos(p, cfg.aim_bone);
        if (cfg.aim_pred > 0.0f) {
            Vec3 vel = GetPlayerVelocity(p);
            bone.x += vel.x * cfg.aim_pred;
            bone.y += vel.y * cfg.aim_pred;
            bone.z += vel.z * cfg.aim_pred;
        }

        Vec2 sp;
        if (!WorldToScreen(bone, sp)) continue;
        float dx = sp.x - center.x, dy = sp.y - center.y;
        float d  = std::sqrt(dx*dx + dy*dy);
        if (d < best) { best = d; bestPt = sp; }
    }

    if (best < cfg.aim_fov) {
        g_target = bestPt;
        g_has_target = true;
    }
}

void AimbotApply() {
    if (!g_has_target) return;
    if (!cfg.aimbot && !cfg.auto_aim) return;
    if (cfg.silent_aim) return;

    Vec2 center{ g_vp.x * 0.5f, g_vp.y * 0.5f };
    float dx = g_target.x - center.x;
    float dy = g_target.y - center.y;
    float k  = 1.0f / std::max(cfg.aim_smooth, 1.0f);
    SetAimDelta({ dx * k, dy * k });
}

void SilentAimTick() {
    if (!cfg.silent_aim || !g_has_target) return;
}

void TriggerTick() {
    if (!cfg.triggerbot || !g_has_target) return;
    auto now = std::chrono::steady_clock::now();
    auto ms  = std::chrono::duration_cast<std::chrono::milliseconds>(now - g_last_trig).count();
    if (ms >= (long long)cfg.trig_delay) {
        FireWeapon();
        g_last_trig = now;
    }
}

void FovDraw() {}

} // namespace SR
