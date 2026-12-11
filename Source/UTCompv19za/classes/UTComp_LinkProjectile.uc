class UTComp_LinkProjectile extends LinkProjectile;

var bool bInterceptShockCores;

simulated function PostBeginPlay()
{
    local MutUTComp M;

    Super.PostBeginPlay();
    if (Level.NetMode == NM_Client)
        return;

    foreach DynamicActors(class'MutUTComp', M)
    {
        bInterceptShockCores = M.bUseAirborneBalance;
        break;
    }
}

simulated function Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);
    if (Level.NetMode != NM_Client && bInterceptShockCores && Physics == PHYS_Projectile)
        SweepShockCores(Location, Location + Velocity * DeltaTime, DeltaTime);
}

function SweepShockCores(vector Start, vector End, float DeltaTime)
{
    local ShockProjectile Core;
    local vector CoreTravel, CoreStart, RelativeStart, RelativeEnd, RelativeTravel;
    local vector ExtraExtent, HitLocation, HitNormal, BoltPoint, CorePoint;
    local float Fraction, TravelSquared;

    if (!bInterceptShockCores || Start == End)
        return;

    foreach DynamicActors(class'ShockProjectile', Core)
    {
        if (Core.bDeleteMe || !Core.bProjTarget || !Core.bCollideActors || !IsEnemyCore(Core))
            continue;

        CoreTravel = Core.Velocity * DeltaTime;
        CoreStart = Core.Location;
        // Align the two sweeps when the core has already moved this frame.
        if (Core.bTicked == bTicked)
            CoreStart -= CoreTravel;
        RelativeStart = Start + Core.Location - CoreStart;
        RelativeEnd = End + Core.Location - (CoreStart + CoreTravel);

        // Link bolts have zero native extent. Double the combined interception
        // radius by padding only this trace against the core's own cylinder.
        ExtraExtent.X = Core.CollisionRadius + 2.0 * CollisionRadius;
        ExtraExtent.Y = ExtraExtent.X;
        ExtraExtent.Z = Core.CollisionHeight + 2.0 * CollisionHeight;
        if (Core.TraceThisActor(HitLocation, HitNormal, RelativeEnd, RelativeStart, ExtraExtent))
            continue;

        RelativeTravel = RelativeEnd - RelativeStart;
        TravelSquared = RelativeTravel dot RelativeTravel;
        Fraction = 0;
        if (TravelSquared > 0)
            Fraction = FClamp(((HitLocation - RelativeStart) dot RelativeTravel) / TravelSquared, 0, 1);
        BoltPoint = Start + (End - Start) * Fraction;
        CorePoint = CoreStart + CoreTravel * Fraction;
        if (CanReachCore(Start, BoltPoint, CorePoint) && FastTrace(CorePoint, Core.Location))
            FizzleCore(Core, CorePoint);
    }
}

function bool CanReachCore(vector Start, vector BoltPoint, vector CorePoint)
{
    local Actor Obstacle;
    local vector HitLocation, HitNormal;

    if (!FastTrace(CorePoint, BoltPoint) || !FastTrace(BoltPoint, Start))
        return false;

    if (Start != BoltPoint)
    {
        foreach TraceActors(class'Actor', Obstacle, HitLocation, HitNormal, BoltPoint, Start, GetCollisionExtent())
        {
            if (Obstacle != self && Obstacle != Instigator && Obstacle != Owner
                && (Obstacle.bProjTarget || Obstacle.bBlockActors)
                && (ShockProjectile(Obstacle) == None || !IsEnemyCore(ShockProjectile(Obstacle))))
                return false;
        }
    }
    return true;
}

simulated function ProcessTouch(Actor Other, vector HitLocation)
{
    local ShockProjectile Core;
    local UTComp_ServerReplicationInfo Settings;
    local bool bBalanceEnabled;

    Core = ShockProjectile(Other);
    if (Core != None && !Core.bDeleteMe && Core.bProjTarget && IsEnemyCore(Core))
    {
        bBalanceEnabled = bInterceptShockCores;
        if (Level.NetMode == NM_Client)
        {
            foreach DynamicActors(class'UTComp_ServerReplicationInfo', Settings)
            {
                bBalanceEnabled = Settings.bUseAirborneBalance;
                break;
            }
        }

        if (bBalanceEnabled)
        {
            FizzleCore(Core, Core.Location);
            return;
        }
    }

    Super.ProcessTouch(Other, HitLocation);
}

simulated function FizzleCore(ShockProjectile Core, vector EffectLocation)
{
    if (Level.NetMode == NM_Client)
        return;
    Spawn(class'ZA_LinkCoreFizzle',,, EffectLocation, Rotator(-Velocity));
    Core.Destroy();
}

simulated function bool IsEnemyCore(ShockProjectile Core)
{
    if ((Instigator == None && InstigatorController == None)
        || (Core.Instigator == None && Core.InstigatorController == None)
        || (Instigator != None && Instigator == Core.Instigator))
        return false;

    if (InstigatorController != None && InstigatorController == Core.InstigatorController)
        return false;

    if (Level.GRI == None || !Level.GRI.bTeamGame)
        return true;
    if (InstigatorController != None && Core.InstigatorController != None)
        return InstigatorController.GetTeamNum() != Core.InstigatorController.GetTeamNum();
    return Instigator != None && Core.Instigator != None
        && Instigator.GetTeamNum() != Core.Instigator.GetTeamNum();
}

defaultproperties
{
    // Keep server-driven projectile lifetime updates for Enhanced Netcode.
    bNetTemporary=False
}
