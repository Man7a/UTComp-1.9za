class UTComp_Menu_PlayerQueue extends UTComp_Menu_MainMenu;

var automated GUIButton JoinButton,OutButton,CancelButton,TeamButton,RotateButton;
var automated GUILabel Explanation,Timing,PlayingLabel,WaitingLabel,WatchingLabel;
var automated GUIListBox Playing,Waiting,Watchers;
var string LastRoster;

function InitComponent(GUIController MyController,GUIComponent MyOwner)
{
    local ZA_AimLobby Lobby;
    Super.InitComponent(MyController,MyOwner);
    foreach PlayerOwner().DynamicActors(class'ZA_AimLobby',Lobby) break;
    TeamButton.bVisible=Lobby!=None;
    RotateButton.bVisible=Lobby==None;
    RefreshQueue(None);
    SetTimer(0.35,true);
}

function RefreshRoster()
{
    local GameReplicationInfo G;
    local PlayerReplicationInfo P;
    local UTComp_PRI U;
    local int I,N;
    local string Row,Stamp;
    local array<string> Active,Line,Only;
    G=PlayerOwner().GameReplicationInfo;
    for(I=0;I<G.PRIArray.Length;I++)
    {
        P=G.PRIArray[I];
        if(P==None || P.bDeleteMe) continue;
        U=class'UTComp_Util'.static.GetUTCompPRI(P);
        Row=Left(P.PlayerName,18);
        if(P==PlayerOwner().PlayerReplicationInfo) Row $= " *";
        if(!P.bOnlySpectator)
        {
            if(U!=None && U.bOfferingSlot) Row $= " >";
            Active[Active.Length]=Row;
            Stamp $= "A" $ Row;
        }
        else if(U!=None && U.QueuePosition>0 && U.QueuePosition<=128)
        {
            N=U.QueuePosition;
            if(Line.Length<N) Line.Length=N;
            Line[N-1]=N $ ". " $ Row;
            Stamp $= "Q" $ N $ Row;
        }
        else
        {
            Only[Only.Length]=Row;
            Stamp $= "W" $ Row;
        }
    }
    if(Stamp==LastRoster) return;
    LastRoster=Stamp;
    Playing.List.Clear(); Waiting.List.Clear(); Watchers.List.Clear();
    for(I=0;I<Active.Length;I++) Playing.List.Add(Active[I]);
    for(I=0;I<Line.Length;I++) if(Line[I]!="") Waiting.List.Add(Line[I]);
    for(I=0;I<Only.Length;I++) Watchers.List.Add(Only[I]);
    PlayingLabel.Caption="PLAYING  " $ Active.Length;
    WaitingLabel.Caption="UP NEXT  " $ Waiting.List.ItemCount;
    WatchingLabel.Caption="WATCHING  " $ Only.Length;
}

function RefreshQueue(GUIComponent Sender)
{
    local UTComp_PRI U;
    local bool Watching;
    if(BS_xPlayer(PlayerOwner())==None || PlayerOwner().GameReplicationInfo==None) return;
    RefreshRoster();
    U=BS_xPlayer(PlayerOwner()).UTCompPRI;
    if(U==None || PlayerOwner().PlayerReplicationInfo==None) return;
    Watching=PlayerOwner().PlayerReplicationInfo.bOnlySpectator;
    OutButton.Caption="Offer my slot after this fight";
    JoinButton.bVisible=Watching && U.QueuePosition==0;
    OutButton.bVisible=!Watching && !U.bOfferingSlot;
    CancelButton.bVisible=U.QueuePosition>0 || U.bOfferingSlot;
    Explanation.Caption="You have a playing slot.";
    CancelButton.Caption="Cancel swap-out request";
    if(Watching)
    {
        Explanation.Caption="Watching only. Join the queue to play.";
        CancelButton.Caption="Leave queue";
    }
    if(U.QueuePosition>0) Explanation.Caption="Your queue position: " $ U.QueuePosition;
    if(U.bOfferingSlot) Explanation.Caption="Your slot is offered for the next substitution.";
    if(TeamButton.bVisible) Timing.Caption="Substitutions happen between rounds.";
    else Timing.Caption="Winner stays. First in queue plays the next duel.";
}
function OnClose(optional bool bCancelled) {KillTimer();Super.OnClose(bCancelled);}

function bool QueueClick(GUIComponent Sender)
{
    if(Sender==JoinButton) PlayerOwner().ConsoleCommand("mutate ZAJoin");
    else if(Sender==OutButton) PlayerOwner().ConsoleCommand("mutate ZASwapOut");
    else if(Sender==CancelButton) PlayerOwner().ConsoleCommand("mutate ZACancel");
    else if(Sender==TeamButton)
    {
        Navigate(string(class'UTComp_Menu_AimLobby'));
        return true;
    }
    else if(Sender==RotateButton)
    {
        BS_xPlayer(PlayerOwner()).CallVote(12,255,"");
        Navigate();
        return true;
    }
    RefreshQueue(None);
    return true;
}

