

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

var automated GUIButton bu_adren,RestoreButton;
var automated GUIComboBox RestoreGroup;
var automated GUILabel RestoreTitle;
var int ConfirmGroup;
var float ConfirmUntil;

var automated moComboBox co_CrosshairScale;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    super.InitComponent(MyController,MyOwner);

    RestoreGroup.ReadOnly(true);
    RestoreGroup.AddItem("Hitsounds");
    RestoreGroup.AddItem("Scoreboard");
    RestoreGroup.AddItem("Team overlay");
    RestoreGroup.AddItem("Demo and screenshot");
    RestoreGroup.AddItem("Adrenaline combos");
    RestoreGroup.AddItem("Skin and model display");
    RestoreGroup.SetIndex(0);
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

function RefreshShell()
{
    Super.RefreshShell();
    if(RestoreButton==None || RestoreGroup==None) return;
    if(ConfirmGroup!=RestoreGroup.GetIndex() || PlayerOwner().Level.TimeSeconds>=ConfirmUntil)
    {
        ConfirmUntil=0;
        RestoreButton.Caption="Restore defaults";
        RestoreTitle.Caption="Restore one section";
    }
}

function RestoreSection(int Section)
{
    local BS_xPlayer P;
    P=BS_xPlayer(PlayerOwner());
    if(P==None || Settings==None) return;
    switch(Section)
    {
        case 0:
            Settings.bEnableHitSounds=class'UTComp_Settings'.default.bEnableHitSounds;
            Settings.bCPMAStyleHitsounds=class'UTComp_Settings'.default.bCPMAStyleHitsounds;
            Settings.HitSoundVolume=class'UTComp_Settings'.default.HitSoundVolume;
            Settings.CPMAPitchModifier=class'UTComp_Settings'.default.CPMAPitchModifier;
            Settings.EnemySound=class'UTComp_Settings'.default.EnemySound;
            Settings.FriendlySound=class'UTComp_Settings'.default.FriendlySound;
            P.LoadedEnemySound=None; P.LoadedFriendlySound=None;
            break;
        case 1:
            Settings.bUseDefaultScoreBoard=class'UTComp_Settings'.default.bUseDefaultScoreBoard;
            class'UTComp_ScoreBoard'.default.bDrawStats=true;
            class'UTComp_ScoreBoard'.default.bDrawPickups=true;
            class'UTComp_ScoreBoard'.static.StaticSaveConfig();
            P.SetBStats(true);
            ch_UseScoreboard.Checked(true);
            ch_WepStats.Checked(true);
            ch_PickupStats.Checked(true);
            break;
        case 2:
            Settings.bShowSelfInTeamOverlay=class'UTComp_Settings'.default.bShowSelfInTeamOverlay;
            P.SetShowSelf(true);
            class'UTComp_Overlay'.default.OverlayEnabled=true;
            if(P.Overlay!=None) P.Overlay.OverlayEnabled=class'UTComp_Overlay'.default.OverlayEnabled;
            class'UTComp_Overlay'.default.bDrawIcons=true;
            if(P.Overlay!=None) P.Overlay.bDrawIcons=class'UTComp_Overlay'.default.bDrawIcons;
            class'UTComp_Overlay'.default.VertPosition=0.07;
            if(P.Overlay!=None) P.Overlay.VertPosition=class'UTComp_Overlay'.default.VertPosition;
            class'UTComp_Overlay'.default.HorizPosition=0.003;
            if(P.Overlay!=None) P.Overlay.HorizPosition=class'UTComp_Overlay'.default.HorizPosition;
            class'UTComp_Overlay'.default.theFontSize=-5;
            if(P.Overlay!=None) P.Overlay.theFontSize=class'UTComp_Overlay'.default.theFontSize;
            class'UTComp_Overlay'.default.BGColor=class'Canvas'.static.MakeColor(10,10,10,155);
            if(P.Overlay!=None) P.Overlay.BGColor=class'UTComp_Overlay'.default.BGColor;
            class'UTComp_Overlay'.default.InfoTextColor=class'Canvas'.static.MakeColor(255,255,255);
            if(P.Overlay!=None) P.Overlay.InfoTextColor=class'UTComp_Overlay'.default.InfoTextColor;
            class'UTComp_Overlay'.default.LocTextColor=class'Canvas'.static.MakeColor(155,155,155);
            if(P.Overlay!=None) P.Overlay.LocTextColor=class'UTComp_Overlay'.default.LocTextColor;
            class'UTComp_Overlay'.static.StaticSaveConfig();
            break;
        case 3:
            Settings.bEnableUTCompAutoDemorec=class'UTComp_Settings'.default.bEnableUTCompAutoDemorec;
            Settings.bEnableAutoScreenshot=class'UTComp_Settings'.default.bEnableAutoScreenshot;
            Settings.DemoRecordingMask=class'UTComp_Settings'.default.DemoRecordingMask;
            Settings.ScreenShotMask=class'UTComp_Settings'.default.ScreenShotMask;
            break;
        case 4:
            Settings.bDisableSpeed=class'UTComp_Settings'.default.bDisableSpeed;
            Settings.bDisableBooster=class'UTComp_Settings'.default.bDisableBooster;
            Settings.bDisableInvis=class'UTComp_Settings'.default.bDisableInvis;
            Settings.bDisableBerserk=class'UTComp_Settings'.default.bDisableBerserk;
            break;
        case 5:
            Settings.bEnemyBasedSkins=class'UTComp_Settings'.default.bEnemyBasedSkins;
            Settings.bEnemyBasedModels=class'UTComp_Settings'.default.bEnemyBasedModels;
            Settings.ClientSkinModeRedTeammate=class'UTComp_Settings'.default.ClientSkinModeRedTeammate;
            Settings.ClientSkinModeBlueEnemy=class'UTComp_Settings'.default.ClientSkinModeBlueEnemy;
            Settings.PreferredSkinColorRedTeammate=class'UTComp_Settings'.default.PreferredSkinColorRedTeammate;
            Settings.PreferredSkinColorBlueEnemy=class'UTComp_Settings'.default.PreferredSkinColorBlueEnemy;
            Settings.BlueEnemyUTCompSkinColor=class'UTComp_Settings'.default.BlueEnemyUTCompSkinColor;
            Settings.RedTeammateUTCompSkinColor=class'UTComp_Settings'.default.RedTeammateUTCompSkinColor;
            Settings.bBlueEnemyModelsForced=class'UTComp_Settings'.default.bBlueEnemyModelsForced;
            Settings.bRedTeammateModelsForced=class'UTComp_Settings'.default.bRedTeammateModelsForced;
            Settings.BlueEnemyModelName=class'UTComp_Settings'.default.BlueEnemyModelName;
            Settings.RedTeammateModelName=class'UTComp_Settings'.default.RedTeammateModelName;
            Settings.bEnableDarkSkinning=class'UTComp_Settings'.default.bEnableDarkSkinning;
            P.ReSkinAll();
            break;
        default: return;
    }
    SaveSettings();
    P.ClientMessage(RestoreGroup.GetText() $ " defaults restored.");
}

