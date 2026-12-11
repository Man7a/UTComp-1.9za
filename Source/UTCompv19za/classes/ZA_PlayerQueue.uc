class ZA_PlayerQueue extends Info;

var array<PlayerController> WaitingPlayers, OutgoingPlayers;
var bool bPromoting,bFinishedDuel;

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

function int KeyIndex(array<string> Keys, PlayerController P)
{
    local int I;
    local string Key;
    Key=PlayerKey(P);
    if(Key!="")
        for(I=0;I<Keys.Length;I++)
            if(Keys[I]~=Key) return I;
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
        Travel.DuelWaiters $= PlayerKey(WaitingPlayers[I]) $ Chr(31);
    for(C=Level.ControllerList;C!=None;C=C.NextController)
    {
        P=PlayerController(C);
        if(P==None || P.bDeleteMe || P.PlayerReplicationInfo==None || P.bDemoOwner) continue;
        if(!P.PlayerReplicationInfo.bOnlySpectator)
            Travel.DuelPlayers $= PlayerKey(P) $ Chr(31);
        else if(HasPlayer(WatchingOnly,P))
            Travel.DuelWatchers $= PlayerKey(P) $ Chr(31);
    }
    Travel.SaveConfig();
}

function PostBeginPlay()
{
    local ZA_TravelState Travel;
    local string CurrentMap;
    Super.PostBeginPlay();
    if(ZA_ClassicDuel(Level.Game)==None) return;
    Travel=class'ZA_TravelState'.static.Open(Level,"Duel");
    CurrentMap=Left(string(Level),InStr(string(Level),"."));
    if(Travel.DuelMap~=CurrentMap)
    {
        if(Travel.DuelPlayers!="") Split(Left(Travel.DuelPlayers,Len(Travel.DuelPlayers)-1),Chr(31),TravelPlayers);
        if(Travel.DuelWaiters!="") Split(Left(Travel.DuelWaiters,Len(Travel.DuelWaiters)-1),Chr(31),TravelWaiters);
        if(Travel.DuelWatchers!="") Split(Left(Travel.DuelWatchers,Len(Travel.DuelWatchers)-1),Chr(31),TravelWatchers);
        SetTimer(20,false);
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
    TravelPlayers.Length=0;
    TravelWaiters.Length=0;
    TravelWatchers.Length=0;
    if(ZA_ClassicDuel(Level.Game)!=None && ZA_ClassicDuel(Level.Game).InWarmup())
        ApplySwaps();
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
        TravelPlayers.Remove(Seat,1);
        bPromoting=true;
        P.BecomeActivePlayer();
        bPromoting=false;
        if(!P.PlayerReplicationInfo.bOnlySpectator)
        {
            if(TravelPlayers.Length==0 && ZA_ClassicDuel(Level.Game).InWarmup()) ApplySwaps();
            return;
        }
    }
    if(KeyIndex(TravelWatchers,P)>=0)
    {
        WatchingOnly[WatchingOnly.Length]=P;
        P.ClientMessage("Watching only. Open Players / Queue to join.");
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
    if(bFinishedDuel) return;
    bFinishedDuel=true;
    SyncStatus();
    if(WaitingPlayers.Length==0) return;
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
    if(bPromoting) return;
    RemovePlayer(WaitingPlayers,None);
    RemovePlayer(OutgoingPlayers,None);
    bPromoting=true;
    // Fill offered slots at a round or duel boundary.
    while(OutgoingPlayers.Length>0 && WaitingPlayers.Length>0)
    {
        P=OutgoingPlayers[0];
        OutgoingPlayers.Remove(0,1);
        if(P!=None && P.PlayerReplicationInfo!=None && !P.PlayerReplicationInfo.bOnlySpectator)
        {
            P.BecomeSpectator();
            if(P.PlayerReplicationInfo.bOnlySpectator)
            {
                P.ClientMessage("You are now spectating; a queued player can take the slot.");
                PromoteFirst();
                if(ZA_ClassicDuel(Level.Game)!=None)
                {
                    Enqueue(P);
                    TellQueuePosition(P);
                }
            }
        }
    }
    while(WaitingPlayers.Length>0 && PlayingCount()+TravelPlayers.Length<Level.Game.MaxPlayers)
        PromoteFirst();
    bPromoting=false;
    SyncStatus();
}

function PromoteFirst()
{
    local PlayerController P;
    while(WaitingPlayers.Length>0)
    {
        P=WaitingPlayers[0];
        WaitingPlayers.Remove(0,1);
        if(P!=None && P.PlayerReplicationInfo!=None && P.PlayerReplicationInfo.bOnlySpectator)
        {
            P.GotoState('Spectating');
            P.BecomeActivePlayer();
            if(P.PlayerReplicationInfo.bOnlySpectator)
                P.ClientMessage("Your playing slot could not be activated. Please queue again.");
            else
                P.ClientMessage("You have a playing slot for the next round/match.");
            return;
        }
    }
}
