class UTComp_Menu_Lobby extends UTComp_Menu_MainMenu;
var automated GUIListBox RedList,BlueList;
var automated GUIImage RedBand,BlueBand;
var automated GUILabel RedLabel,BlueLabel,LobbyStatus,SwapMessage,SpectatorsLabel,ReadyCount;
var automated GUIButton JoinRed,JoinBlue,RequestSwap,AcceptSwap,CancelSwap,QueueButton,SpectateButton,HostButton,AdminSwap,ForceStart;
var automated ZA_MenuNavButton AutoReady;
var automated moCheckBox KeepTeams;
var ZA_AimLobby Lobby;
var ZA_GoldenInfo Golden;
var int IncomingID;
var bool bRefreshing,bHostExpanded,bConfirmForfeit;
var UTComp_ServerReplicationInfo ServerInfo;

function bool IsQueuedDuel()
{
    if(ServerInfo==None)
        foreach PlayerOwner().DynamicActors(class'UTComp_ServerReplicationInfo',ServerInfo) break;
    return ServerInfo!=None && ServerInfo.bDuelQueue;
}

function bool ForfeitApplies()
{
    if(PlayerOwner().PlayerReplicationInfo.bOnlySpectator) return false;
    if(Golden!=None) return Golden.bForfeitOnSpectate;
    return IsQueuedDuel() && ServerInfo.bDuelLive;
}

function InitComponent(GUIController C,GUIComponent O)
{
    Super.InitComponent(C,O);
}
event Opened(GUIComponent Sender)
{
    Super.Opened(Sender);
    bConfirmForfeit=false;
    RefreshAutoReady();
    RefreshLobby(None);
    SetTimer(0.5,true);
}
function OnClose(optional bool bCancelled)
{
    KillTimer();
    if (RedList != None && RedList.List != None)
        RedList.List.Clear();
    if (BlueList != None && BlueList.List != None)
        BlueList.List.Clear();
    Lobby=None;
    Golden=None;
    ServerInfo=None;
    Super.OnClose(bCancelled);
}

function RefreshAutoReady()
{
    AutoReady.bSelected=Settings!=None && Settings.bAutoReady;
    if (AutoReady.bSelected)
        AutoReady.Caption="Auto Ready On";
    else
        AutoReady.Caption="Auto Ready Off";
}

function RefreshShell()
{
    Super.RefreshShell();
    if (PlayerOwner()==None || PlayerOwner().PlayerReplicationInfo==None)
        return;
    if (PlayerOwner().PlayerReplicationInfo.bOnlySpectator)
        ShellHint.Caption="Manage your slot above.";
    else if (ShellHint.Caption!="")
        ShellHint.Caption="Ready when you're set.";
}

