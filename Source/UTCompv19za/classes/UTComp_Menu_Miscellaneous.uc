

class UTComp_Menu_Miscellaneous extends UTComp_Menu_MainMenu;

var automated GUILabel l_ScoreboardTitle;
var automated GUILabel l_InfoTitle;
var automated GUILabel l_GenericTitle;
var automated GUILabel l_CrossScale;
var automated GUILabel l_NewNet;
var automated GUIImage DodgePanel, DodgeCommandBackground;
var automated GUILabel DodgeTitle, DodgeIntro, DodgeCommand, DodgeKeyHint, DodgeUseHint, DodgeVoteHint;
var automated GUILabel DodgeForwardHint, DodgeWallHint;


var automated moCheckBox ch_UseScoreBoard;
var automated moCheckBox ch_WepStats;
var automated moCheckBox ch_PickupStats;
var automated moCheckBox ch_FootSteps;
var automated moCheckBox ch_MatchHudColor;
var automated moCheckBox ch_UseEyeHeightAlgo;
var automated moCheckBox ch_UseNewNet;
var automated moNumericEdit ne_NetUpdateRate;

var automated GUIButton bu_adren;

var automated moComboBox co_CrosshairScale;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    super.InitComponent(MyController,MyOwner);

    ch_UseScoreboard.Checked(!Settings.bUseDefaultScoreboard);
    ch_WepStats.Checked(class'UTComp_Scoreboard'.default.bDrawStats);
    ch_PickupStats.Checked(class'UTComp_Scoreboard'.default.bDrawPickups);
    ch_FootSteps.Checked(class'UTComp_xPawn'.default.bPlayOwnFootSteps);
    ch_MatchHudColor.Checked(HUDSettings.bMatchHudColor);
    ch_UseEyeHeightAlgo.Checked(Settings.bUseNewEyeHeightAlgorithm);
    ch_UseNewNet.Checked(Settings.bEnableEnhancedNetCode);
    ne_NetUpdateRate.SetValue(Settings.DesiredNetUpdateRate);
}

function InternalOnChange( GUIComponent C )
{
    switch(C)
    {
        case ch_UseScoreboard: Settings.bUseDefaultScoreboard=!ch_UseScoreBoard.IsChecked(); break;
        case ch_WepStats:  class'UTComp_Scoreboard'.default.bDrawStats=ch_WepStats.IsChecked();
                           BS_xPlayer(PlayerOwner()).SetBStats(class'UTComp_Scoreboard'.default.bDrawStats);break;
        case ch_PickupStats:  class'UTComp_Scoreboard'.default.bDrawPickups=ch_PickupStats.IsChecked(); break;
        case ch_FootSteps: class'UTComp_xPawn'.default.bPlayOwnFootSteps=ch_FootSteps.IsChecked(); break;
        case ch_MatchHudColor:  HUDSettings.bMatchHudColor=ch_MatchHudColor.IsChecked(); break;
        case ch_UseEyeHeightAlgo:
            Settings.bUseNewEyeHeightAlgorithm=ch_UseEyeHeightAlgo.IsChecked();
            BS_xPlayer(PlayerOwner()).SetEyeHeightAlgorithm(ch_UseEyeHeightAlgo.IsChecked());
            break;
        case ch_UseNewNet:  Settings.bEnableEnhancedNetCode=ch_UseNewNet.IsChecked();
                            BS_xPlayer(PlayerOwner()).TurnOffNetCode(); break;
        case ne_NetUpdateRate: Settings.DesiredNetUpdateRate = ne_NetUpdateRate.GetValue(); break;
    }
    class'UTComp_Overlay'.static.StaticSaveConfig();
    class'BS_xPlayer'.static.StaticSaveConfig();
    SaveSettings();
    class'UTComp_Scoreboard'.static.StaticSaveConfig();
    class'UTComp_xPawn'.static.StaticSaveConfig();
    class'UTComp_HudCDeathMatch'.Static.StaticSaveConfig();
    SaveHUDSettings();
    BS_xPlayer(PlayerOwner()).MatchHudColor();

}

function bool InternalOnClick(GUIComponent C)
{
    switch(C)
    {
        case bu_Adren:  Navigate(string(class'UTComp_Menu_AdrenMenu')); break;
    }
    return super.InternalOnClick(C);
}

function bool InternalOnKeyEvent(out byte Key, out byte State, float delta)
{
    if (Key == 0x1B)
        return false;
    return true;
}

