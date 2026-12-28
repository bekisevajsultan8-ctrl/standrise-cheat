#pragma once
#include <string>
#include <vector>
#include <cmath>
#include <mutex>

namespace SR {

struct Vec2 { float x, y; };
struct Vec3 { float x, y, z; };

struct Config {
    // ESP
    bool  esp          = true;
    bool  esp_box      = true;
    bool  esp_name     = true;
    bool  esp_dist     = true;
    bool  esp_hp       = true;
    bool  esp_line     = true;
    bool  esp_team     = false;
    bool  esp_skeleton = false;
    float esp_max_dist = 300.0f;

    // FOV
    bool  draw_fov     = true;
    float fov_radius   = 120.0f;
    float fov_color[4] = {1, 1, 1, 0.65f};

    // AIM
    bool  aimbot       = true;
    bool  auto_aim     = true;
    bool  silent_aim   = false;
    float aim_smooth   = 4.0f;
    float aim_fov      = 120.0f;
    int   aim_bone     = 0;
    float aim_pred     = 0.0f;

    // TRIGGER
    bool  triggerbot   = false;
    float trig_delay   = 30.0f;

    // CHAMS
    int   chams_mode   = 0;
    float chams_rgb[3] = {1, 0, 1};

    // MENU
    bool  menu_open    = true;
};

extern Config cfg;
extern std::mutex g_mtx;

void Start();
void Tick();
void EspDraw();
void AimbotTick();
void AimbotApply();
void SilentAimTick();
void TriggerTick();
void FovDraw();
void ChamsInit();
void ChamsApply(void* player);
void MenuInit();
void MenuDraw();

bool  WorldToScreen(const Vec3& w, Vec2& s);
void* GetLocalPlayer();
std::vector<void*> GetPlayers();
Vec3  GetBonePos(void* p, int bone);
Vec3  GetPlayerPos(void* p);
Vec3  GetPlayerVelocity(void* p);
float GetPlayerHP(void* p);
bool  IsAlive(void* p);
bool  IsEnemy(void* p);
std::string GetPlayerName(void* p);
void  SetAimDelta(const Vec2& delta);
void  FireWeapon();
void* GetCamera();

} // namespace SR
