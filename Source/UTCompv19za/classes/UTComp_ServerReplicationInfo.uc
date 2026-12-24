

class UTComp_ServerReplicationInfo extends ReplicationInfo;

var bool bUseAirborneBalance,bDuelQueue,bDuelLive;
var bool bEnableDodgeButton, bAllowDodgeButtonVoting;
var bool bEnableVoting;
var byte EnableBrightSkinsMode;
var bool bEnableClanSkins;
var bool bEnableTeamOverlay;
var bool bEnablePowerupsOverlay;
var bool bEnableExtraHudClock;
var byte EnableHitSoundsMode;
var bool bEnableScoreboard;
var bool bEnableWarmup;
var bool bEnableWeaponStats;
var bool bEnablePowerupStats;
var bool benableDoubleDamage;
var bool bEnableTimedOvertimeVoting;


var bool bEnableBrightskinsVoting;
var bool bEnableHitsoundsVoting;
var bool bEnableWarmupVoting;
var bool bEnableTeamOverlayVoting;
var bool bEnablePowerupsOverlayVoting;
var bool bEnableMapVoting;
var bool bEnableGametypeVoting;
var bool bEnableDoubleDamageVoting;
var byte ServerMaxPlayers;
var byte MaxPlayersClone;
var bool bEnableAdvancedVotingOptions;

var string ActiveMapCycleParts[5];
var string VotingNames[15];
var string VotingOptions[15];
var bool bEnableTimedOvertime;

var PlayerReplicationInfo LinePRI[10];
var bool bEnableEnhancedNetCode;
var bool bEnableEnhancedNetCodeVoting;
var bool bForward;
var bool bEnableForwardVoting;

var bool bShieldFix;
var bool bAllowRestartVoteEvenIfMapVotingIsTurnedOff;

var int WarmupSeconds;
var int MaxMultiDodges;
var int MinNetSpeed;
var int MaxNetSpeed;


function SetActiveMapCycle(string Cycle)
{
    local int I;
    for(I=0;I<ArrayCount(ActiveMapCycleParts);I++)
        ActiveMapCycleParts[I]=Mid(Cycle,I*180,180);
}

simulated function string NextCycleMap()
{
    local int I;
    local string Here;
    local array<string> Maps;
    Here=Left(string(Level),InStr(string(Level),"."));
    Split(GetActiveMapCycle(),",",Maps);
    for(I=0;I<Maps.Length;I++)
        if(Maps[I]~=Here) return Maps[(I+1)%Maps.Length];
    return "";
}

simulated function string GetActiveMapCycle()
{
    local int I;
    local string Cycle;
    for(I=0;I<ArrayCount(ActiveMapCycleParts);I++)
        Cycle $= ActiveMapCycleParts[I];
    return Cycle;
}

replication
{
    reliable if(Role==Role_Authority)
        WarmupSeconds,ActiveMapCycleParts,bDuelQueue,bDuelLive,bUseAirborneBalance, bEnableVoting, EnableBrightSkinsMode, EnableHitSoundsMode,
        bEnableClanSkins, bEnableTeamOverlay, bEnablePowerupsOverlay,
        bEnableWarmup, bEnableBrightskinsVoting,
        bEnableHitsoundsVoting, bEnableTeamOverlayVoting, bEnablePowerupsOverlayVoting,
        bEnableMapVoting, bEnableGametypeVoting, VotingNames,
        benableDoubleDamage, ServerMaxPlayers, bEnableTimedOvertime,
        MaxPlayersClone, bEnableAdvancedVotingOptions, VotingOptions, LinePRI, bEnableTimedOvertimeVoting,
        bEnableEnhancedNetCodeVoting,bEnableEnhancedNetCode, bEnableWarmupVoting, bForward, bEnableForwardVoting,
        bAllowRestartVoteEvenIfMapVotingIsTurnedOff, MaxMultiDodges, MinNetSpeed, MaxNetSpeed,
        bEnableDodgeButton, bAllowDodgeButtonVoting;
}

defaultproperties
{
     bEnableVoting=True
     EnableBrightSkinsMode=3
     bEnableClanSkins=True
     bEnableTeamOverlay=True
     bEnablePowerupsOverlay=True;
     EnableHitSoundsMode=1
     bEnableScoreboard=True
     bEnableWarmup=True
     bEnableWeaponStats=True
     bEnablePowerupStats=True
     bEnableBrightskinsVoting=True
     bEnableHitsoundsVoting=True
     bEnableWarmupVoting=True
     bEnableTeamOverlayVoting=True
     bEnablePowerupsOverlayVoting=True;
     bEnableMapVoting=True
     bEnableGametypeVoting=True
     bEnableDoubleDamageVoting=True
     ServerMaxPlayers=10
     bEnableTimedOvertimeVoting=True
     bEnableTimedOvertime=False
}

