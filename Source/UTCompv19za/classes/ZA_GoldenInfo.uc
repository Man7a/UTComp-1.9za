class ZA_GoldenInfo extends ReplicationInfo;

var bool bGolden, bWarmup,bForfeitOnSpectate;
var int FragTarget, SecondsRemaining, SecondsElapsed;

replication
{
    reliable if (Role == ROLE_Authority)
        bGolden, bWarmup, bForfeitOnSpectate, FragTarget, SecondsRemaining, SecondsElapsed;
}

defaultproperties
{
    bAlwaysRelevant=True
    RemoteRole=ROLE_SimulatedProxy
    NetUpdateFrequency=4.0
}
