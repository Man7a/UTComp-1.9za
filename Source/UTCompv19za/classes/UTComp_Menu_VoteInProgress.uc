
class UTComp_Menu_VoteInProgress extends UTComp_Menu_MainMenu;

var string DisplayedCycle;
var automated GUIListBox CycleList,RuleList;
var automated GUIButton bu_VoteYes, bu_VoteNo;
var automated GUILabel l_Vote[5];

event Opened(GUIComponent Sender)
{
     local UTComp_ServerReplicationInfo RepInfo;

     super.Opened(Sender);

     foreach PlayerOwner().DynamicActors(class'UTComp_ServerReplicationInfo', RepInfo)
         break;

     if(BS_xPlayer(PlayerOwner())==None || BS_xPlayer(PlayerOwner()).UTCompPRI==None) return;
    RefreshCycle(None); SetTimer(0.5,true);
     l_Vote[0].Caption="";
     l_Vote[1].Caption="A vote has been called to";
     switch(BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID)
     {
         case 1:  l_Vote[2].Caption="change Brightskins Mode"; break;
         case 2:  l_Vote[2].Caption="change Hitsounds Mode"; break;
         case 3:  l_Vote[2].Caption="change Team Overlay Mode"; break;
         case 4:  l_Vote[2].Caption="change Warmup Mode"; break;
         case 5:  l_Vote[2].Caption="Restart The Map"; break;
         case 6:  l_Vote[2].Caption="Change Gametype"; break;
         case 7:  l_Vote[2].Caption="Change Map"; break;
         case 8:  l_Vote[2].Caption="Change Timed Overtime"; break;
         case 9:  l_Vote[2].Caption="Change Enhanced Netcode Mode"; break;
         case 10:  l_Vote[2].Caption="Change Forward Mode"; break;
         case 11:  l_Vote[2].Caption="Change Dodge Button"; break;
         case 12:  l_Vote[2].Caption="Move this duel's winner to the back of the queue"; break;
         default:  l_Vote[2].Caption=""; break;
     }
     if(BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID!=6 && BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID!=7)
     {
         switch(BS_xPlayer(PlayerOwner()).UTCompPRI.VoteSwitch)
         {
             case 0:  if(BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID==1)
                           l_Vote[3].Caption="Epic Style";
                      else if(BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID!=5)
                           l_Vote[3].Caption="Disabled";
                      else
                           l_Vote[3].Caption=""; break;
             case 1:  if(BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID==1)
                           l_Vote[3].Caption="Bright Epic Style";
                      else if(BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID==2)
                       l_Vote[3].Caption="Line Of Sight";
                      else if(BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID!=5)
                           l_Vote[3].Caption="Enabled";
                      else
                          l_Vote[3].Caption=""; break;
             case 2:  if(BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID==1)
                           l_Vote[3].Caption="UTComp Style";
                      else if(BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID==2)
                           l_Vote[3].Caption="Everywhere"; break;
             default:  l_Vote[3].Caption="";
         }
     }
     else if(BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID==6)
     {
         if(RepInfo!=None && BS_xPlayer(PlayerOwner()).UTCompPRI.VoteSwitch<ArrayCount(RepInfo.VotingNames))
             l_Vote[3].Caption="To"@RepInfo.VotingNames[BS_xPlayer(PlayerOwner()).UTCompPRI.VoteSwitch]@"On"@BS_xPlayer(PlayerOwner()).UTCompPRI.VoteOptions;
         else l_Vote[3].Caption="";
     }
     else if(BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID==7)
     {
         if(RepInfo!=None && BS_xPlayer(PlayerOwner()).UTCompPRI.VoteSwitch<ArrayCount(RepInfo.VotingNames))
             l_Vote[3].Caption="To"@BS_xPlayer(PlayerOwner()).UTCompPRI.VoteOptions;
         else l_Vote[3].Caption="";
     }
    l_Vote[4].Caption="";
    RuleList.bVisible=BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID==6;
    if(RuleList.bVisible) ShowRules(BS_xPlayer(PlayerOwner()).UTCompPRI);
}

function ShowRules(UTComp_PRI U)
{
    local string Options;
    Options=U.VoteOptions2;
    l_Vote[0].Caption=Mid(l_Vote[3].Caption,3);
    l_Vote[0].WinTop=0.282;
    l_Vote[1].Caption="";
    l_Vote[2].Caption="";
    l_Vote[3].Caption="";
    RuleList.List.Clear();
    RuleList.List.Add("Player limit    " $ U.VoteSwitch2);
    if(Options=="") { RuleList.List.Add("Server preset"); return; }
    if(int(class'GameInfo'.static.ParseOption(Options,"TimeLimit"))==0) RuleList.List.Add("Time limit    Unlimited");
    else RuleList.List.Add("Time limit    " $ class'GameInfo'.static.ParseOption(Options,"TimeLimit") $ " min");
    if(int(class'GameInfo'.static.ParseOption(Options,"GoalScore"))>0)
        RuleList.List.Add("Score to win    " $ class'GameInfo'.static.ParseOption(Options,"GoalScore"));
    RuleList.List.Add("Weapon Balance    " $ StateText(Options,"AirborneBalance"));
    RuleList.List.Add("Double damage    " $ StateText(Options,"DoubleDamage"));
    RuleList.List.Add("Adrenaline    " $ StateText(Options,"Adren",true));
    RuleList.List.Add("Super weapons    " $ StateText(Options,"SuperWeps",true));
    RuleList.List.Add("Weapon stay    " $ StateText(Options,"WeaponStay"));
    RuleList.List.Add("Spawn grenades    " $ class'GameInfo'.static.ParseOption(Options,"GrenadesOnSpawn"));
    RuleList.List.Add("Overtime    " $ class'GameInfo'.static.ParseOption(Options,"TimedOverTimeLength"));
}

