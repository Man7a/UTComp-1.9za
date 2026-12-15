// Diabotical-inspired 2v2 Aim Arena on UT2004 DM maps.
class UTComp_AimArenaDoubles extends UTComp_ClanArena;

var bool bChangingAimTeam,bWaitingForSide;
var float RestoreDeadline;
var bool bHadRedTeam,bHadBlueTeam;
var float TeamCheckTime;
var ZA_AimLobby Lobby;
var ZA_AimTeamMemory TeamMemory;
var bool bLobbySwap,bLobbyForceStart;
var PlayerController LobbyJoinPlayer;
var int LobbyJoinTeam;
var bool bRosterSavedForTravel;
var array<PlayerController> PendingTeamRestores;

function PostBeginPlay()
{
    Super.PostBeginPlay();
    RestoreDeadline=Level.TimeSeconds+45;
    Lobby=Spawn(class'ZA_AimLobby');
}

function bool LobbyIsOpen()
{
    if(uWarmup==None)
        foreach DynamicActors(class'UTComp_Warmup',uWarmup) break;
    return !bGameEnded && uWarmup!=None && uWarmup.bInWarmup;
}

function int TeamCount(int Team)
{
    local Controller C;
    local int Count;
    for(C=Level.ControllerList; C!=None; C=C.NextController)
        if(C.bIsPlayer && C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator && C.GetTeamNum()==Team)
            Count++;
    return Count;
}

function bool HasFullTeams()
{
    return TeamCount(0)==2 && TeamCount(1)==2;
}

function int ReturningPlayers()
{
    local int Expected;
    local Controller C;
    local bool HasReturn;
    if(TeamMemory==None || !TeamMemory.bKeepTeams || Level.TimeSeconds>=RestoreDeadline || Level.NetMode==NM_Standalone) return 0;
    Expected=Min(4,TeamMemory.Roster.Length);
    if(Expected==0) return 0;
    for(C=Level.ControllerList;C!=None;C=C.NextController)
    {
        if(PlayerController(C)==None || C.bDeleteMe || C.PlayerReplicationInfo==None || C.PlayerReplicationInfo.bOnlySpectator) continue;
        Expected--;
        if(!HasReturn && TeamMemory.FindTeam(PlayerController(C).GetPlayerIDHash(),C.PlayerReplicationInfo.PlayerName)>=0)
            HasReturn=true;
    }
    // The saved roster can outlive the session. Do not hold a new group for it.
    if(!HasReturn) return 0;
    return Max(0,Expected);
}

function bool PrepareNextRound()
{
    local ZA_PlayerQueue Q;
    Q=GetPlayerQueue();
    if(Q!=None) Q.ApplySwaps();
    bWaitingForSide=Level.NetMode!=NM_Standalone && (TeamCount(0)==0 || TeamCount(1)==0);
    if(bWaitingForSide && Lobby!=None) Lobby.Timer();
    return !bWaitingForSide;
}

function bool LobbyReady()
{
    local Controller C;
    if(TeamCount(0)<1 || TeamCount(1)<1 || ReturningPlayers()>0) return false;
    if(Lobby!=None && Lobby.HasRequests()) return false;
    for(C=Level.ControllerList; C!=None; C=C.NextController)
        if(C.bIsPlayer && C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator && PlayerController(C)!=None && !uWarmup.PlayerIsReady(C))
            return false;
    return true;
}

function ResetLobbyReadiness()
{
    local Controller C;
    local UTComp_PRI U;
    if(!LobbyIsOpen()) return;
    bLobbyForceStart=false;
    if(Lobby!=None) Lobby.PruneRequests();
    uWarmup.CancelAimCountdown();
    for(C=Level.ControllerList; C!=None; C=C.NextController)
    {
        U=class'UTComp_Util'.static.GetUTCompPRIFor(C);
        if(U!=None) { U.bIsReady=false; U.ReadyRevision++; U.NetUpdateTime=Level.TimeSeconds-1; }
    }
}

