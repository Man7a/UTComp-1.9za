class ZA_AimLobby extends ReplicationInfo;

var UTComp_AimArenaDoubles Arena;
var bool bOpen,bKeepTeams;
var PlayerReplicationInfo RequestFrom[2],RequestTo[2];
var float RequestExpires[2];
var int SecondsLeft[2],RequestFromID[2],RequestToID[2];
var string RequestFromName[2],RequestToName[2],Status;
var bool bWaitingForSide;

replication
{
    reliable if(Role==ROLE_Authority)
        bOpen,bKeepTeams,bWaitingForSide,RequestFromID,RequestToID,RequestFromName,RequestToName,Status,SecondsLeft;
}

function PostBeginPlay()
{
    Super.PostBeginPlay();
    Arena=UTComp_AimArenaDoubles(Level.Game);
    SetTimer(0.25,true);
}

function bool IsHost(PlayerController P)
{
    return P!=None && P.PlayerReplicationInfo!=None &&
        (P.PlayerReplicationInfo.bAdmin || P==Level.GetLocalPlayerController());
}

function bool Active(Controller C)
{
    return C!=None && !C.bDeleteMe && C.bIsPlayer && C.PlayerReplicationInfo!=None &&
        !C.PlayerReplicationInfo.bOnlySpectator && C.GetTeamNum()<2;
}

function Controller FindPlayer(int ID)
{
    local Controller C;
    for(C=Level.ControllerList; C!=None; C=C.NextController)
        if(Active(C) && C.PlayerReplicationInfo.PlayerID==ID) return C;
    return None;
}

simulated function int RequestFor(int PlayerID)
{
    local int I;
    if(PlayerID>=0)
        for(I=0;I<2;I++)
            if(RequestFromID[I]==PlayerID || RequestToID[I]==PlayerID) return I;
    return -1;
}

function bool HasRequests()
{
    return RequestFrom[0]!=None || RequestFrom[1]!=None;
}

function ClearPair(int I)
{
    RequestFromID[I]=-1; RequestToID[I]=-1;
    RequestFromName[I]=""; RequestToName[I]="";
    RequestFrom[I]=None; RequestTo[I]=None;
    SecondsLeft[I]=0; RequestExpires[I]=0;
    NetUpdateTime=Level.TimeSeconds-1;
}

function ClearRequest()
{
    ClearPair(0);
    ClearPair(1);
}

function PruneRequests()
{
    local int I;
    for(I=0;I<2;I++)
    {
        if(RequestFromID[I]<0) continue;
        if(!bOpen || RequestFrom[I]==None || RequestTo[I]==None || Level.TimeSeconds>=RequestExpires[I] ||
           !Active(Controller(RequestFrom[I].Owner)) || !Active(Controller(RequestTo[I].Owner)) ||
           RequestFrom[I].Team==RequestTo[I].Team) ClearPair(I);
        else SecondsLeft[I]=Max(0,Ceil(RequestExpires[I]-Level.TimeSeconds));
    }
}

function Timer()
{
    if(Arena==None) return;
    Arena.RestoreJoiningTeams();
    bOpen=Arena.LobbyIsOpen();
    bKeepTeams=Arena.TeamMemory.bKeepTeams;
    bWaitingForSide=Arena.bWaitingForSide;
    PruneRequests();
    if(bWaitingForSide) Status="Waiting for an opponent. Join the queue to fill the empty team.";
    else if(!bOpen) Status="Match in progress - team setup opens in the next warmup.";
    else if(Arena.ReturningPlayers()>0) Status="Reconnecting  /  " $ Arena.ReturningPlayers() $ " remaining  /  " $ Ceil(Arena.RestoreDeadline-Level.TimeSeconds) $ "s";
    else if(Arena.uWarmup.bInFinalCountdown) Status="Starting in " $ Arena.uWarmup.iFinalCountDown $ " - changes cancel the countdown.";
    else if(Arena.TeamCount(0)==0 || Arena.TeamCount(1)==0) Status="Join both teams to play. Each side needs at least one player.";
    else Status="Choose your teams, then everyone ready up. Uneven teams are allowed.";
}

