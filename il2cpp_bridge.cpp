#include "cheat.hpp"
#include <dlfcn.h>

namespace SR {

bool  WorldToScreen(const Vec3&, Vec2&) { return false; }
void* GetLocalPlayer()                  { return nullptr; }
std::vector<void*> GetPlayers()         { return {}; }
Vec3  GetBonePos(void*, int)            { return {0,0,0}; }
Vec3  GetPlayerPos(void*)               { return {0,0,0}; }
Vec3  GetPlayerVelocity(void*)          { return {0,0,0}; }
float GetPlayerHP(void*)                { return 100.f; }
bool  IsAlive(void*)                    { return true; }
bool  IsEnemy(void*)                    { return true; }
std::string GetPlayerName(void*)        { return "enemy"; }
void  SetAimDelta(const Vec2&)          {}
void  FireWeapon()                      {}
void* GetCamera()                       { return nullptr; }
void  ChamsInit()                       {}
void  ChamsApply(void*)                 {}

} // namespace SR