function UpdateLobbyWarmup()
{
    if(uWarmup.bAdminBypassReady)
    {
        uWarmup.bAdminBypassReady=false;
        bLobbyForceStart=true;
        if(!uWarmup.bInFinalCountdown) uWarmup.BeginFinalCountdown();
    }
    if(uWarmup.bInFinalCountdown)
    {
        if(!bLobbyForceStart && !LobbyReady()) uWarmup.CancelAimCountdown();
        else uWarmup.WarmupFinalization(uWarmup.iFinalCountDown);
    }
    else
    {
        // The timer is advisory in Aim Arena. Readiness still controls the start.
        uWarmup.NoTimeLeftCheck();
        if(LobbyReady()) uWarmup.BeginFinalCountdown();
        else { uWarmup.ResetKills(); uWarmup.ResetCore(); }
    }
}

function bool SwapLobbyPlayers(Controller A,Controller B)
{
    local int TeamA,TeamB;
    local bool Success;
    if(!LobbyIsOpen() || A==B || A==None || B==None || A.PlayerReplicationInfo==None || B.PlayerReplicationInfo==None ||
        A.PlayerReplicationInfo.bOnlySpectator || B.PlayerReplicationInfo.bOnlySpectator) return false;
    TeamA=A.GetTeamNum(); TeamB=B.GetTeamNum();
    if(TeamA>1 || TeamB>1 || TeamA==TeamB) return false;
    // Complete both changes synchronously on the server. No spectator state,
    // queue promotion, ready check or round scoring occurs between them.
    bLobbySwap=true;
    bChangingAimTeam=true;
    Success=Super.ChangeTeam(A,TeamB,true);
    if(Success) Success=Super.ChangeTeam(B,TeamA,true);
    Success=Success && A.GetTeamNum()==TeamB && B.GetTeamNum()==TeamA;
    if(!Success)
    {
        if(A.GetTeamNum()!=TeamA) Super.ChangeTeam(A,TeamA,true);
        if(B.GetTeamNum()!=TeamB) Super.ChangeTeam(B,TeamB,true);
    }
    bChangingAimTeam=false;
    bLobbySwap=false;
    // Removing a bot from its old team also removes its squad. Reassign it
    // before the AI ticks again, including after a rolled-back transaction.
    if(Bot(A)!=None && A.GetTeamNum()<2) Teams[A.GetTeamNum()].SetBotOrders(Bot(A),None);
    if(Bot(B)!=None && B.GetTeamNum()<2) Teams[B.GetTeamNum()].SetBotOrders(Bot(B),None);
    if(Success)
    {
        ResetLobbyReadiness();
        if(A.Pawn!=None) A.Pawn.PlayerChangedTeam();
        if(B.Pawn!=None) B.Pawn.PlayerChangedTeam();
        Broadcast(self,A.PlayerReplicationInfo.PlayerName $ " and " $ B.PlayerReplicationInfo.PlayerName $ " swapped teams. Ready up again when happy.");
    }
    return Success;
}

function SaveTeamRoster(optional bool bForTravel)
{
    local Controller C;
    local PlayerController P;
    local string Key;
    local int I;
    if(TeamMemory==None || bRosterSavedForTravel) return;
    if(bForTravel) bRosterSavedForTravel=true;
    TeamMemory.Roster.Length=0;
    if(TeamMemory.bKeepTeams)
        for(C=Level.ControllerList; C!=None; C=C.NextController)
        {
            P=PlayerController(C);
            if(P!=None && P.PlayerReplicationInfo!=None && !P.PlayerReplicationInfo.bOnlySpectator && P.GetTeamNum()<2)
            {
                Key=P.GetPlayerIDHash();
                if(Key!="")
                {
                    I=TeamMemory.Roster.Length;
                    TeamMemory.Roster.Length=I+1;
                    TeamMemory.Roster[I].PlayerKey=Key;
                    TeamMemory.Roster[I].LastName=P.PlayerReplicationInfo.PlayerName;
                    TeamMemory.Roster[I].Team=P.GetTeamNum();
                }
            }
        }
    TeamMemory.Store();
}

function Logout(Controller Exiting)
{
    local bool WasPlaying;
    WasPlaying=Exiting.PlayerReplicationInfo!=None && !Exiting.PlayerReplicationInfo.bOnlySpectator;
    Super.Logout(Exiting);
    if(WasPlaying) ResetLobbyReadiness();
}