function string PlayerText(PlayerReplicationInfo PRI)
{
    local UTComp_PRI U;
    local string S;
    S=Left(PRI.PlayerName,18);
    if(PRI==PlayerOwner().PlayerReplicationInfo) S $= " (you)";
    U=class'UTComp_Util'.static.GetUTCompPRI(PRI);
    if(PRI.bBot) return S $ "  [BOT / READY]";
    if(U!=None && U.bIsReady) return S $ "  [READY]";
    return S $ "  [NOT READY]";
}
function PlayerReplicationInfo SelectedOpponent()
{
    if(PlayerOwner().PlayerReplicationInfo.Team!=None && PlayerOwner().PlayerReplicationInfo.Team.TeamIndex==0)
        return ZA_MenuRosterList(BlueList.List).SelectedPlayer();
    return ZA_MenuRosterList(RedList.List).SelectedPlayer();
}
function RefreshLobby(GUIComponent Sender)
{
    local GameReplicationInfo G;
    local PlayerReplicationInfo PRI,Me,Target;
    local UTComp_PRI U;
    local UTComp_Warmup W;
    local int I,R,B,Total,Ready,SpecCount;
    local bool Warmup,Host,Teams,Pending;
    local string S,MapName,OldRed,OldBlue,PlayerKey;
    if(PlayerOwner()==None || PlayerOwner().GameReplicationInfo==None) return;
    bRefreshing=true;
    G=PlayerOwner().GameReplicationInfo; Me=PlayerOwner().PlayerReplicationInfo;
    if(Me==None) {bRefreshing=false;return;}
    if(Lobby!=None && Lobby.bDeleteMe) Lobby=None;
    if(Lobby==None) foreach PlayerOwner().DynamicActors(class'ZA_AimLobby',Lobby) break;
    if(Golden==None) foreach PlayerOwner().DynamicActors(class'ZA_GoldenInfo',Golden) break;
    if(BS_xPlayer(PlayerOwner())!=None) W=BS_xPlayer(PlayerOwner()).uWarmup;
    Warmup=W!=None && W.bInWarmup;
    if(Lobby!=None) Warmup=Lobby.bOpen;
    Host=Me.bAdmin || PlayerOwner().Level.NetMode!=NM_Client;
    Teams=G.bTeamGame;
    OldRed=RedList.List.GetExtra(); OldBlue=BlueList.List.GetExtra();
    RedList.List.Clear(); BlueList.List.Clear();
    for(I=0;I<G.PRIArray.Length;I++)
    {
        PRI=G.PRIArray[I];
        if (PRI==None || PRI.bDeleteMe) continue;
        if(PRI.bOnlySpectator)
        {
            SpecCount++;
            if(SpecCount<=3) {if(S!="") S $= ", "; S $= Left(PRI.PlayerName,16);}
            continue;
        }
        Total++;
        U=class'UTComp_Util'.static.GetUTCompPRI(PRI);
        if(PRI.bBot || U!=None && U.bIsReady) Ready++;
        // Cached GUI rows can outlive the map. Store only the player's ID in each row.
        PlayerKey=string(PRI.PlayerID);
        if(Teams)
        {
            if(PRI.Team==None) continue;
            if(PRI.Team.TeamIndex==0) {RedList.List.Add(PlayerText(PRI),,PlayerKey);R++;}
            else {BlueList.List.Add(PlayerText(PRI),,PlayerKey);B++;}
        }
        else if(IsQueuedDuel())
        {
            if(R==0) {RedList.List.Add(PlayerText(PRI),,PlayerKey);R++;}
            else {BlueList.List.Add(PlayerText(PRI),,PlayerKey);B++;}
        }
        else {RedList.List.Add(PlayerText(PRI),,PlayerKey);R++;}
    }
    if(OldRed!="") RedList.List.SetIndex(RedList.List.FindExtra(OldRed,true));
    if(OldBlue!="") BlueList.List.SetIndex(BlueList.List.FindExtra(OldBlue,true));
    PageTitle=Caps(G.GameName);
    if(Lobby!=None) PageTitle="AIM ARENA 2v2";
    else if(Golden!=None) PageTitle="GOLDEN FRAG DUEL";
    else if(IsQueuedDuel()) PageTitle="DUEL";
    MapName=Left(string(PlayerOwner().Level),InStr(string(PlayerOwner().Level),"."));
    ShellHeading.Caption=PageTitle; ShellSubtitle.Caption=MapName;
    if(Warmup)
    {
        ShellSubtitle.Caption $= "  /  Warmup";
        if(W!=None && W.iWarmupTimeRemaining>0 && !W.bInFinalCountDown)
            ShellSubtitle.Caption $= " (" $ W.iWarmupTimeRemaining $ "s)";
    }
    else ShellSubtitle.Caption $= "  /  Match in progress";
    if(ServerInfo==None) foreach PlayerOwner().DynamicActors(class'UTComp_ServerReplicationInfo',ServerInfo) break;
    if(ServerInfo!=None && ServerInfo.NextCycleMap()!="")
        ShellSubtitle.Caption $= "  /  Next  " $ Left(ServerInfo.NextCycleMap(),32);
    ReadyCount.Caption=Ready $ " / " $ Total $ " ready";

    if(!Warmup) ReadyCount.Caption="LIVE";
    RedList.WinWidth=0.31; RedBand.WinWidth=0.31; RedLabel.WinWidth=0.29;
    BlueList.bVisible=Teams || IsQueuedDuel(); BlueBand.bVisible=BlueList.bVisible; BlueLabel.bVisible=BlueList.bVisible;
    if(Teams) {RedLabel.Caption="RED TEAM  " $ R; BlueLabel.Caption="BLUE TEAM  " $ B;}
    else if(IsQueuedDuel()) {RedLabel.Caption="DUEL SLOT 1";BlueLabel.Caption="DUEL SLOT 2";}
    else {RedLabel.Caption="PLAYERS  " $ Total;RedList.WinWidth=0.64;RedBand.WinWidth=0.64;RedLabel.WinWidth=0.62;}
    if(Lobby!=None) {RedLabel.Caption $= " / 2"; BlueLabel.Caption $= " / 2";}
    JoinRed.bVisible=Warmup; JoinBlue.bVisible=Warmup && Teams;
    JoinRed.Caption="Join Red"; JoinBlue.Caption="Join Blue";
    if(!Teams) JoinRed.Caption="Join match";
    if(IsQueuedDuel() && Me.bOnlySpectator) JoinRed.bVisible=false;
    SetControlEnabled(JoinRed,Warmup && (Teams || Me.bOnlySpectator));
    SetControlEnabled(JoinBlue,Warmup && Teams);
    if(Lobby!=None)
    {
        if(R>=2) JoinRed.Caption="Team full";
        if(B>=2) JoinBlue.Caption="Team full";
        SetControlEnabled(JoinRed,Lobby.bOpen && R<2);
        SetControlEnabled(JoinBlue,Lobby.bOpen && B<2);
    }
    LobbyStatus.Caption="Choose your setup, then ready up.";
    if(!Warmup) LobbyStatus.Caption="Live match: team setup returns in the next warmup.";
    if(Lobby!=None) LobbyStatus.Caption=Lobby.Status;
    else if(Warmup && W!=None && W.bWaitingForOpponent)
    {
        LobbyStatus.Caption="Waiting for an opponent";
        if(W.ReconnectSeconds>0) LobbyStatus.Caption="Opponent reconnecting  /  Slot reserved for " $ W.ReconnectSeconds $ "s";
    }
    I=-1;
    if(Lobby!=None) I=Lobby.RequestFor(Me.PlayerID);
    Pending=I>=0;
    IncomingID=-1;
    if(Pending) IncomingID=Lobby.RequestFromID[I];
    RequestSwap.bVisible=Lobby!=None && Warmup && !Me.bOnlySpectator && (!Pending || Lobby.RequestFromID[I]==Me.PlayerID);
    AcceptSwap.bVisible=Pending && Lobby.RequestToID[I]==Me.PlayerID;
    CancelSwap.bVisible=Pending && (Lobby.RequestToID[I]==Me.PlayerID || Lobby.RequestFromID[I]==Me.PlayerID || Host);
    SwapMessage.Caption="";
    Target=SelectedOpponent();
    if(RequestSwap.bVisible)
    {
        SwapMessage.Caption="Select an opponent to request a direct swap.";
        if(Target!=None) SwapMessage.Caption="Selected: " $ Left(Target.PlayerName,18) $ "  -  both players stay in the match.";
        SetControlEnabled(RequestSwap,Target!=None && Target!=Me &&
            (Lobby.RequestFor(Target.PlayerID)<0 || Lobby.RequestFor(Target.PlayerID)==I));
    }
    if(Lobby!=None && Warmup && !Me.bOnlySpectator && Me.Team!=None)
    {
        if(Me.Team.TeamIndex==0)
        {
            JoinRed.Caption="Your team";
            SetControlEnabled(JoinRed,false);
            RequestSwap.WinLeft=JoinBlue.WinLeft;
            if(B>=2 || Pending) JoinBlue.bVisible=false;
        }
        else
        {
            JoinBlue.Caption="Your team";
            SetControlEnabled(JoinBlue,false);
            RequestSwap.WinLeft=JoinRed.WinLeft;
            if(R>=2 || Pending) JoinRed.bVisible=false;
        }
        RequestSwap.WinWidth=0.31;
        RequestSwap.WinTop=0.59;
        if(!JoinBlue.bVisible || !JoinRed.bVisible) RequestSwap.WinTop=0.492;
        RequestSwap.Caption="Select an opponent";
        if(Target!=None) RequestSwap.Caption="Swap with " $ Left(Target.PlayerName,18);
        AcceptSwap.WinTop=0.492;
        AcceptSwap.WinLeft=RequestSwap.WinLeft;
        AcceptSwap.WinWidth=0.15;
        CancelSwap.WinLeft=RequestSwap.WinLeft+0.16;
        CancelSwap.WinWidth=0.15;
        CancelSwap.WinTop=0.59;
        CancelSwap.Caption="Cancel request";
        if(AcceptSwap.bVisible) {CancelSwap.WinTop=0.492;CancelSwap.Caption="Decline";}
    }
    if(Pending)
        SwapMessage.Caption=Left(Lobby.RequestFromName[I],16) $ " wants to swap with " $ Left(Lobby.RequestToName[I],16) $ "  (" $ Lobby.SecondsLeft[I] $ "s)";
    SwapMessage.TextColor=class'Canvas'.static.MakeColor(215,225,240);
    if(AcceptSwap.bVisible) SwapMessage.TextColor=class'Canvas'.static.MakeColor(255,215,94);
    if(AcceptSwap.bVisible)
        SwapMessage.Caption="SWAP REQUEST  /  " $ Left(Lobby.RequestFromName[I],16) $ " wants your slot  /  " $ Lobby.SecondsLeft[I] $ "s";
    SpectatorsLabel.Caption="SPECTATORS  " $ SpecCount;
    if(S!="") SpectatorsLabel.Caption $= "  /  " $ S;
    SpectateButton.Caption="Spectate";
    if(Me.bOnlySpectator)
    {
        if(Warmup && !(IsQueuedDuel() && Total>=2)) SpectateButton.Caption="Join match";
        else SpectateButton.Caption="Join playing queue";
    }
    U=class'UTComp_Util'.static.GetUTCompPRI(Me);
    if(Me.bOnlySpectator && U!=None && U.QueuePosition>0)
        SpectateButton.Caption="Leave queue (#" $ U.QueuePosition $ ")";
    if(ForfeitApplies())
    {
        SpectateButton.Caption="Forfeit and spectate";
        if(bConfirmForfeit) {SpectateButton.Caption="Confirm forfeit";SwapMessage.Caption="Leaving awards the duel to your opponent. Click again to confirm.";}
    }
    else bConfirmForfeit=false;
    SetControlEnabled(SpectateButton,true);
    QueueButton.Caption="Queue / substitutions";
    QueueButton.bVisible=Lobby!=None || IsQueuedDuel();
    HostButton.bVisible=Host && Lobby!=None;
    KeepTeams.bVisible=Lobby!=None;
    if(Lobby!=None) KeepTeams.Checked(Lobby.bKeepTeams);
    SetControlEnabled(KeepTeams,Lobby!=None && Host && Warmup);
    AdminSwap.bVisible=HostButton.bVisible && bHostExpanded;
    ForceStart.bVisible=AdminSwap.bVisible;
    SetControlEnabled(AdminSwap,Warmup); SetControlEnabled(ForceStart,Warmup);
    bRefreshing=false;
}
function KeepChanged(GUIComponent Sender)
{
    if(bRefreshing || Lobby==None) return;
    if(KeepTeams.IsChecked()) PlayerOwner().ConsoleCommand("mutate ZAAim keep 1");
    else PlayerOwner().ConsoleCommand("mutate ZAAim keep 0");
}
function bool LobbyClick(GUIComponent Sender)
{
    local PlayerReplicationInfo A,B;
    local int Team;
    if(Sender!=SpectateButton) bConfirmForfeit=false;
    if(Sender==HostButton) {bHostExpanded=!bHostExpanded;RefreshLobby(None);return true;}
    if(Sender==QueueButton) {Navigate(string(class'UTComp_Menu_PlayerQueue'));return true;}
    if(Sender==AutoReady)
    {
        if (Settings!=None)
        {
            Settings.bAutoReady=!Settings.bAutoReady;
            SaveSettings();
            RefreshAutoReady();
        }
        return true;
    }
    if(Sender==SpectateButton)
    {
        if(PlayerOwner().PlayerReplicationInfo.bOnlySpectator)
        {
            if(BS_xPlayer(PlayerOwner()).UTCompPRI!=None && BS_xPlayer(PlayerOwner()).UTCompPRI.QueuePosition>0)
                PlayerOwner().ConsoleCommand("mutate ZACancel");
            else if(Lobby!=None || IsQueuedDuel()) PlayerOwner().ConsoleCommand("mutate ZAJoin");
            else PlayerOwner().BecomeActivePlayer();
        }
        else if(ForfeitApplies() && !bConfirmForfeit) bConfirmForfeit=true;
        else {bConfirmForfeit=false; PlayerOwner().BecomeSpectator();}
    }
    else if(Sender==JoinRed || Sender==JoinBlue)
    {
        if(Sender==JoinBlue) Team=1;
        if(Lobby!=None) PlayerOwner().ConsoleCommand("mutate ZAAim join " $ Team);
        else if(IsQueuedDuel()) PlayerOwner().ConsoleCommand("mutate ZAJoin");
        else
        {
            if(PlayerOwner().PlayerReplicationInfo.bOnlySpectator) PlayerOwner().BecomeActivePlayer();
            if(PlayerOwner().GameReplicationInfo.bTeamGame) PlayerOwner().ServerChangeTeam(Team);
        }
    }
    else if(Sender==RequestSwap)
    {
        B=SelectedOpponent();
        if(B!=None) PlayerOwner().ConsoleCommand("mutate ZAAim request " $ B.PlayerID);
    }
    else if(Sender==AcceptSwap) PlayerOwner().ConsoleCommand("mutate ZAAim accept " $ IncomingID);
    else if(Sender==CancelSwap) PlayerOwner().ConsoleCommand("mutate ZAAim cancel");
    else if(Sender==ForceStart) PlayerOwner().ConsoleCommand("mutate ZAAim force");
    else if(Sender==AdminSwap)
    {
        A=ZA_MenuRosterList(RedList.List).SelectedPlayer(); B=ZA_MenuRosterList(BlueList.List).SelectedPlayer();
        if(A!=None && B!=None) PlayerOwner().ConsoleCommand("mutate ZAAim swap " $ A.PlayerID $ " " $ B.PlayerID);
    }
    RefreshLobby(None);return true;
}

