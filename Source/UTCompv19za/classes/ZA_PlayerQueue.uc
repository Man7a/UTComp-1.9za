class ZA_PlayerQueue extends Info;

var array<PlayerController> WaitingPlayers, OutgoingPlayers;
var bool bPromoting,bFinishedDuel,bRetryVacancy;
var bool bRotateWinner; // Voted: the winner of this duel gives up the slot.
var UTComp_ServerReplicationInfo ServerInfo;
var float ReservationEnd;

// Reconnects on the next map can arrive in any order. Keep FIFO order by identity.
var array<string> TravelWaiters, TravelPlayers, TravelWatchers;
var array<PlayerController> WatchingOnly;

function int PlayingCount()
{
    local Controller C;
    local int Count;
    for(C=Level.ControllerList;C!=None;C=C.NextController)
        if(C.bIsPlayer && C.PlayerReplicationInfo!=None && !C.bDeleteMe && !C.PlayerReplicationInfo.bOnlySpectator) Count++;
    return Count;
}

function int WaitIndex(PlayerController P)
{
    local int I;
    for(I=0; I<WaitingPlayers.Length; I++)
        if(WaitingPlayers[I]==P) return I;
    return -1;
}

function SyncStatus()
{
    local Controller C;
    local int I;
    local UTComp_PRI U;
    RemovePlayer(WaitingPlayers,None);
    RemovePlayer(OutgoingPlayers,None);
    RemovePlayer(WatchingOnly,None);
    for(I=OutgoingPlayers.Length-1;I>=0;I--)
        if(OutgoingPlayers[I].PlayerReplicationInfo==None || OutgoingPlayers[I].PlayerReplicationInfo.bOnlySpectator)
            OutgoingPlayers.Remove(I,1);
    for(I=WaitingPlayers.Length-1;I>=0;I--)
        if(WaitingPlayers[I].PlayerReplicationInfo==None || !WaitingPlayers[I].PlayerReplicationInfo.bOnlySpectator)
            WaitingPlayers.Remove(I,1);
    for(C=Level.ControllerList; C!=None; C=C.NextController)
    {
        if(PlayerController(C)==None) continue;
        U=class'UTComp_Util'.static.GetUTCompPRIFor(C);
        if(U==None) continue;
        U.QueuePosition=WaitIndex(PlayerController(C))+1;
        U.bOfferingSlot=HasPlayer(OutgoingPlayers,PlayerController(C));
    }
}

function string PlayerKey(PlayerController P)
{
    if(P==None || P.PlayerReplicationInfo==None) return "";
    return P.GetPlayerIDHash() $ "|" $ Repl(P.PlayerReplicationInfo.PlayerName,Chr(31),"");
}

// Shared LAN IDs must still use the name. Only a unique, non-empty ID can
// reclaim a seat after a rename.
function string TravelKey(PlayerController P)
{
    local Controller C;
    local string ID;
    ID=P.GetPlayerIDHash();
    if(ID!="")
    {
        for(C=Level.ControllerList;C!=None;C=C.NextController)
            if(C!=P && PlayerController(C)!=None && !C.bDeleteMe && PlayerController(C).GetPlayerIDHash()~=ID)
                return PlayerKey(P);
        return ID;
    }
    return PlayerKey(P);
}

function int KeyIndex(array<string> Keys, PlayerController P)
{
    local int I;
    local string Key;
    Key=PlayerKey(P);
    if(Key!="")
        for(I=0;I<Keys.Length;I++)
            if(Keys[I]~=Key || (Keys[I]!="" && Keys[I]~=P.GetPlayerIDHash())) return I;
    return -1;
}

function SaveWaitingOrder(string URL)
{
    local Controller C;
    local PlayerController P;
    local ZA_TravelState Travel;
    local int I;

    SyncStatus();
    Travel=class'ZA_TravelState'.static.Open(Level,"Duel");
    Travel.DuelMap=class'ZA_TravelState'.static.MapName(URL);
    if(Travel.DuelMap=="") Travel.DuelMap=Left(string(Level),InStr(string(Level),"."));
    Travel.DuelPlayers="";
    Travel.DuelWaiters="";
    Travel.DuelWatchers="";
    for(I=0;I<WaitingPlayers.Length;I++)
        Travel.DuelWaiters $= TravelKey(WaitingPlayers[I]) $ Chr(31);
    for(C=Level.ControllerList;C!=None;C=C.NextController)
    {
        P=PlayerController(C);
        if(P==None || P.bDeleteMe || P.PlayerReplicationInfo==None || P.bDemoOwner) continue;
        if(!P.PlayerReplicationInfo.bOnlySpectator)
            Travel.DuelPlayers $= TravelKey(P) $ Chr(31);
        else if(HasPlayer(WatchingOnly,P))
            Travel.DuelWatchers $= TravelKey(P) $ Chr(31);
    }
    Travel.SaveConfig();
}