function string StateText(string Options,string Key,optional bool Inverted)
{
    if((class'GameInfo'.static.ParseOption(Options,Key)~="true")!=Inverted) return "On";
    return "Off";
}

function RefreshCycle(GUIComponent Sender)
{
    local array<string> Maps;
    local string Cycle;
    local int I;
    if(BS_xPlayer(PlayerOwner())==None || BS_xPlayer(PlayerOwner()).UTCompPRI==None) return;
    Cycle=BS_xPlayer(PlayerOwner()).UTCompPRI.GetVoteCycle();
    CycleList.bVisible=Cycle!="" && BS_xPlayer(PlayerOwner()).UTCompPRI.CurrentVoteID==6;
    if(!CycleList.bVisible || DisplayedCycle==Cycle) return;
    DisplayedCycle=Cycle;
    CycleList.List.Clear();
    Split(Cycle,",",Maps);
    for(I=0;I<Maps.Length;I++) CycleList.List.Add((I+1) $ ". " $ Maps[I]);
}
function OnClose(optional bool bCancelled) {KillTimer();Super.OnClose(bCancelled);}

function bool InternalOnClick( GUIComponent Sender )
{

    switch (Sender)
    {
        case bu_VoteYes:  BS_xPlayer(PlayerOwner()).VoteYes();
                          Navigate(); break;
        case bu_VoteNo:  BS_xPlayer(PlayerOwner()).VoteNo();
                         Navigate(); break;
    }
    return super.InternalOnClick(Sender);
}

defaultproperties
{
    PageTitle="VOTE IN PROGRESS"
    PageSubtitle="Review the proposal and cast your vote"
    SectionIndex=5
    OnTimer=RefreshCycle
    Begin Object Class=GUIListBox Name=RuleControl
        WinLeft=0.29
        WinTop=0.352
        WinWidth=0.395
        WinHeight=0.236
        bVisible=False
    End Object
    RuleList=GUIListBox'RuleControl'
    Begin Object Class=GUIListBox Name=CycleControl
        WinLeft=0.700
        WinTop=0.320
        WinWidth=0.228
        WinHeight=0.26
        bVisible=False
        Hint="Voted map cycle, in play order"
    End Object
    CycleList=GUIListBox'CycleControl' 
     Begin Object Class=GUIButton Name=VoteYesButton
         Caption="Vote Yes"
         WinTop=0.617062
         WinLeft=0.451250
         WinWidth=0.128750
         WinHeight=0.084000
         OnClick=UTComp_Menu_VoteInProgress.InternalOnClick
         OnKeyEvent=VoteYesButton.InternalOnKeyEvent
     End Object
     bu_VoteYes=GUIButton'UTComp_Menu_VoteInProgress.VoteYesButton'

     Begin Object Class=GUIButton Name=votenoButton
         Caption="Vote No"
         WinTop=0.617062
         WinLeft=0.633751
         WinWidth=0.128750
         WinHeight=0.084000
         OnClick=UTComp_Menu_VoteInProgress.InternalOnClick
         OnKeyEvent=votenoButton.InternalOnKeyEvent
     End Object
     bu_VoteNo=GUIButton'UTComp_Menu_VoteInProgress.votenoButton'

     Begin Object Class=GUILabel Name=VoteLabel0
         TextAlign=TXTA_Center
         TextColor=(B=0,G=200,R=230)
         WinTop=0.313000
         Caption="Vote in progress"
         WinLeft=0.290000
         WinWidth=0.400000
         WinHeight=0.031500
     End Object
     l_Vote(0)=GUILabel'UTComp_Menu_VoteInProgress.VoteLabel0'

     Begin Object Class=GUILabel Name=VoteLabel1
         TextAlign=TXTA_Center
         TextColor=(B=255,G=255,R=255)
         WinTop=0.365500
         WinLeft=0.290000
         WinWidth=0.400000
         WinHeight=0.031500
     End Object
     l_Vote(1)=GUILabel'UTComp_Menu_VoteInProgress.VoteLabel1'

     Begin Object Class=GUILabel Name=VoteLabel2
         TextAlign=TXTA_Center
         TextColor=(B=255,G=255,R=255)
         WinTop=0.418000
         WinLeft=0.290000
         WinWidth=0.400000
         WinHeight=0.031500
     End Object
     l_Vote(2)=GUILabel'UTComp_Menu_VoteInProgress.VoteLabel2'

     Begin Object Class=GUILabel Name=VoteLabel3
         TextAlign=TXTA_Center
         TextColor=(B=255,G=255,R=255)
         WinTop=0.470500
         WinLeft=0.290000
         WinWidth=0.400000
         WinHeight=0.031500
     End Object
     l_Vote(3)=GUILabel'UTComp_Menu_VoteInProgress.VoteLabel3'

      Begin Object Class=GUILabel Name=VoteLabel4
         TextAlign=TXTA_Center
         TextColor=(B=255,G=255,R=255)
         WinTop=0.523000
         WinLeft=0.290000
         WinWidth=0.400000
         WinHeight=0.031500
     End Object
     l_Vote(4)=GUILabel'UTComp_Menu_VoteInProgress.VoteLabel4'

}