defaultproperties
{
    PageTitle="MATCH LOBBY"
    SectionIndex=8
    OnTimer=RefreshLobby
    Begin Object Class=GUIImage Name=RedBandControl
        WinLeft=0.29
        WinTop=0.28
        WinWidth=0.31
        WinHeight=0.046
        Image=Texture'Engine.WhiteSquareTexture'
        ImageStyle=ISTY_Stretched
        ImageColor=(R=100,G=28,B=38,A=255)
    End Object
    RedBand=GUIImage'RedBandControl'
    Begin Object Class=GUIImage Name=BlueBandControl
        WinLeft=0.62
        WinTop=0.28
        WinWidth=0.31
        WinHeight=0.046
        Image=Texture'Engine.WhiteSquareTexture'
        ImageStyle=ISTY_Stretched
        ImageColor=(R=25,G=58,B=114,A=255)
    End Object
    BlueBand=GUIImage'BlueBandControl'
    Begin Object Class=GUIListBox Name=RedListControl
        WinLeft=0.29
        WinTop=0.331
        WinWidth=0.31
        WinHeight=0.156
        bVisibleWhenEmpty=True
        DefaultListClass="UTCompv19za.ZA_MenuRosterList"
        FontScale=FNS_Large
    End Object
    RedList=GUIListBox'RedListControl'
    Begin Object Class=GUIListBox Name=BlueListControl
        WinLeft=0.62
        WinTop=0.331
        WinWidth=0.31
        WinHeight=0.156
        bVisibleWhenEmpty=True
        DefaultListClass="UTCompv19za.ZA_MenuRosterList"
        FontScale=FNS_Large
    End Object
    BlueList=GUIListBox'BlueListControl'
    Begin Object Class=GUILabel Name=RedLabelControl
        WinLeft=0.3
        WinTop=0.287
        WinWidth=0.29
        WinHeight=0.03
        Caption="RED TEAM"
        TextColor=(R=215,G=225,B=240,A=255)
        TextFont="UT2SmallFont"
    End Object
    RedLabel=GUILabel'RedLabelControl'
    Begin Object Class=GUILabel Name=BlueLabelControl
        WinLeft=0.63
        WinTop=0.287
        WinWidth=0.29
        WinHeight=0.03
        Caption="BLUE TEAM"
        TextColor=(R=215,G=225,B=240,A=255)
        TextFont="UT2SmallFont"
    End Object
    BlueLabel=GUILabel'BlueLabelControl'
    Begin Object Class=GUILabel Name=LobbyStatusControl
        WinLeft=0.29
        WinTop=0.238
        WinWidth=0.64
        WinHeight=0.028
        TextColor=(R=215,G=225,B=240,A=255)
        TextFont="UT2SmallFont"
    End Object
    LobbyStatus=GUILabel'LobbyStatusControl'
    Begin Object Class=GUILabel Name=SwapMessageControl
        WinLeft=0.3
        WinTop=0.552
        WinWidth=0.62
        WinHeight=0.028
        TextColor=(R=215,G=225,B=240,A=255)
        TextFont="UT2SmallFont"
    End Object
    SwapMessage=GUILabel'SwapMessageControl'
    Begin Object Class=GUILabel Name=SpectatorsLabelControl
        WinLeft=0.3
        WinTop=0.653
        WinWidth=0.62
        WinHeight=0.03
        Caption="SPECTATORS"
        TextColor=(R=215,G=225,B=240,A=255)
        TextFont="UT2SmallFont"
    End Object
    SpectatorsLabel=GUILabel'SpectatorsLabelControl'
    Begin Object Class=GUILabel Name=ReadyCountControl
        WinLeft=0.79
        WinTop=0.17
        WinWidth=0.14
        WinHeight=0.035
        TextColor=(R=215,G=225,B=240,A=255)
        TextFont="UT2SmallFont"
    End Object
    ReadyCount=GUILabel'ReadyCountControl'
    Begin Object Class=GUIButton Name=JoinRedControl
        WinLeft=0.29
        WinTop=0.492
        WinWidth=0.31
        WinHeight=0.037
        Caption="Join Red"
        OnClick=LobbyClick
        FontScale=FNS_Small
    End Object
    JoinRed=GUIButton'JoinRedControl'
    Begin Object Class=GUIButton Name=JoinBlueControl
        WinLeft=0.62
        WinTop=0.492
        WinWidth=0.31
        WinHeight=0.037
        Caption="Join Blue"
        OnClick=LobbyClick
        FontScale=FNS_Small
    End Object
    JoinBlue=GUIButton'JoinBlueControl'
    Begin Object Class=GUIButton Name=RequestSwapControl
        WinLeft=0.3
        WinTop=0.59
        WinWidth=0.21
        WinHeight=0.038
        Caption="Request swap"
        OnClick=LobbyClick
        FontScale=FNS_Small
    End Object
    RequestSwap=GUIButton'RequestSwapControl'
    Begin Object Class=GUIButton Name=AcceptSwapControl
        WinLeft=0.3
        WinTop=0.59
        WinWidth=0.21
        WinHeight=0.038
        Caption="Accept swap"
        OnClick=LobbyClick
        FontScale=FNS_Small
    End Object
    AcceptSwap=GUIButton'AcceptSwapControl'
    Begin Object Class=GUIButton Name=CancelSwapControl
        WinLeft=0.525
        WinTop=0.59
        WinWidth=0.21
        WinHeight=0.038
        Caption="Decline / cancel"
        OnClick=LobbyClick
        FontScale=FNS_Small
    End Object
    CancelSwap=GUIButton'CancelSwapControl'
    Begin Object Class=GUIButton Name=QueueButtonControl
        WinLeft=0.3
        WinTop=0.699
        WinWidth=0.27
        WinHeight=0.038
        Caption="Queue / substitutions"
        OnClick=LobbyClick
        FontScale=FNS_Small
    End Object
    QueueButton=GUIButton'QueueButtonControl'
    Begin Object Class=GUIButton Name=SpectateButtonControl
        WinLeft=0.72
        WinTop=0.699
        WinWidth=0.2
        WinHeight=0.038
        Caption="Spectate"
        OnClick=LobbyClick
        FontScale=FNS_Small
    End Object
    SpectateButton=GUIButton'SpectateButtonControl'
    Begin Object Class=GUIButton Name=HostButtonControl
        WinLeft=0.75
        WinTop=0.755
        WinWidth=0.17
        WinHeight=0.034
        Caption="Host controls"
        OnClick=LobbyClick
        FontScale=FNS_Small
    End Object
    HostButton=GUIButton'HostButtonControl'
    Begin Object Class=GUIButton Name=AdminSwapControl
        WinLeft=0.535
        WinTop=0.797
        WinWidth=0.2
        WinHeight=0.03
        Caption="Swap selected"
        OnClick=LobbyClick
        FontScale=FNS_Small
    End Object
    AdminSwap=GUIButton'AdminSwapControl'
    Begin Object Class=GUIButton Name=ForceStartControl
        WinLeft=0.75
        WinTop=0.797
        WinWidth=0.17
        WinHeight=0.03
        Caption="Force start"
        OnClick=LobbyClick
        FontScale=FNS_Small
    End Object
    ForceStart=GUIButton'ForceStartControl'
    Begin Object Class=moCheckBox Name=KeepTeamsControl
        WinLeft=0.3
        WinTop=0.755
        WinWidth=0.4
        WinHeight=0.03
        Caption="Keep teams next match"
        OnChange=KeepChanged
        CaptionWidth=0.85
    End Object
    KeepTeams=moCheckBox'KeepTeamsControl'
    Begin Object Class=ZA_MenuNavButton Name=AutoReadyControl
        WinLeft=0.534
        WinTop=0.859
        WinWidth=0.129
        WinHeight=0.047
        Caption="Auto Ready Off"
        Hint="Automatically ready up once per warmup. Not Ready cancels it for that warmup."
        OnClick=LobbyClick
    End Object
    AutoReady=ZA_MenuNavButton'AutoReadyControl'
}
