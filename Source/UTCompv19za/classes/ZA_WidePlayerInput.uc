// FOV / weapon-view adaptation based on foxWSFix by Alex Strout (MIT).
// See LICENSE-foxWSFix.txt. HUD replacement and menu hooks are not used here.
class ZA_WidePlayerInput extends PlayerInput within PlayerController config(User) transient;

var float CachedAspect, CachedDesiredFOV, CachedBaseFOV, CachedTurretFOV;
var Weapon CachedWeapon;
var class<Weapon> CachedWeaponClass;
var vector SavedView, SavedEffect, SavedSmallView, SavedSmallEffect;

function float HorPlus(float F)
{
    return FClamp(114.591559 * ATan(Tan(F*0.00872664626)*CachedAspect/1.33333333,1),1,170);
}

exec function SetFOV(float F)
{
    class'ZA_DisplaySettings'.default.BaseFOV=FClamp(F,1,170);
    class'ZA_DisplaySettings'.static.StaticSaveConfig();
    CachedBaseFOV=-1;
}

function RestoreWeapon()
{
    if(CachedWeaponClass!=None)
    {
        CachedWeaponClass.default.PlayerViewOffset=SavedView;
        CachedWeaponClass.default.EffectOffset=SavedEffect;
        CachedWeaponClass.default.SmallViewOffset=SavedSmallView;
        CachedWeaponClass.default.SmallEffectOffset=SavedSmallEffect;
    }
    CachedWeapon=None;
    CachedWeaponClass=None;
}

function CorrectWeapon(Weapon W)
{
    local float Scale;
    RestoreWeapon();
    CachedWeapon=W;
    CachedWeaponClass=W.Class;
    SavedView=W.default.PlayerViewOffset;
    SavedEffect=W.default.EffectOffset;
    SavedSmallView=W.default.SmallViewOffset;
    SavedSmallEffect=W.default.SmallEffectOffset;
    W.DisplayFOV=HorPlus(W.default.DisplayFOV);
    Scale=W.DisplayFOV/FMax(1,W.default.DisplayFOV);
    W.default.PlayerViewOffset=SavedView*Scale;
    W.default.EffectOffset=SavedEffect*Scale;
    W.default.SmallViewOffset=SavedSmallView*Scale;
    W.default.SmallEffectOffset=SavedSmallEffect*Scale;
    if(W.bUseOldWeaponMesh)
    {
        W.OldPlayerViewOffset=W.default.OldPlayerViewOffset*Scale;
        W.OldSmallViewOffset=W.default.OldSmallViewOffset*Scale;
        W.bInitOldMesh=true;
    }
}

event PlayerInput(float DeltaTime)
{
    local float Aspect, Base;
    Super.PlayerInput(DeltaTime);
    if(myHUD==None || myHUD.ResScaleY<=0) return;
    // Newer engines can provide their own Hor+ support.
    if(int(Level.EngineVersion)>=3374 || !class'ZA_DisplaySettings'.default.bCorrectFOV)
        return;
    Aspect=1.33333333*myHUD.ResScaleX/myHUD.ResScaleY;
    Base=class'ZA_DisplaySettings'.default.BaseFOV;
    if(Base<=0)
    {
        Base=FClamp(DefaultFOV,1,170);
        class'ZA_DisplaySettings'.default.BaseFOV=Base;
        class'ZA_DisplaySettings'.static.StaticSaveConfig();
    }
    if(Abs(CachedAspect-Aspect)>0.0001 || CachedBaseFOV!=Base || Abs(DefaultFOV-HorPlus(Base))>0.01)
    {
        CachedAspect=Aspect;
        CachedBaseFOV=Base;
        DefaultFOV=HorPlus(Base);
        DesiredFOV=DefaultFOV;
        CachedDesiredFOV=DesiredFOV;
        RestoreWeapon();
    }
    if(DesiredFOV!=DefaultFOV && DesiredFOV!=CachedDesiredFOV)
    {
        if(ASTurret(Pawn)!=None)
        {
            if(ASTurret(Pawn).MinPlayerFOV!=CachedTurretFOV)
            {
                CachedTurretFOV=HorPlus(ASTurret(Pawn).default.MinPlayerFOV);
                ASTurret(Pawn).MinPlayerFOV=CachedTurretFOV;
            }
        }
        else if(ASVehicle_SpaceFighter_Human(Pawn)==None)
        {
            DesiredFOV=HorPlus(DesiredFOV);
            CachedDesiredFOV=DesiredFOV;
        }
    }
    if(Pawn==None || Pawn.Weapon==None || Level.bLevelChange)
        RestoreWeapon();
    else if(Pawn.Weapon!=CachedWeapon)
        CorrectWeapon(Pawn.Weapon);
}
