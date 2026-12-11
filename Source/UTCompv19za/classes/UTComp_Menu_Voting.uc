

class UTComp_Menu_Voting extends UTComp_Menu_MainMenu;

var automated GUIButton bu_GameTypeMenu, bu_MapChangeMenu, bu_UTComp_SettingsMenu;

var automated GUILabel l_VotingLabel;

function bool InternalOnClick(GUIComponent C)
{
    switch(C)
    {
        case bu_GameTypeMenu:  Navigate(string(class'UTComp_Menu_Voting_GameType')); return true;
        case bu_MapChangeMenu:  Navigate(string(class'UTComp_Menu_Voting_Map')); return true;
        case bu_UTComp_SettingsMenu:  Navigate(string(class'UTComp_Menu_Voting_Settings')); return true;
    }
    return super.InternalOnClick(C);
}

event Opened(guicomponent sender)
{
    Super.Opened(sender);

   Blehz();
}

function Blehz()
{
        local UTComp_ServerReplicationInfo RepInfo;

    foreach PlayerOwner().DynamicActors(class'UTComp_ServerReplicationInfo', RepInfo)
         break;
    if(RepInfo==None) return;
    if((RepInfo.bEnableMapVoting==false && RepInfo.bAllowRestartVoteEvenIfMapVotingIsTurnedOff == false) || RepInfo.bEnableVoting==false)
        bu_MapChangeMenu.DisableMe();
    else
        bu_MapChangeMenu.EnableMe();
    if(RepInfo.bEnableVoting==False)
        bu_UTComp_SettingsMenu.DisableMe();
    else
        bu_UTComp_SettingsMenu.EnableMe();
    if(RepInfo.bEnableMapVoting==False || RepInfo.bEnableVoting==False || RepInfo.bEnableGameTypeVoting==False)
        bu_GameTypeMenu.DisableMe();
    else
        bu_GameTypeMenu.EnableMe();
}

defaultproperties
{
    PageTitle="VOTING"
    PageSubtitle="Choose what you would like to change"
    SectionIndex=5
     Begin Object Class=GUIButton Name=GameTypeButton
         Caption="Game mode & match settings"
		WinWidth=0.58
		WinHeight=0.085
		WinLeft=0.32
		WinTop=0.46
         OnClick=UTComp_Menu_Voting.InternalOnClick
         OnKeyEvent=GameTypeButton.InternalOnKeyEvent
     End Object
     bu_GameTypeMenu=GUIButton'UTComp_Menu_Voting.GameTypeButton'

     Begin Object Class=GUIButton Name=MapChangeButton
         Caption="Change map"
		WinWidth=0.58
		WinHeight=0.085
		WinLeft=0.32
		WinTop=0.32
         OnClick=UTComp_Menu_Voting.InternalOnClick
         OnKeyEvent=MapChangeButton.InternalOnKeyEvent
     End Object
     bu_MapChangeMenu=GUIButton'UTComp_Menu_Voting.MapChangeButton'

     Begin Object Class=GUIButton Name=UTComp_SettingsButton
         Caption="UTComp server settings"
		WinWidth=0.58
		WinHeight=0.085
		WinLeft=0.32
		WinTop=0.6
         OnClick=UTComp_Menu_Voting.InternalOnClick
         OnKeyEvent=UTComp_SettingsButton.InternalOnKeyEvent
     End Object
     bu_UTComp_SettingsMenu=GUIButton'UTComp_Menu_Voting.UTComp_SettingsButton'

     Begin Object class=GUILabel Name=DemnoHeadingLabel
        Caption="Choose a category to prepare a vote"
        TextColor=(B=0,G=200,R=230)
		WinWidth=0.58
		WinHeight=0.063000
		WinLeft=0.32
		WinTop=0.73
     End Object
     l_VotingLabel=GUILabel'DemnoHeadingLabel'

}
