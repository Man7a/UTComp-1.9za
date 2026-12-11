class ZA_AimLobby extends ReplicationInfo;

var UTComp_AimArenaDoubles Arena;
var bool bOpen,bKeepTeams;
var PlayerReplicationInfo RequestFrom,RequestTo;
var float RequestExpires;
var int SecondsLeft;
var string Status;
var int RequestFromID,RequestToID;
var string RequestFromName,RequestToName;

replication
{
    reliable if(Role==ROLE_Authority)
        bOpen,bKeepTeams,RequestFromID,RequestToID,RequestFromName,RequestToName,Status,SecondsLeft;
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

function ClearRequest()
{
    RequestFromID=-1; RequestToID=-1;
    RequestFromName="";RequestToName="";
    RequestFrom=None;
    RequestTo=None;
    SecondsLeft=0;
    RequestExpires=0;
    NetUpdateTime=Level.TimeSeconds-1;
}

function Timer()
{
    if(Arena==None) return;
    Arena.RestoreJoiningTeams();
    bOpen=Arena.LobbyIsOpen();
    bKeepTeams=Arena.TeamMemory.bKeepTeams;
    if(RequestFrom!=None && (!bOpen || RequestTo==None || Level.TimeSeconds>=RequestExpires ||
        !Active(Controller(RequestFrom.Owner)) || !Active(Controller(RequestTo.Owner)) || RequestFrom.Team==RequestTo.Team))
        ClearRequest();
    if(RequestFromID>=0 && RequestFrom==None) ClearRequest();
    if(RequestFrom!=None) SecondsLeft=Max(0,Ceil(RequestExpires-Level.TimeSeconds));
    if(!bOpen) Status="Match in progress - team setup opens in the next warmup.";
    else if(Arena.uWarmup.bInFinalCountdown) Status="Starting in " $ Arena.uWarmup.iFinalCountDown $ " - changes cancel the countdown.";
    else if(Arena.TeamCount(0)==0 || Arena.TeamCount(1)==0) Status="Join both teams to play. Each side needs at least one player.";
    else Status="Choose your teams, then everyone ready up. Uneven teams are allowed.";
}

function bool HandleCommand(string Command,PlayerController P)
{
    local array<string> Parts;
    local Controller A,B;
    local int Team;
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
    if(Parts[1] ~= "cancel")
    {
        if(RequestFrom==P.PlayerReplicationInfo || RequestTo==P.PlayerReplicationInfo || IsHost(P)) ClearRequest();
    }
    else if(Parts[1] ~= "accept")
    {
        if(RequestTo==P.PlayerReplicationInfo && RequestFrom!=None && Level.TimeSeconds<RequestExpires)
        {
            Arena.SwapLobbyPlayers(Controller(RequestFrom.Owner),P);
            ClearRequest();
        }
    }
    else if(Parts[1] ~= "request" && Parts.Length==3)
    {
        B=FindPlayer(int(Parts[2]));
        if(!Active(P) || !Active(B) || B.GetTeamNum()==P.GetTeamNum()) return true;
        if(RequestFrom==P.PlayerReplicationInfo) ClearRequest();
        if(RequestTo==P.PlayerReplicationInfo && RequestFrom==B.PlayerReplicationInfo)
        {
            Arena.SwapLobbyPlayers(B,P); ClearRequest(); Timer(); return true;
        }
        if(RequestFrom!=None)
        {
            P.ClientMessage("A swap is already pending. Accept, decline or wait for it to expire.");
            return true;
        }
        if(PlayerController(B)==None) Arena.SwapLobbyPlayers(P,B);
        else
        {
            RequestFrom=P.PlayerReplicationInfo;
            RequestTo=B.PlayerReplicationInfo;
            RequestFromID=RequestFrom.PlayerID; RequestToID=RequestTo.PlayerID;
            RequestFromName=RequestFrom.PlayerName; RequestToName=RequestTo.PlayerName;
            RequestExpires=Level.TimeSeconds+30;
            Arena.bLobbyForceStart=false;
            Arena.uWarmup.CancelAimCountdown();
            SecondsLeft=30;
            PlayerController(B).ReceiveLocalizedMessage(class'ZA_SwapNotice',0,RequestFrom);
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
    RequestFromID=-1
    RequestToID=-1
    bAlwaysRelevant=True
    RemoteRole=ROLE_SimulatedProxy
    NetUpdateFrequency=4
    bKeepTeams=True
}