function ZA_PlayerQueue GetPlayerQueue()
{
    local ZA_PlayerQueue Q;
    foreach DynamicActors(class'ZA_PlayerQueue',Q) break;
    return Q;
}

function bool ShouldAutoSpectate()
{
    return NumPlayers>=MaxPlayers || bGameEnded || (GameReplicationInfo!=None && GameReplicationInfo.bMatchHasBegun && uWarmup!=None && !uWarmup.bInWarmup);
}

function bool AtCapacity(bool bSpectator)
{
    if(!bSpectator && ShouldAutoSpectate()) return Super.AtCapacity(true);
    return Super.AtCapacity(bSpectator);
}

event PostLogin(PlayerController NewPlayer)
{
    Super.PostLogin(NewPlayer);
    if(NewPlayer.PlayerReplicationInfo!=None && !NewPlayer.PlayerReplicationInfo.bOnlySpectator)
    {
        PendingTeamRestores[PendingTeamRestores.Length]=NewPlayer;
        RestoreJoiningTeams();
        ResetLobbyReadiness();
    }
    if(NewPlayer.PlayerReplicationInfo!=None && NewPlayer.PlayerReplicationInfo.bOnlySpectator)
        NewPlayer.ClientMessage("Watching this round. Open F5 > Queue / substitutions to request a slot.");
}

// The authenticated hash can arrive after Login/ChangeTeam on remote clients.
function RestoreJoiningTeams()
{
    local int I,Team;
    local Controller Other;
    local string Key;
    local PlayerController P;
    for(I=PendingTeamRestores.Length-1;I>=0;I--)
    {
        P=PendingTeamRestores[I];
        if(P==None || P.bDeleteMe || P.PlayerReplicationInfo==None || Level.TimeSeconds>RestoreDeadline) {PendingTeamRestores.Remove(I,1);continue;}
        Key=P.GetPlayerIDHash();
        if(Key=="") continue;
        Team=TeamMemory.FindTeam(Key,P.PlayerReplicationInfo.PlayerName);
        if(LobbyIsOpen() && !P.PlayerReplicationInfo.bOnlySpectator && Team>=0 && P.GetTeamNum()!=Team)
        {
            if(TeamCount(Team)>=2)
            {
                // Two reconnecting players may initially occupy one another's slots.
                for(Other=Level.ControllerList;Other!=None;Other=Other.NextController)
                    if(PlayerController(Other)!=None && Other!=P && Other.PlayerReplicationInfo!=None && Other.GetTeamNum()==Team &&
                       TeamMemory.FindTeam(PlayerController(Other).GetPlayerIDHash(),Other.PlayerReplicationInfo.PlayerName)==P.GetTeamNum())
                    {
                        SwapLobbyPlayers(P,Other);
                        break;
                    }
                if(P.GetTeamNum()!=Team) continue;
            }
            bLobbySwap=true;
            ChangeTeam(P,Team,true);
            bLobbySwap=false;
        }
        PendingTeamRestores.Remove(I,1);
    }
}

function BeginLobbyWarmup()
{
    bGameEnded=false;
    bWaitingForSide=false;
    bGameInProgress=false;
    bRosterSavedForTravel=false;
    if(Lobby!=None) {Lobby.ClearRequest();Lobby.Timer();}
    ResetLobbyReadiness();
}

function bool AllowBecomeActivePlayer(PlayerController P)
{
    local ZA_PlayerQueue Q;
    Q=GetPlayerQueue();
    if(Q!=None)
    {
        if(Q.MayJoinNow(P)) return true;
        Q.RequestJoin(P);
        return false;
    }
    return Super.AllowBecomeActivePlayer(P);
}

function bool BecomeSpectator(PlayerController P)
{
    local ZA_PlayerQueue Q;
    local bool Accepted;
    Q=GetPlayerQueue();
    if(Q!=None && Q.bPromoting && P.PlayerReplicationInfo!=None && !P.PlayerReplicationInfo.bOnlySpectator)
    {
        if(P.PlayerReplicationInfo.Team!=None)
            P.PlayerReplicationInfo.Team.RemoveFromTeam(P);
        P.PlayerReplicationInfo.bOnlySpectator=true;
        NumSpectators++;
        NumPlayers=Max(0,NumPlayers-1);
        return true;
    }
    Accepted=Super.BecomeSpectator(P);
    if(Accepted) ResetLobbyReadiness();
    return Accepted;
}

