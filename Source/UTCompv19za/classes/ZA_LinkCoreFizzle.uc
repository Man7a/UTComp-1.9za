class ZA_LinkCoreFizzle extends Effects;

simulated function PostNetBeginPlay()
{
    Super.PostNetBeginPlay();
    if (Level.NetMode != NM_DedicatedServer && EffectIsRelevant(Location, false))
    {
        Spawn(class'LinkProjSparks',,, Location, Rotation);
        Spawn(class'ZA_LinkCoreFlash',,, Location);
    }
}

defaultproperties
{
    bAlwaysRelevant=True
    bHidden=True
    bNetInitialRotation=True
    bNetTemporary=True
    LifeSpan=1.0
    RemoteRole=ROLE_SimulatedProxy
}