function PostBeginPlay()
{
    local ZA_TravelState Travel;
    local string CurrentMap;
    Super.PostBeginPlay();
    if(ZA_ClassicDuel(Level.Game)==None) return;
    SetTimer(1,true);
    Travel=class'ZA_TravelState'.static.Open(Level,"Duel");
    CurrentMap=Left(string(Level),InStr(string(Level),"."));
    if(Travel.DuelMap~=CurrentMap)
    {
        if(Travel.DuelPlayers!="") Split(Left(Travel.DuelPlayers,Len(Travel.DuelPlayers)-1),Chr(31),TravelPlayers);
        if(Travel.DuelWaiters!="") Split(Left(Travel.DuelWaiters,Len(Travel.DuelWaiters)-1),Chr(31),TravelWaiters);
        if(Travel.DuelWatchers!="") Split(Left(Travel.DuelWatchers,Len(Travel.DuelWatchers)-1),Chr(31),TravelWatchers);
        ReservationEnd=Level.TimeSeconds+45;
    }
    if(Travel.DuelMap!="")
    {
        Travel.DuelMap="";
        Travel.DuelPlayers="";
        Travel.DuelWaiters="";
        Travel.DuelWatchers="";
        Travel.SaveConfig();
    }
}

function Timer()
{
    local Controller C;
    local int Seat;
    local PlayerController P;
    local ZA_ClassicDuel D;
    D=ZA_ClassicDuel(Level.Game);
    if(D==None || Level.NextURL!="" || bPromoting || D.bGameEnded) return;
    if(Level.NetMode==NM_Standalone || D.InWarmup() || !D.GameReplicationInfo.bMatchHasBegun) D.bDuelLive=false;
    else if(PlayingCount()>=2) D.bDuelLive=true;
    if(ServerInfo==None)
        foreach DynamicActors(class'UTComp_ServerReplicationInfo',ServerInfo) break;
    if(ServerInfo!=None && ServerInfo.bDuelLive!=D.bDuelLive)
    {
        ServerInfo.bDuelLive=D.bDuelLive;
        ServerInfo.NetUpdateTime=Level.TimeSeconds-1;
    }
    if(ReservationEnd>0)
    {
        // Remote IDs may become available after PostLogin.
        for(C=Level.ControllerList; C!=None && TravelPlayers.Length>0; C=C.NextController)
        {
            P=PlayerController(C);
            if(P==None || P.bDeleteMe || P.PlayerReplicationInfo==None || !P.PlayerReplicationInfo.bOnlySpectator) continue;
            Seat=KeyIndex(TravelPlayers,P);
            if(Seat>=0 && WaitIndex(P)>=0) OnDuelLogin(P);
        }
        if(Level.TimeSeconds>=ReservationEnd)
        {
            if(TravelPlayers.Length>0) bRetryVacancy=true;
            TravelPlayers.Length=0;
            TravelWaiters.Length=0;
            TravelWatchers.Length=0;
            ReservationEnd=0;
        }
    }
    if(D.InWarmup() || !D.GameReplicationInfo.bMatchHasBegun || (UTComp_GoldenDuel(D)!=None && !UTComp_GoldenDuel(D).bHadTwoPlayers))
    {
        SyncStatus();
        if(bRetryVacancy && WaitingPlayers.Length>0 && PlayingCount()+TravelPlayers.Length<D.MaxPlayers)
            ApplySwaps();
    }
    else if(D.bDuelLive && TravelPlayers.Length==0 && PlayingCount()<2)
    {
        // Do not leave a challenger watching one player until the time limit.
        SyncStatus();
        if(WaitingPlayers.Length>0) D.EndShortDuel();
    }
}

function int TravelRank(PlayerController P)
{
    local int I;
    I=KeyIndex(TravelWaiters,P);
    if(I<0) return TravelWaiters.Length;
    return I;
}