defaultproperties
{
    PageTitle="MISCELLANEOUS"
    PageSubtitle="Scoreboard, movement and connection settings"
    SectionIndex=7

    Begin Object Class=GUIImage Name=DodgeHelpPanel
        WinLeft=0.656
        WinTop=0.250
        WinWidth=0.275
        WinHeight=0.372
        Image=Texture'Engine.WhiteSquareTexture'
        ImageStyle=ISTY_Stretched
        ImageColor=(R=17,G=43,B=64,A=255)
    End Object
    DodgePanel=GUIImage'DodgeHelpPanel'

    Begin Object Class=GUILabel Name=DodgeHelpTitle
        Caption="Dodge Key"
        TextColor=(R=230,G=200,B=0)
        WinLeft=0.670
        WinTop=0.265
        WinWidth=0.245
        WinHeight=0.040
    End Object
    DodgeTitle=GUILabel'DodgeHelpTitle'

    Begin Object Class=GUILabel Name=DodgeHelpIntro
        Caption="Open the console and enter"
        TextColor=(R=214,G=225,B=235)
        TextFont="UT2SmallFont"
        WinLeft=0.670
        WinTop=0.312
        WinWidth=0.245
        WinHeight=0.032
    End Object
    DodgeIntro=GUILabel'DodgeHelpIntro'

    Begin Object Class=GUIImage Name=DodgeHelpCommandBackground
        WinLeft=0.670
        WinTop=0.354
        WinWidth=0.247
        WinHeight=0.045
        Image=Texture'Engine.WhiteSquareTexture'
        ImageStyle=ISTY_Stretched
        ImageColor=(R=8,G=22,B=38,A=255)
    End Object
    DodgeCommandBackground=GUIImage'DodgeHelpCommandBackground'

    Begin Object Class=GUILabel Name=DodgeHelpCommand
        Caption="set input Shift UTCompDodge"
        TextColor=(R=116,G=219,B=255)
        TextFont="UT2SmallFont"
        WinLeft=0.680
        WinTop=0.354
        WinWidth=0.227
        WinHeight=0.045
    End Object
    DodgeCommand=GUILabel'DodgeHelpCommand'

    Begin Object Class=GUILabel Name=DodgeHelpKey
        Caption="Replace Shift with your key."
        TextColor=(R=214,G=225,B=235)
        TextFont="UT2SmallFont"
        WinLeft=0.670
        WinTop=0.412
        WinWidth=0.245
        WinHeight=0.032
    End Object
    DodgeKeyHint=GUILabel'DodgeHelpKey'

    Begin Object Class=GUILabel Name=DodgeHelpUse
        Caption="Hold a direction while tapping."
        TextColor=(R=214,G=225,B=235)
        TextFont="UT2SmallFont"
        WinLeft=0.670
        WinTop=0.450
        WinWidth=0.245
        WinHeight=0.032
    End Object
    DodgeUseHint=GUILabel'DodgeHelpUse'

    Begin Object Class=GUILabel Name=DodgeHelpForward
        Caption="Tap alone to go forward or"
        TextColor=(R=214,G=225,B=235)
        TextFont="UT2SmallFont"
        WinLeft=0.670
        WinTop=0.488
        WinWidth=0.245
        WinHeight=0.032
    End Object
    DodgeForwardHint=GUILabel'DodgeHelpForward'

    Begin Object Class=GUILabel Name=DodgeHelpWall
        Caption="dodge off a nearby wall."
        TextColor=(R=214,G=225,B=235)
        TextFont="UT2SmallFont"
        WinLeft=0.670
        WinTop=0.524
        WinWidth=0.245
        WinHeight=0.032
    End Object
    DodgeWallHint=GUILabel'DodgeHelpWall'

    Begin Object Class=GUILabel Name=DodgeHelpVote
        Caption="Requires Dodge Button."
        TextColor=(R=173,G=194,B=214)
        TextFont="UT2SmallFont"
        WinLeft=0.670
        WinTop=0.569
        WinWidth=0.245
        WinHeight=0.032
    End Object
    DodgeVoteHint=GUILabel'DodgeHelpVote'

    Begin Object Class=GUILabel Name=ScoreboardLabel
        Caption="Scoreboard"
        TextColor=(B=0,G=200,R=230)
        WinWidth=0.330000
        WinHeight=0.063000
        WinLeft=0.300000
        WinTop=0.250000
    End Object
    l_ScoreboardTitle=GUILabel'ScoreboardLabel'

    Begin Object Class=moCheckBox Name=ScoreboardCheck
        Caption="Use UTComp scoreboard"
        OnCreateComponent=ScoreboardCheck.InternalOnCreateComponent
        WinWidth=0.326000
        WinHeight=0.031500
        WinLeft=0.300000
        WinTop=0.292000
        OnChange=UTComp_Menu_Miscellaneous.InternalOnChange
    End Object
    ch_UseScoreBoard=moCheckBox'UTComp_Menu_Miscellaneous.ScoreboardCheck'

    Begin Object Class=moCheckBox Name=StatsCheck
        Caption="Show weapon stats"
        OnCreateComponent=StatsCheck.InternalOnCreateComponent
        WinLeft=0.300000
        WinTop=0.334000
        OnChange=UTComp_Menu_Miscellaneous.InternalOnChange
        WinWidth=0.326000
         WinHeight=0.031500
     End Object
    ch_WepStats=moCheckBox'UTComp_Menu_Miscellaneous.StatsCheck'

    Begin Object Class=moCheckBox Name=PickupCheck
        Caption="Show pickup stats"
        OnCreateComponent=PickupCheck.InternalOnCreateComponent
        WinLeft=0.300000
        WinTop=0.376000
        OnChange=UTComp_Menu_Miscellaneous.InternalOnChange
        WinWidth=0.326000
         WinHeight=0.031500
     End Object
    ch_PickupStats=moCheckBox'UTComp_Menu_Miscellaneous.PickupCheck'

    Begin Object Class=GUILabel Name=InfoLabel
        Caption="Adrenaline Combos"
        TextColor=(B=0,G=200,R=230)
        WinWidth=0.330000
        WinHeight=0.063000
        WinLeft=0.300000
        WinTop=0.418000
    End Object
    l_InfoTitle=GUILabel'UTComp_Menu_Miscellaneous.InfoLabel'

    Begin Object Class=GUIButton Name=AdrenButton
        Caption="Disable Adrenaline Combos"
        WinWidth=0.320000
        WinHeight=0.052500
        WinLeft=0.300000
        WinTop=0.460000
        OnClick=UTComp_Menu_Miscellaneous.InternalOnClick
        OnKeyEvent=AdrenButton.InternalOnKeyEvent
    End Object
    bu_adren=GUIButton'UTComp_Menu_Miscellaneous.AdrenButton'

    Begin Object Class=GUILabel Name=GenericLabel
        Caption="Generic UT2004 Settings"
        TextColor=(B=0,G=200,R=230)
        WinWidth=0.330000
        WinHeight=0.063000
        WinLeft=0.300000
        WinTop=0.502000
    End Object
    l_GenericTitle=GUILabel'UTComp_Menu_Miscellaneous.GenericLabel'

    Begin Object Class=moCheckBox Name=FootCheck
        Caption="Play own footstep sounds."
        OnCreateComponent=FootCheck.InternalOnCreateComponent
        WinWidth=0.326000
        WinHeight=0.031500
        WinLeft=0.300000
        WinTop=0.544000
        OnChange=UTComp_Menu_Miscellaneous.InternalOnChange
    End Object
    ch_FootSteps=moCheckBox'UTComp_Menu_Miscellaneous.FootCheck'

    Begin Object Class=moCheckBox Name=HudColorCheck
        Caption="Match Hud Color To Skins"
        OnCreateComponent=HudColorCheck.InternalOnCreateComponent
        WinWidth=0.326000
        WinHeight=0.031500
        WinLeft=0.300000
        WinTop=0.586000
        OnChange=UTComp_Menu_Miscellaneous.InternalOnChange
    End Object
    ch_MatchHudColor=moCheckBox'UTComp_Menu_Miscellaneous.HudColorCheck'

    Begin Object Class=moCheckBox Name=UseEyeHeightAlgoCheck
        Caption="Use New EyeHeight Algorithm"
        OnCreateComponent=HudColorCheck.InternalOnCreateComponent
        WinWidth=0.326000
        WinHeight=0.031500
        WinLeft=0.300000
        WinTop=0.628000
        OnChange=UTComp_Menu_Miscellaneous.InternalOnChange
    End Object
    ch_UseEyeHeightAlgo=moCheckBox'UTComp_Menu_Miscellaneous.UseEyeHeightAlgoCheck'

    Begin Object Class=GUILabel Name=NewNetLabel
        Caption="Net Code"
        TextColor=(B=0,G=200,R=230)
        WinWidth=0.330000
        WinHeight=0.063000
        WinLeft=0.300000
        WinTop=0.670000
    End Object
    l_NewNet=GUILabel'NewNetLabel'

    Begin Object Class=moCheckBox Name=NewNetCheck
        Caption="Enable Enhanced Netcode"
        OnCreateComponent=NewNetCheck.InternalOnCreateComponent
        WinWidth=0.326000
        WinHeight=0.031500
        WinLeft=0.300000
        WinTop=0.712000
        OnChange=UTComp_Menu_Miscellaneous.InternalOnChange
    End Object
    ch_UseNewNet=moCheckBox'UTComp_Menu_Miscellaneous.NewNetCheck'

    Begin Object Class=moNumericEdit Name=NetUpdateRate
        MinValue=30
        MaxValue=1000
        Step=5
        CaptionWidth=0.8
        Caption="Network update rate"
        OnCreateComponent=NetUpdateRate.InternalOnCreateComponent
        WinWidth=0.326000
        WinHeight=0.031500
        WinLeft=0.300000
        WinTop=0.754000
        OnChange=UTComp_Menu_Miscellaneous.InternalOnChange
    End Object
    ne_NetUpdateRate=moNumericEdit'UTComp_Menu_Miscellaneous.NetUpdateRate'
}