function bool InternalOnClick(GUIComponent C)
{
    if(C==RestoreButton)
    {
        if(ConfirmGroup==RestoreGroup.GetIndex() && PlayerOwner().Level.TimeSeconds<ConfirmUntil)
        {
            RestoreSection(ConfirmGroup);
            ConfirmUntil=0;
        }
        else
        {
            ConfirmGroup=RestoreGroup.GetIndex();
            ConfirmUntil=PlayerOwner().Level.TimeSeconds+5;
            RestoreTitle.Caption="Reset selected section?";
            RestoreButton.Caption="Confirm reset";
        }
        return true;
    }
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

    Begin Object Class=GUILabel Name=RestoreTitleControl
        WinLeft=0.656
        WinTop=0.641
        WinWidth=0.275
        WinHeight=0.043
        Caption="Restore one section"
        TextFont="UT2SmallFont"
        TextColor=(R=248,G=205,B=92,A=255)
    End Object
    RestoreTitle=GUILabel'RestoreTitleControl'
    Begin Object Class=GUIComboBox Name=RestoreGroupControl
        WinLeft=0.656
        WinTop=0.686
        WinWidth=0.275
        WinHeight=0.043
    End Object
    RestoreGroup=GUIComboBox'RestoreGroupControl'
    Begin Object Class=GUIButton Name=RestoreButtonControl
        WinLeft=0.656
        WinTop=0.746
        WinWidth=0.275
        WinHeight=0.043
        Caption="Restore defaults"
        OnClick=InternalOnClick
    End Object
    RestoreButton=GUIButton'RestoreButtonControl'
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