function OnDuelLogin(PlayerController P)
{
    local int Seat;
    if(P.PlayerReplicationInfo==None || !P.PlayerReplicationInfo.bOnlySpectator || P.bDemoOwner) return;
    Seat=KeyIndex(TravelPlayers,P);
    if(Seat>=0)
    {
        bPromoting=true;
        P.BecomeActivePlayer();
        bPromoting=false;
        if(!P.PlayerReplicationInfo.bOnlySpectator)
        {
            TravelPlayers.Remove(Seat,1);
            SyncStatus();
            if(TravelPlayers.Length==0 && ZA_ClassicDuel(Level.Game).InWarmup()) ApplySwaps();
            return;
        }
    }
    if(KeyIndex(TravelWatchers,P)>=0)
    {
        WatchingOnly[WatchingOnly.Length]=P;
        P.ClientMessage("Watching only. Open F5 > Queue / substitutions to join.");
        return;
    }
    RequestJoin(P);
}

function Enqueue(PlayerController P, optional bool bRestoreOrder)
{
    local int I, Rank;
    if(WaitIndex(P)>=0) return;
    I=WaitingPlayers.Length;
    if(bRestoreOrder)
    {
        Rank=TravelRank(P);
        for(I=0;I<WaitingPlayers.Length;I++)
            if(WaitingPlayers[I]!=None && TravelRank(WaitingPlayers[I])>Rank) break;
    }
    WaitingPlayers.Insert(I,1);
    WaitingPlayers[I]=P;
}

function TellQueuePosition(PlayerController P)
{
    local int Position;
    Position=WaitIndex(P)+1;
    if(Position==1 && ZA_ClassicDuel(Level.Game)!=None)
        P.ClientMessage("You're next in the duel queue.");
    else if(Position>0)
        P.ClientMessage("You're #" $ Position $ " in the playing queue.");
}

function FinishDuel(PlayerReplicationInfo Winner)
{
    local Controller C;
    local PlayerController Champion;
    if(bFinishedDuel) return;
    bFinishedDuel=true;
    SyncStatus();
    if(WaitingPlayers.Length==0) return;
    if(bRotateWinner && Winner!=None) Champion=PlayerController(Winner.Owner);
    bRotateWinner=false;
    // After a forfeit one seat is already open, so rotating needs two challengers.
    if(Champion!=None && !Winner.bOnlySpectator && (PlayingCount()>=Level.Game.MaxPlayers || WaitingPlayers.Length>1))
    {
        RemovePlayer(OutgoingPlayers,Champion);
        OutgoingPlayers.Insert(0,1);
        OutgoingPlayers[0]=Champion;
        ApplySwaps();
        return;
    }
    // Voluntary offers take precedence over the automatic loser rotation.
    if(OutgoingPlayers.Length>0)
    {
        ApplySwaps();
        return;
    }
    if(Winner!=None && PlayingCount()>=Level.Game.MaxPlayers)
        for(C=Level.ControllerList;C!=None;C=C.NextController)
            if(C.bIsPlayer && C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator && C.PlayerReplicationInfo!=Winner)
            {
                if(PlayerController(C)!=None)
                {
                    OutgoingPlayers.Length=0;
                    OutgoingPlayers[0]=PlayerController(C);
                }
                else if(Bot(C)!=None) C.Destroy();
                break;
            }
    ApplySwaps();
}


static function string SpectatorOptions(string Options)
{
    local array<string> Parts;
    local int I;
    local string Result;
    Split(Options,"?",Parts);
    for(I=0; I<Parts.Length; I++)
        if(Parts[I]!="" && !(Left(Parts[I],14) ~= "SpectatorOnly="))
            Result $= "?" $ Parts[I];
    return Result $ "?SpectatorOnly=1";
}

function bool HasPlayer(array<PlayerController> Players,PlayerController P)
{
    local int I;
    for(I=0; I<Players.Length; I++)
        if(Players[I]==P) return true;
    return false;
}

function RemovePlayer(out array<PlayerController> Players,PlayerController P)
{
    local int I;
    for(I=Players.Length-1; I>=0; I--)
        if(Players[I]==None || Players[I]==P || Players[I].bDeleteMe)
            Players.Remove(I,1);
}

function RequestJoin(PlayerController P)
{
    if(P==None || P.PlayerReplicationInfo==None) return;
    if(!P.PlayerReplicationInfo.bOnlySpectator)
    {
        P.ClientMessage("You already have a playing slot.");
        return;
    }
    RemovePlayer(WatchingOnly,P);
    Enqueue(P,true);
    SyncStatus();
    if(!Level.Game.GameReplicationInfo.bMatchHasBegun ||
       (UTComp_GoldenDuel(Level.Game)!=None && !Level.Game.bGameEnded && !UTComp_GoldenDuel(Level.Game).bHadTwoPlayers && PlayingCount()<2) ||
       (ZA_ClassicDuel(Level.Game)!=None && ZA_ClassicDuel(Level.Game).InWarmup()) ||
       (UTComp_AimArenaDoubles(Level.Game)!=None && UTComp_AimArenaDoubles(Level.Game).uWarmup!=None && UTComp_AimArenaDoubles(Level.Game).uWarmup.bInWarmup))
        ApplySwaps();
    TellQueuePosition(P);
}