function bool HandleCommand(string Command,PlayerController P)
{
    local array<string> Parts;
    local Controller A,B;
    local int Team,I,J;
    if(Left(Caps(Command),6)!="ZAAIM ") return false;
    if(P==None || P.PlayerReplicationInfo==None || Arena==None) return true;
    Timer(); // Expire stale requests before processing another command.
    Split(Command," ",Parts);
    if(Parts.Length<2) return true;
    if(!Arena.LobbyIsOpen())
    {
        P.ClientMessage("Team setup is available before the match. Use the playing queue for round-boundary substitutions.");
        return true;
    }
    I=RequestFor(P.PlayerReplicationInfo.PlayerID);
    if(Parts[1] ~= "cancel")
    {
        if(I>=0) ClearPair(I);
        else if(IsHost(P)) ClearRequest();
    }
    else if(Parts[1] ~= "accept")
    {
        if(I>=0 && RequestTo[I]==P.PlayerReplicationInfo &&
            (Parts.Length==2 || int(Parts[2])==RequestFromID[I]))
        {
            A=Controller(RequestFrom[I].Owner);
            ClearPair(I);
            if(!Arena.SwapLobbyPlayers(A,P)) P.ClientMessage("Teams changed. Please request the swap again.");
        }
    }
    else if(Parts[1] ~= "request" && Parts.Length==3)
    {
        B=FindPlayer(int(Parts[2]));
        if(!Active(P) || !Active(B) || B.GetTeamNum()==P.GetTeamNum()) return true;
        J=RequestFor(B.PlayerReplicationInfo.PlayerID);
        if(I>=0 && RequestTo[I]==P.PlayerReplicationInfo && RequestFrom[I]==B.PlayerReplicationInfo)
        {
            ClearPair(I);
            Arena.SwapLobbyPlayers(B,P); Timer(); return true;
        }
        if((I>=0 && RequestTo[I]==P.PlayerReplicationInfo) || (J>=0 && J!=I))
        {
            P.ClientMessage("One of these players already has a swap pending.");
            return true;
        }
        if(I>=0) ClearPair(I);
        I=0;
        if(RequestFrom[0]!=None) I=1;
        if(RequestFrom[I]!=None) return true;
        if(PlayerController(B)==None) Arena.SwapLobbyPlayers(P,B);
        else
        {
            RequestFrom[I]=P.PlayerReplicationInfo;
            RequestTo[I]=B.PlayerReplicationInfo;
            RequestFromID[I]=RequestFrom[I].PlayerID; RequestToID[I]=RequestTo[I].PlayerID;
            RequestFromName[I]=RequestFrom[I].PlayerName; RequestToName[I]=RequestTo[I].PlayerName;
            RequestExpires[I]=Level.TimeSeconds+30;
            Arena.bLobbyForceStart=false;
            Arena.uWarmup.CancelAimCountdown();
            SecondsLeft[I]=30;
            PlayerController(B).ReceiveLocalizedMessage(class'ZA_SwapNotice',0,RequestFrom[I]);
            PlayerController(B).ClientMessage(P.PlayerReplicationInfo.PlayerName $ " requests a team swap. Open F5 > Match lobby to accept or decline.");
            NetUpdateTime=Level.TimeSeconds-1;
        }
    }
    else if(Parts[1] ~= "join" && Parts.Length==3)
    {
        Team=int(Parts[2]);
        if(Team<0 || Team>1 || Arena.TeamCount(Team)>=2) { P.ClientMessage("That team is full. Select an opponent and request a swap."); return true; }
        if(P.PlayerReplicationInfo.bOnlySpectator)
        {
            Arena.LobbyJoinPlayer=P;
            Arena.LobbyJoinTeam=Team;
            Arena.GetPlayerQueue().RequestJoin(P);
            Arena.LobbyJoinPlayer=None;
        }
        else P.ServerChangeTeam(Team);
    }
    else if(Parts[1] ~= "keep" && Parts.Length==3 && IsHost(P))
    {
        Arena.TeamMemory.bKeepTeams=(Parts[2]=="1");
        if(!Arena.TeamMemory.bKeepTeams) Arena.TeamMemory.Roster.Length=0;
        Arena.TeamMemory.Store();
        bKeepTeams=Arena.TeamMemory.bKeepTeams;
    }
    else if(Parts[1] ~= "force" && IsHost(P)) Arena.uWarmup.bAdminBypassReady=true;
    else if(Parts[1] ~= "swap" && Parts.Length==4 && IsHost(P))
    {
        A=FindPlayer(int(Parts[2]));
        B=FindPlayer(int(Parts[3]));
        Arena.SwapLobbyPlayers(A,B);
    }
    Timer();
    return true;
}

defaultproperties
{
    RequestFromID(0)=-1
    RequestFromID(1)=-1
    RequestToID(0)=-1
    RequestToID(1)=-1
    bAlwaysRelevant=True
    RemoteRole=ROLE_SimulatedProxy
    NetUpdateFrequency=4
    bKeepTeams=True
}
