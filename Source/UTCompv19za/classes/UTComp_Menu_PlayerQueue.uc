class UTComp_Menu_PlayerQueue extends UTComp_Menu_MainMenu;

var automated GUIButton JoinButton,OutButton,CancelButton,TeamButton;
var automated GUILabel Explanation,Timing;

function InitComponent(GUIController MyController,GUIComponent MyOwner)
{
    local ZA_AimLobby Lobby;
    Super.InitComponent(MyController,MyOwner);
    foreach PlayerOwner().DynamicActors(class'ZA_AimLobby',Lobby) break;
    TeamButton.bVisible=Lobby!=None;
    RefreshQueue(None);
    SetTimer(0.35,true);
}

function RefreshQueue(GUIComponent Sender)
{
    local UTComp_PRI U;
    local bool Watching;
    U=BS_xPlayer(PlayerOwner()).UTCompPRI;
    if(U==None || PlayerOwner().PlayerReplicationInfo==None) return;
    Watching=PlayerOwner().PlayerReplicationInfo.bOnlySpectator;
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
    RefreshQueue(None);
    return true;
}

defaultproperties
{
    OnTimer=RefreshQueue
    PageTitle="PLAYING QUEUE"
    PageSubtitle="Manage your slot without interrupting the current fight"
    SectionIndex=8
    Begin Object Class=GUILabel Name=ExplainLabel
        Caption="Golden Frag Duel and 2v2 Aim Arena player slots"
        WinTop=0.344500
        WinLeft=0.306000
        WinWidth=0.608000
        TextAlign=TXTA_Center
        WinHeight=0.031500
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
    Explanation=GUILabel'ExplainLabel'
    Begin Object Class=GUILabel Name=TimingLabel
        Caption="Swaps happen after a round in Aim Arena, or a match in Duel."
        WinTop=0.418000
        WinLeft=0.306000
        WinWidth=0.608000
        TextAlign=TXTA_Center
        WinHeight=0.031500
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
    Timing=GUILabel'TimingLabel'
    Begin Object Class=GUIButton Name=JoinQueueButton
        Caption="Join queue"
        WinTop=0.512500
        WinLeft=0.370000
        WinWidth=0.480000
        WinHeight=0.047250
        OnClick=QueueClick
    End Object
    JoinButton=GUIButton'JoinQueueButton'
    Begin Object Class=GUIButton Name=OutQueueButton
        Caption="Player: offer my slot after this fight"
        WinTop=0.586000
        WinLeft=0.370000
        WinWidth=0.480000
        WinHeight=0.047250
        OnClick=QueueClick
    End Object
    OutButton=GUIButton'OutQueueButton'
    Begin Object Class=GUIButton Name=CancelQueueButton
        Caption="Cancel my queue / swap-out request"
        WinTop=0.659500
        WinLeft=0.370000
        WinWidth=0.480000
        WinHeight=0.047250
        OnClick=QueueClick
    End Object
    CancelButton=GUIButton'CancelQueueButton'
    Begin Object Class=GUIButton Name=SwitchAimTeamButton
        Caption="Team lobby (Aim Arena)"
        WinTop=0.733000
        WinLeft=0.370000
        WinWidth=0.480000
        WinHeight=0.047250
        OnClick=QueueClick
    End Object
    TeamButton=GUIButton'SwitchAimTeamButton'
}