defaultproperties
{
    Begin Object Class=GUILabel Name=PlayingLabelControl
        WinLeft=0.290
        WinWidth=0.202
        WinTop=0.271
        WinHeight=0.036
        TextColor=(R=248,G=205,B=92,A=255)
        TextFont="UT2SmallFont"
    End Object
    PlayingLabel=GUILabel'PlayingLabelControl'
    Begin Object Class=GUIListBox Name=PlayingControl
        WinLeft=0.290
        WinWidth=0.202
        WinTop=0.319
        WinHeight=0.215
        bVisibleWhenEmpty=True
    End Object
    Playing=GUIListBox'PlayingControl'
    Begin Object Class=GUILabel Name=WaitingLabelControl
        WinLeft=0.508
        WinWidth=0.202
        WinTop=0.271
        WinHeight=0.036
        TextColor=(R=248,G=205,B=92,A=255)
        TextFont="UT2SmallFont"
    End Object
    WaitingLabel=GUILabel'WaitingLabelControl'
    Begin Object Class=GUIListBox Name=WaitingControl
        WinLeft=0.508
        WinWidth=0.202
        WinTop=0.319
        WinHeight=0.215
        bVisibleWhenEmpty=True
    End Object
    Waiting=GUIListBox'WaitingControl'
    Begin Object Class=GUILabel Name=WatchingLabelControl
        WinLeft=0.726
        WinWidth=0.202
        WinTop=0.271
        WinHeight=0.036
        TextColor=(R=248,G=205,B=92,A=255)
        TextFont="UT2SmallFont"
    End Object
    WatchingLabel=GUILabel'WatchingLabelControl'
    Begin Object Class=GUIListBox Name=WatchersControl
        WinLeft=0.726
        WinWidth=0.202
        WinTop=0.319
        WinHeight=0.215
        bVisibleWhenEmpty=True
    End Object
    Watchers=GUIListBox'WatchersControl'
    OnTimer=RefreshQueue
    PageTitle="PLAYING QUEUE"
    PageSubtitle="* You     /     > Slot offered     /     First in line plays next"
    SectionIndex=8
    Begin Object Class=GUILabel Name=ExplainLabel
        Caption="Golden Frag Duel and 2v2 Aim Arena player slots"
        WinTop=0.562
        WinLeft=0.306000
        WinWidth=0.608000
        TextAlign=TXTA_Center
        WinHeight=0.031500
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
    Explanation=GUILabel'ExplainLabel'
    Begin Object Class=GUILabel Name=TimingLabel
        Caption="Swaps happen after a round in Aim Arena, or a match in Duel."
        WinTop=0.606
        WinLeft=0.306000
        WinWidth=0.608000
        TextAlign=TXTA_Center
        WinHeight=0.031500
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
    Timing=GUILabel'TimingLabel'
    Begin Object Class=GUIButton Name=JoinQueueButton
        Caption="Join queue"
        WinTop=0.672
        WinLeft=0.370000
        WinWidth=0.480000
        WinHeight=0.047250
        OnClick=QueueClick
    End Object
    JoinButton=GUIButton'JoinQueueButton'
    Begin Object Class=GUIButton Name=OutQueueButton
        Caption="Offer my slot after this fight"
        WinTop=0.672
        WinLeft=0.370000
        WinWidth=0.480000
        WinHeight=0.047250
        OnClick=QueueClick
    End Object
    OutButton=GUIButton'OutQueueButton'
    Begin Object Class=GUIButton Name=CancelQueueButton
        Caption="Cancel my queue / swap-out request"
        WinTop=0.672
        WinLeft=0.370000
        WinWidth=0.480000
        WinHeight=0.047250
        OnClick=QueueClick
    End Object
    CancelButton=GUIButton'CancelQueueButton'
    Begin Object Class=GUIButton Name=SwitchAimTeamButton
        Caption="Team lobby (Aim Arena)"
        WinTop=0.744
        WinLeft=0.370000
        WinWidth=0.480000
        WinHeight=0.047250
        OnClick=QueueClick
    End Object
    TeamButton=GUIButton'SwitchAimTeamButton'
    Begin Object Class=GUIButton Name=RotateWinnerButton
        Caption="Call vote: winner sits out next duel"
        WinTop=0.744
        WinLeft=0.370000
        WinWidth=0.480000
        WinHeight=0.047250
        OnClick=QueueClick
    End Object
    RotateButton=GUIButton'RotateWinnerButton'
}