event InitGame(string Options, out string Error)
{
    Super.InitGame(Options,Error);
    TeamMemory=new class'ZA_AimTeamMemory';
    MaxPlayers=4;
    MinPlayers=Min(4,MinPlayers);
    GoalScore=Max(1,GoalScore);
    FriendlyFireScale=0;
    bBalanceTeams=false;
    bPlayersBalanceTeams=false;
}

function StartMatch()
{
    local Controller C;
    local ZA_PlayerQueue Q;
    bGameInProgress=false;
    Q=GetPlayerQueue();
    if(Q!=None && (uWarmup==None || !uWarmup.bWaitingOnRestart)) Q.ApplySwaps();
    for(C=Level.ControllerList; C!=None; C=C.NextController)
        if(C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator)
        {
            C.PlayerReplicationInfo.NumLives=0;
            C.PlayerReplicationInfo.bOutOfLives=false;
        }
    Super.StartMatch();
    bHadRedTeam=false;
    bHadBlueTeam=false;
    CheckAimTeams();
}

function Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);
    TeamCheckTime+=DeltaTime;
    if(TeamCheckTime>=0.25)
    {
        TeamCheckTime=0;
        CheckAimTeams();
    }
}

function CheckAimTeams()
{
    local Controller C;
    local bool RedAlive,BlueAlive;
    if(!bGameInProgress || uWarmup==None || uWarmup.bInWarmup || uWarmup.bWaitingOnRestart || bGameEnded)
        return;
    for(C=Level.ControllerList; C!=None; C=C.NextController)
        if(C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator && !C.PlayerReplicationInfo.bOutOfLives)
        {
            if(C.GetTeamNum()==0) RedAlive=true;
            if(C.GetTeamNum()==1) BlueAlive=true;
        }
    bHadRedTeam=bHadRedTeam || RedAlive;
    bHadBlueTeam=bHadBlueTeam || BlueAlive;
    if(bHadRedTeam && bHadBlueTeam)
    {
        if(!RedAlive && BlueAlive) EndRound(1,None);
        else if(!BlueAlive && RedAlive) EndRound(0,None);
    }
}

function SitOut(Controller Other)
{
    if(Other==None || Other.PlayerReplicationInfo==None)
        return;
    Other.PlayerReplicationInfo.bOutOfLives=(Other.PlayerReplicationInfo.NumLives>=2);
    Other.PlayerReplicationInfo.NetUpdateTime=Level.TimeSeconds-1;
}

function CheckEndRound(Controller Killer, Controller Other)
{
    if(Other==None || Other.PlayerReplicationInfo==None || !Other.PlayerReplicationInfo.bOutOfLives)
        return;
    Super.CheckEndRound(Killer,Other);
}

function ScoreKill(Controller Killer, Controller Other)
{
    local int LivesUsed;
    if(bChangingAimTeam || !bGameInProgress || Other==None || Other.PlayerReplicationInfo==None || uWarmup==None || uWarmup.bInWarmup || uWarmup.bWaitingOnRestart)
        return;
    LivesUsed=Other.PlayerReplicationInfo.NumLives;
    TeamGameScoreKill(Killer,Other);
    Other.PlayerReplicationInfo.NumLives=LivesUsed+1;
    SitOut(Other);
    CheckEndRound(Killer,Other);
}

state MatchInProgress
{
    function Timer()
    {
        Super.Timer();
        if(uWarmup!=None && !uWarmup.bInWarmup && !uWarmup.bWaitingOnRestart)
        {
            GameReplicationInfo.RemainingTime=Max(0,RemainingTime);
            if(RemainingTime % 60 == 0)
                GameReplicationInfo.RemainingMinute=Max(0,RemainingTime);
        }
    }
}

function int ReduceDamage(int Damage, Pawn Injured, Pawn InstigatedBy, vector HitLocation, out vector Momentum, class<DamageType> DamageType)
{
    // Rocket/shield jumps keep their impulse while doing no self damage.
    if(Injured!=None && InstigatedBy==Injured)
        return 0;
    return Super.ReduceDamage(Damage,Injured,InstigatedBy,HitLocation,Momentum,DamageType);
}