function RequestOut(PlayerController P)
{
    if(P==None || P.PlayerReplicationInfo==None || P.PlayerReplicationInfo.bOnlySpectator) return;
    if(!HasPlayer(OutgoingPlayers,P)) OutgoingPlayers[OutgoingPlayers.Length]=P;
    SyncStatus();
    P.ClientMessage("Swap-out requested. A queued spectator can take your slot after this round/match.");
}

function Cancel(PlayerController P)
{
    local int Rank;
    if(P==None) return;
    Rank=KeyIndex(TravelPlayers,P);
    if(Rank>=0) { TravelPlayers.Remove(Rank,1); bRetryVacancy=true; }
    Rank=TravelRank(P);
    if(Rank<TravelWaiters.Length) TravelWaiters[Rank]="";
    RemovePlayer(WaitingPlayers,P);
    RemovePlayer(OutgoingPlayers,P);
    if(P.PlayerReplicationInfo!=None && P.PlayerReplicationInfo.bOnlySpectator)
    {
        if(!HasPlayer(WatchingOnly,P)) WatchingOnly[WatchingOnly.Length]=P;
        P.ClientMessage("Watching only. You can join the queue anytime.");
    }
    else P.ClientMessage("Swap-out request cancelled.");
    SyncStatus();
}

function bool MayJoinNow(PlayerController P)
{
    return bPromoting && P!=None && P.PlayerReplicationInfo!=None && PlayingCount()<Level.Game.MaxPlayers;
}

function ApplySwaps()
{
    local PlayerController P;
    local int Team,Offers,Available;
    if(bPromoting) return;
    SyncStatus();
    bPromoting=true;
    bRetryVacancy=false;
    // Never recycle a just-demoted player into the same set of offers.
    Offers=Min(OutgoingPlayers.Length,WaitingPlayers.Length);
    while(Offers>0 && WaitingPlayers.Length>0)
    {
        Offers--;
        P=OutgoingPlayers[0];
        if(P==None || P.PlayerReplicationInfo==None || P.PlayerReplicationInfo.bOnlySpectator)
        {
            OutgoingPlayers.Remove(0,1);
            continue;
        }
        Team=P.GetTeamNum();
        P.BecomeSpectator();
        if(!P.PlayerReplicationInfo.bOnlySpectator) break;
        if(!PromoteFirst(Team))
        {
            Activate(P,Team);
            if(P.PlayerReplicationInfo.bOnlySpectator) Enqueue(P);
            bPromoting=false;
            SyncStatus();
            return;
        }
        OutgoingPlayers.Remove(0,1);
        P.ClientMessage("Your slot was filled.");
        if(ZA_ClassicDuel(Level.Game)!=None) { Enqueue(P); TellQueuePosition(P); }
    }
    Available=Level.Game.MaxPlayers-PlayingCount()-TravelPlayers.Length;
    while(Available>0 && WaitingPlayers.Length>0)
    {
        if(!PromoteFirst(255)) break;
        Available--;
    }
    bPromoting=false;
    SyncStatus();
}

function Activate(PlayerController P,int Team)
{
    local UTComp_AimArenaDoubles A;
    A=UTComp_AimArenaDoubles(Level.Game);
    if(A!=None && A.LobbyJoinPlayer==None)
    {
        if(Team>1 && A.TeamCount(0)!=A.TeamCount(1))
        {
            Team=0;
            if(A.TeamCount(0)>A.TeamCount(1)) Team=1;
        }
        if(Team<2) { A.LobbyJoinPlayer=P; A.LobbyJoinTeam=Team; }
    }
    P.GotoState('Spectating');
    P.BecomeActivePlayer();
    if(A!=None && A.LobbyJoinPlayer==P) A.LobbyJoinPlayer=None;
}

function bool PromoteFirst(int Team)
{
    local PlayerController P;
    if(WaitingPlayers.Length==0) return false;
    P=WaitingPlayers[0];
    if(P==None || P.PlayerReplicationInfo==None || !P.PlayerReplicationInfo.bOnlySpectator) return false;
    Activate(P,Team);
    if(P.PlayerReplicationInfo.bOnlySpectator)
    {
        bRetryVacancy=true;
        return false;
    }
    WaitingPlayers.Remove(0,1);
    P.ClientMessage("You have a playing slot for the next round/match.");
    return true;
}
