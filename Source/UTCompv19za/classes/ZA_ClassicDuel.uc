class ZA_ClassicDuel extends xDeathMatch;

// True once two players have fought on a server since the last warmup.
var bool bDuelLive;
// The victory screen still needs the player who left; spectating clears their score.
var string QuitterName, QuitterModel;
var int QuitterScore;

event InitGame(string Options,out string Error)
{
    Super.InitGame(Options,Error);
    MaxPlayers=2;
    MinPlayers=Min(2,MinPlayers);
    AddMutator("UTCompv19za.MutUTComp");
}
function ZA_PlayerQueue GetPlayerQueue()
{
    local ZA_PlayerQueue Q;
    foreach DynamicActors(class'ZA_PlayerQueue',Q) break;
    return Q;
}

function bool ShouldAutoSpectate()
{
    local ZA_PlayerQueue Q;
    Q=GetPlayerQueue();
    return bGameEnded || (Q!=None && Q.TravelPlayers.Length>0) || NumPlayers>=MaxPlayers || (Q!=None && Q.PlayingCount()>=MaxPlayers) || (GameReplicationInfo!=None && GameReplicationInfo.bMatchHasBegun && !InWarmup());
}

function bool AtCapacity(bool bSpectator)
{
    local ZA_PlayerQueue Q;
    Q=GetPlayerQueue();
    // Reserved players connect as spectators until PostLogin confirms their seat.
    if(Level.NetMode!=NM_Standalone && Q!=None && Q.TravelPlayers.Length>0)
        return NumSpectators >= MaxSpectators + Q.TravelPlayers.Length;
    if(!bSpectator && ShouldAutoSpectate())
        return Super.AtCapacity(true);
    return Super.AtCapacity(bSpectator);
}

event PostLogin(PlayerController NewPlayer)
{
    local ZA_PlayerQueue Q;
    Super.PostLogin(NewPlayer);
    Q=GetPlayerQueue();
    if(Q!=None) Q.OnDuelLogin(NewPlayer);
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
    local bool Accepted, WasActive;

    Q=GetPlayerQueue();
    WasActive=P!=None && P.PlayerReplicationInfo!=None && !P.PlayerReplicationInfo.bOnlySpectator;

    if(Q!=None && Q.bPromoting && WasActive)
    {
        P.PlayerReplicationInfo.bOnlySpectator=true;
        NumSpectators++;
        NumPlayers=Max(0,NumPlayers-1);
        return true;
    }
    RememberQuitter(P);
    Accepted=Super.BecomeSpectator(P);
    if(Accepted && WasActive && Q!=None && Q.WaitingPlayers.Length>0)
        Q.bRetryVacancy=true;
    return Accepted;
}

function bool LiveDuel()
{
    return bDuelLive && !bGameEnded && !InWarmup();
}

function RememberQuitter(Controller C)
{
    if(!LiveDuel() || C==None || C.PlayerReplicationInfo==None || C.PlayerReplicationInfo.bOnlySpectator) return;
    QuitterName=C.PlayerReplicationInfo.PlayerName;
    QuitterModel=C.PlayerReplicationInfo.CharacterName;
    QuitterScore=int(C.PlayerReplicationInfo.Score);
}

function EndGame(PlayerReplicationInfo Winner, string Reason)
{
    // The stock tie check still counts the player who just left. LastMan skips it,
    // so a forfeit at level scores ends the duel too.
    if(Reason ~= "Forfeit") Reason="LastMan";
    Super.EndGame(Winner,Reason);
}

// Called when a live duel is short of players and somebody is waiting to play.
function EndShortDuel()
{
    local Controller C;
    for(C=Level.ControllerList;C!=None;C=C.NextController)
        if(C.bIsPlayer && !C.bDeleteMe && C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator)
        {
            EndGame(C.PlayerReplicationInfo,"Forfeit");
            return;
        }
    RestartGame();
}

function QueueSpectator(PlayerController P)
{
    local ZA_PlayerQueue Q;
    Q=GetPlayerQueue();
    if(Q==None || Q.bPromoting) return;
    // A voluntary warmup spectator cannot fill their own vacancy. With a
    // challenger already waiting, keep the outgoing player next in line.
    Q.SyncStatus();
    if(InWarmup() && Q.WaitingPlayers.Length==0)
    {
        Q.Cancel(P);
        return;
    }
    Q.Enqueue(P);
    Q.SyncStatus();
    Q.TellQueuePosition(P);
}

// UT2004 enters MatchInProgress while UTComp is still warming up.
function PlayStartupMessage()
{
    if(!InWarmup()) Super.PlayStartupMessage();
}

function StartMatch()
{
    local ZA_PlayerQueue Q;
    Q=GetPlayerQueue();
    if(Q!=None) Q.bFinishedDuel=false;
    bDuelLive=false;
    QuitterName="";
    Super.StartMatch();
}

function Logout(Controller Exiting)
{
    local ZA_PlayerQueue Q;
    Q=GetPlayerQueue();
    if(Q!=None && Exiting.PlayerReplicationInfo!=None && !Exiting.PlayerReplicationInfo.bOnlySpectator)
        Q.bRetryVacancy=true;
    RememberQuitter(Exiting);
    Super.Logout(Exiting);
}

function RestartGame()
{
    local ZA_PlayerQueue Q;
    Q=GetPlayerQueue();
    if(Q!=None && bGameEnded) Q.FinishDuel(PlayerReplicationInfo(GameReplicationInfo.Winner));
    Super.RestartGame();
}

function bool InWarmup()
{
    local UTComp_Warmup W;
    foreach DynamicActors(class'UTComp_Warmup', W)
        if (W.bInWarmup || W.bWaitingOnRestart)
            return true;
    return false;
}

defaultproperties
{
    GameName="1v1 Duel"
    MaxPlayers=2
    MaxSpectators=16
}