function AddGameSpecificInventory(Pawn P)
{
    Super.AddGameSpecificInventory(P);
    P.HealthMax=200;
    P.SuperHealthMax=200;
    P.Health=200;
    P.ShieldStrength=100;
}

function bool ChangeTeam(Controller Other, int NewTeam, bool bNewTeam)
{
    local Controller C;
    local int Count,OldTeam,RememberedTeam;
    local bool Changed, ActiveSwitch;
    if(Other==None || Other.PlayerReplicationInfo==None)
        return false;
    OldTeam=Other.GetTeamNum();
    if(Other==LobbyJoinPlayer)
        NewTeam=LobbyJoinTeam;
    else if(OldTeam>1 && TeamMemory!=None && PlayerController(Other)!=None && Level.TimeSeconds<RestoreDeadline)
    {
        RememberedTeam=TeamMemory.FindTeam(PlayerController(Other).GetPlayerIDHash(),Other.PlayerReplicationInfo.PlayerName);
        if(RememberedTeam>=0 && TeamCount(RememberedTeam)<2) NewTeam=RememberedTeam;
    }
    if(NewTeam>1 || NewTeam<0)
        NewTeam=PickTeam(255,Other);
    if(NewTeam==OldTeam)
        return true;
    // A newly joining player may have a stale team URL from a previous match.
    if(OldTeam>1 && TeamCount(NewTeam)>=2) NewTeam=PickTeam(255,Other);
    for(C=Level.ControllerList; C!=None; C=C.NextController)
        if(C!=Other && C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator && C.GetTeamNum()==NewTeam)
            Count++;
    if(Count>=2)
    {
        if(PlayerController(Other)!=None)
            PlayerController(Other).ClientMessage("Team full. Open F5 > Match lobby to request a swap before the match.");
        return false;
    }
    ActiveSwitch=bGameInProgress && uWarmup!=None && !uWarmup.bInWarmup;
    bChangingAimTeam=true;
    Changed=Super.ChangeTeam(Other,NewTeam,bNewTeam);
    if(Changed && ActiveSwitch)
    {
        Other.PlayerReplicationInfo.NumLives=2;
        Other.PlayerReplicationInfo.bOutOfLives=true;
        if(Other.Pawn!=None)
            Other.Pawn.Died(None,class'Suicided',Other.Pawn.Location);
        if(PlayerController(Other)!=None)
            PlayerController(Other).ClientMessage("Team changed. You rejoin with two lives next round.");
    }
    bChangingAimTeam=false;
    if(Changed && !bLobbySwap) ResetLobbyReadiness();
    return Changed;
}

function SetEndGameFocus(PlayerReplicationInfo Winner)
{
    local Controller C,Next;
    local PlayerController P;
    if(Winner!=None && Controller(Winner.Owner)!=None)
        EndGameFocus=Controller(Winner.Owner).Pawn;
    if(EndGameFocus!=None) EndGameFocus.bAlwaysRelevant=true;
    // Capture the next controller before end-game callbacks can remove one.
    for(C=Level.ControllerList; C!=None; C=Next)
    {
        Next=C.NextController;
        P=PlayerController(C);
        if(P!=None && P.PlayerReplicationInfo!=None)
        {
            if(!P.PlayerReplicationInfo.bOnlySpectator)
                PlayWinMessage(P,P.PlayerReplicationInfo.Team==GameReplicationInfo.Winner);
            P.ClientSetBehindView(true);
            if(EndGameFocus!=None)
            {
                P.ClientSetViewTarget(EndGameFocus);
                P.SetViewTarget(EndGameFocus);
            }
            P.ClientGameEnded();
        }
        C.GameHasEnded();
    }
}

defaultproperties
{
    GameName="2v2 Aim Arena"
    Description="Two players per team, two lives each per round, all standard weapons, 200 health and 100 shield. No self damage. First team to four round wins by default."
    Acronym="AA2"
    MapPrefix="DM"
    MaxPlayers=4
    MaxSpectators=16
    MinPlayers=0
    GoalScore=4
    TimeLimit=2
    RoundHealth=200
    MaxHealth=200
    RoundArmor=100
    MaxArmor=100
    FriendlyFireScale=0
    bForceRespawn=True
}
