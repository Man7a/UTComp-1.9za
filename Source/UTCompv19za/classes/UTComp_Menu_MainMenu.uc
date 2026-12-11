class UTComp_Menu_MainMenu extends PopupPageBase;

#exec TEXTURE IMPORT NAME=ZA_MenuArena FILE=Textures/ZA_MenuArena.tga GROUP=Interface MIPS=OFF DXT=1

var automated array<GUIButton> UTCompMenuButtons;
var automated GUIButton ShellReady,ShellNotReady,ShellClose,AppearanceSkins,AppearanceNames;
var automated GUILabel ShellBrand,ShellSection,ShellHeading,ShellSubtitle,ShellSettingsLabel,ShellStatus,ShellHint;
var UTComp_Settings Settings;
var UTComp_HUDSettings HUDSettings;
var string PageTitle,PageSubtitle;
var int SectionIndex;
var bool bSavedFixedMouseSize,bOwnsCursorPreference;

simulated function SaveSettings() { if(Settings!=None) Settings.SaveConfig(); }
simulated function SaveHUDSettings() { if(HUDSettings!=None) HUDSettings.SaveConfig(); }

function InitComponent(GUIController MyController,GUIComponent MyOwner)
{
    local int I;
    Super.InitComponent(MyController,MyOwner);
    if(BS_xPlayer(PlayerOwner())!=None)
    {
        Settings=BS_xPlayer(PlayerOwner()).Settings;
        HUDSettings=BS_xPlayer(PlayerOwner()).HUDSettings;
    }
    ShellHeading.Caption=PageTitle;
    ShellSubtitle.Caption=PageSubtitle;
    for(I=0;I<UTCompMenuButtons.Length;I++)
        if(ZA_MenuNavButton(UTCompMenuButtons[I])!=None)
            ZA_MenuNavButton(UTCompMenuButtons[I]).bSelected=I==SectionIndex;
    AppearanceSkins.bVisible=false;
    AppearanceNames.bVisible=false;
    ZA_MenuNavButton(AppearanceSkins).bSelected=IsA('UTComp_Menu_BrightSkins');
    ZA_MenuNavButton(AppearanceNames).bSelected=IsA('UTComp_Menu_ColorNames');
}

event Opened(GUIComponent Sender)
{
    Super.Opened(Sender);
    // Disable the stock hover-size animation only while this menu is open.
    // Keep the player's normal menu preference intact across page replacement.
    if(!bOwnsCursorPreference)
    {
        bSavedFixedMouseSize=Controller.bFixedMouseSize;
        bOwnsCursorPreference=true;
    }
    Controller.bFixedMouseSize=true;
}

function SetControlEnabled(GUIComponent C,bool B)
{
    if(B && C.MenuState==MSAT_Disabled) C.EnableMe();
    else if(!B && C.MenuState!=MSAT_Disabled) C.DisableMe();
}

function RefreshShell()
{
    local BS_xPlayer P;
    local UTComp_PRI U;
    local bool Warmup,TeamGame;
    P=BS_xPlayer(PlayerOwner());
    if(P==None || P.PlayerReplicationInfo==None) return;
    Warmup=P.uWarmup!=None && P.uWarmup.bInWarmup;
    TeamGame=P.GameReplicationInfo!=None && P.GameReplicationInfo.bTeamGame;
    ShellReady.Caption="READY"; ShellNotReady.Caption="NOT READY";
    ShellReady.bVisible=true; ShellNotReady.bVisible=true;
    ShellHint.Caption="";
    if(P.PlayerReplicationInfo.bOnlySpectator)
    {
        ShellStatus.Caption="You are spectating";
        ShellHint.Caption="Use the lobby to join or manage your playing slot.";
        ShellReady.Caption="COACH RED"; ShellNotReady.Caption="COACH BLUE";
        ShellReady.bVisible=TeamGame; ShellNotReady.bVisible=TeamGame;
        SetControlEnabled(ShellReady,TeamGame); SetControlEnabled(ShellNotReady,TeamGame);
    }
    else
    {
        U=class'UTComp_Util'.static.GetUTCompPRIFor(P);
        SetControlEnabled(ShellReady,Warmup); SetControlEnabled(ShellNotReady,Warmup);
        if(!Warmup) ShellStatus.Caption="Match in progress";
        else if(U!=None && U.bIsReady) ShellStatus.Caption="You are ready";
        else ShellStatus.Caption="You are not ready";
        if(Warmup) ShellHint.Caption="Choose your setup, then ready up.";
        ZA_MenuNavButton(ShellReady).bSelected=Warmup && U!=None && U.bIsReady;
        ZA_MenuNavButton(ShellNotReady).bSelected=Warmup && U!=None && !U.bIsReady;
    }
}

function FillShell(Canvas C,float X,float Y,float W,float H,byte R,byte G,byte B,byte A)
{
    C.SetDrawColor(R,G,B,A);
    C.SetPos(X*C.SizeX,Y*C.SizeY);
    C.DrawTile(Texture'Engine.WhiteSquareTexture',W*C.SizeX,H*C.SizeY,0,0,1,1);
}

function DrawShell(Canvas C)
{
    local Color OldColor;
    local byte OldStyle;
    local float OldX,OldY,PaneAspect,SceneWidth,SceneHeight;
    OldColor=C.DrawColor; OldStyle=C.Style; OldX=C.CurX; OldY=C.CurY;
    PaneAspect=(C.SizeX*0.671)/(C.SizeY*0.694);
    SceneWidth=1024*FMin(1.0,PaneAspect/(1672.0/941.0));
    SceneHeight=512*FMin(1.0,(1672.0/941.0)/PaneAspect);
    C.Style=5;
    // A quiet, solid centre keeps the arena behind the menu from obscuring controls.
    FillShell(C,0.052,0.067,0.896,0.853,7,27,46,235);
    // The backdrop belongs to the content pane. Keep the sidebar, headers and
    // ready controls on their solid surfaces, with a navy scrim under the text.
    C.SetDrawColor(185,203,220,255);
    C.SetPos(C.SizeX*0.27,C.SizeY*0.14);
    C.DrawTile(Texture'ZA_MenuArena',C.SizeX*0.671,C.SizeY*0.694,
        (1024-SceneWidth)*0.5,(512-SceneHeight)*0.5,SceneWidth,SceneHeight);
    FillShell(C,0.27,0.14,0.671,0.694,6,24,41,219);
    FillShell(C,0.055,0.139,0.205,0.775,5,21,36,220);
    FillShell(C,0.055,0.132,0.89,0.0013,90,145,180,255);
    FillShell(C,0.267,0.14,0.001,0.774,90,145,180,255);
    FillShell(C,0.283,0.837,0.65,0.0013,90,145,180,255);
    FillShell(C,0.066,0.792,0.184,0.001,90,145,180,255);
    RefreshShell();
    C.DrawColor=OldColor; C.Style=OldStyle; C.SetPos(OldX,OldY);
}

function Navigate(optional string Destination)
{
    local BS_xPlayer P;
    P=BS_xPlayer(PlayerOwner());
    if(P!=None) P.RequestMenuNavigation(self,Destination);
}

function bool ShellClick(GUIComponent C)
{
    local int I;
    if(C==ShellClose) {Navigate();return true;}
    if(C==ShellReady || C==ShellNotReady)
    {
        if(PlayerOwner().PlayerReplicationInfo.bOnlySpectator)
        {
            if(C==ShellReady) BS_xPlayer(PlayerOwner()).SpecLockRed();
            else BS_xPlayer(PlayerOwner()).SpecLockBlue();
        }
        else if(C==ShellReady) PlayerOwner().ConsoleCommand("Ready");
        else PlayerOwner().ConsoleCommand("NotReady");
        RefreshShell(); return true;
    }
    if(C==AppearanceSkins) {Navigate(string(class'UTComp_Menu_BrightSkins'));return true;}
    if(C==AppearanceNames) {Navigate(string(class'UTComp_Menu_ColorNames'));return true;}
    for(I=0;I<UTCompMenuButtons.Length;I++)
        if(C==UTCompMenuButtons[I])
        {
            switch(I)
            {
                case 0: Navigate(string(class'UTComp_Menu_BrightSkins'));break;
                case 1: Navigate(string(class'UTComp_Menu_ColorNames'));break;
                case 2: Navigate(string(class'UTComp_Menu_TeamOverlay'));break;
                case 3: Navigate(string(class'UTComp_Menu_Crosshairs'));break;
                case 4: Navigate(string(class'UTComp_Menu_Hitsounds'));break;
                case 5: Navigate(string(class'UTComp_Menu_Voting'));break;
                case 6: Navigate(string(class'UTComp_Menu_AutoDemoSS'));break;
                case 7: Navigate(string(class'UTComp_Menu_Miscellaneous'));break;
                case 8: Navigate(string(class'UTComp_Menu_OpenedMenu'));break;
                case 9: Navigate(string(class'UTComp_Menu_ServerInfo'));break;
            }
            return true;
        }
    return false;
}

function bool InternalOnClick(GUIComponent C) { return ShellClick(C); }

function OnClose(optional bool bCancelled)
{
    if(bOwnsCursorPreference && Controller!=None)
    {
        Controller.bFixedMouseSize=bSavedFixedMouseSize;
        bOwnsCursorPreference=false;
    }
    if(BS_xPlayer(PlayerOwner())!=None && PlayerOwner().GameReplicationInfo!=None && PlayerOwner().PlayerReplicationInfo!=None)
    {
        BS_xPlayer(PlayerOwner()).ReSkinAll();
        BS_xPlayer(PlayerOwner()).InitializeScoreboard();
        BS_xPlayer(PlayerOwner()).MatchHudColor();
    }
    Super.OnClose(bCancelled);
}

defaultproperties
{
    PageTitle="MATCH LOBBY"
    SectionIndex=8
    bRequire640x480=True
    bAllowedAsLast=True
    bPersistent=False
    WinLeft=0
    WinTop=0
    WinWidth=1
    WinHeight=1
    Begin Object Class=FloatingImage Name=SidebarFrame
        Image=Texture'2K4Menus.NewControls.Display99'
        ImageStyle=ISTY_Stretched
        ImageRenderStyle=MSTY_Normal
        WinLeft=0.045
        WinTop=0.055
        WinWidth=0.91
        WinHeight=0.88
        bBoundToParent=False
        bScaleToParent=False
        RenderWeight=0.01
        DropShadowX=0
        DropShadowY=0
        OnRendered=DrawShell
    End Object
    i_FrameBG=FloatingImage'SidebarFrame'
    Begin Object Class=ZA_MenuNavButton Name=Nav8
        Caption="Match lobby"
        WinLeft=0.066
        WinTop=0.164
        WinWidth=0.184
        WinHeight=0.052
        OnClick=ShellClick
    End Object
    UTCompMenuButtons(8)=ZA_MenuNavButton'Nav8'
    Begin Object Class=ZA_MenuNavButton Name=Nav5
        Caption="Voting"
        WinLeft=0.066
        WinTop=0.225
        WinWidth=0.184
        WinHeight=0.052
        OnClick=ShellClick
    End Object
    UTCompMenuButtons(5)=ZA_MenuNavButton'Nav5'
    Begin Object Class=ZA_MenuNavButton Name=Nav0
        Caption="Skins / models"
        WinLeft=0.066
        WinTop=0.34
        WinWidth=0.184
        WinHeight=0.05
        OnClick=ShellClick
    End Object
    UTCompMenuButtons(0)=ZA_MenuNavButton'Nav0'
    Begin Object Class=ZA_MenuNavButton Name=Nav1
        Caption="Coloured names"
        WinLeft=0.066
        WinTop=0.40
        WinWidth=0.184
        WinHeight=0.05
        OnClick=ShellClick
    End Object
    UTCompMenuButtons(1)=ZA_MenuNavButton'Nav1' 
    Begin Object Class=ZA_MenuNavButton Name=Nav3
        Caption="Crosshairs"
        WinLeft=0.066
        WinTop=0.46
        WinWidth=0.184
        WinHeight=0.05
        OnClick=ShellClick
    End Object
    UTCompMenuButtons(3)=ZA_MenuNavButton'Nav3'
    Begin Object Class=ZA_MenuNavButton Name=Nav4
        Caption="Hitsounds"
        WinLeft=0.066
        WinTop=0.52
        WinWidth=0.184
        WinHeight=0.05
        OnClick=ShellClick
    End Object
    UTCompMenuButtons(4)=ZA_MenuNavButton'Nav4'
    Begin Object Class=ZA_MenuNavButton Name=Nav2
        Caption="Team overlay"
        WinLeft=0.066
        WinTop=0.58
        WinWidth=0.184
        WinHeight=0.05
        OnClick=ShellClick
    End Object
    UTCompMenuButtons(2)=ZA_MenuNavButton'Nav2'
    Begin Object Class=ZA_MenuNavButton Name=Nav6
        Caption="Demos / screenshots"
        WinLeft=0.066
        WinTop=0.64
        WinWidth=0.184
        WinHeight=0.05
        OnClick=ShellClick
    End Object
    UTCompMenuButtons(6)=ZA_MenuNavButton'Nav6'
    Begin Object Class=ZA_MenuNavButton Name=Nav7
        Caption="Miscellaneous"
        WinLeft=0.066
        WinTop=0.7
        WinWidth=0.184
        WinHeight=0.05
        OnClick=ShellClick
    End Object
    UTCompMenuButtons(7)=ZA_MenuNavButton'Nav7'
    Begin Object Class=ZA_MenuNavButton Name=Nav9
        Caption="Server info"
        WinLeft=0.066
        WinTop=0.815
        WinWidth=0.184
        WinHeight=0.052
        OnClick=ShellClick
    End Object
    UTCompMenuButtons(9)=ZA_MenuNavButton'Nav9'
    Begin Object Class=ZA_MenuNavButton Name=ShellReadyControl
        Caption="READY"
        WinLeft=0.675
        WinTop=0.859
        WinWidth=0.122
        WinHeight=0.047
        OnClick=ShellClick
    End Object
    ShellReady=ZA_MenuNavButton'ShellReadyControl'
    Begin Object Class=ZA_MenuNavButton Name=ShellNotReadyControl
        Caption="NOT READY"
        WinLeft=0.809
        WinTop=0.859
        WinWidth=0.122
        WinHeight=0.047
        OnClick=ShellClick
    End Object
    ShellNotReady=ZA_MenuNavButton'ShellNotReadyControl'
    Begin Object Class=ZA_MenuNavButton Name=ShellCloseControl
        Caption="ESC  Close"
        WinLeft=0.828
        WinTop=0.082
        WinWidth=0.105
        WinHeight=0.035
        OnClick=ShellClick
    End Object
    ShellClose=ZA_MenuNavButton'ShellCloseControl'
    Begin Object Class=ZA_MenuNavButton Name=AppearanceSkinsControl
        Caption="Skins / models"
        WinLeft=0.29
        WinTop=0.247
        WinWidth=0.2
        WinHeight=0.036
        OnClick=ShellClick
    End Object
    AppearanceSkins=ZA_MenuNavButton'AppearanceSkinsControl'
    Begin Object Class=ZA_MenuNavButton Name=AppearanceNamesControl
        Caption="Coloured names"
        WinLeft=0.505
        WinTop=0.247
        WinWidth=0.2
        WinHeight=0.036
        OnClick=ShellClick
    End Object
    AppearanceNames=ZA_MenuNavButton'AppearanceNamesControl'
    Begin Object Class=GUILabel Name=ShellBrandControl
        Caption="UTComp 1.9za"
        WinLeft=0.072
        WinTop=0.082
        WinWidth=0.23
        WinHeight=0.035
        TextColor=(R=240,G=205,B=80,A=255)
        TextFont="UT2MenuFont"
    End Object
    ShellBrand=GUILabel'ShellBrandControl'
    Begin Object Class=GUILabel Name=ShellSectionControl
        Caption="PLAYER SETTINGS"
        WinLeft=0.076
        WinTop=0.303
        WinWidth=0.174
        WinHeight=0.03
        TextColor=(R=165,G=190,B=210,A=255)
        TextFont="UT2SmallFont"
    End Object
    ShellSection=GUILabel'ShellSectionControl'
    Begin Object Class=GUILabel Name=ShellHeadingControl
        Caption=""
        WinLeft=0.29
        WinTop=0.167
        WinWidth=0.63
        WinHeight=0.04
        TextColor=(R=240,G=205,B=80,A=255)
        TextFont="UT2MenuFont"
    End Object
    ShellHeading=GUILabel'ShellHeadingControl'
    Begin Object Class=GUILabel Name=ShellSubtitleControl
        Caption=""
        WinLeft=0.29
        WinTop=0.211
        WinWidth=0.63
        WinHeight=0.028
        TextColor=(R=200,G=215,B=230,A=255)
        TextFont="UT2SmallFont"
    End Object
    ShellSubtitle=GUILabel'ShellSubtitleControl'
    Begin Object Class=GUILabel Name=ShellStatusControl
        Caption=""
        WinLeft=0.294
        WinTop=0.853
        WinWidth=0.37
        WinHeight=0.028
        TextColor=(R=240,G=205,B=80,A=255)
        TextFont="UT2SmallFont"
    End Object
    ShellStatus=GUILabel'ShellStatusControl'
    Begin Object Class=GUILabel Name=ShellHintControl
        Caption=""
        WinLeft=0.294
        WinTop=0.887
        WinWidth=0.37
        WinHeight=0.025
        TextColor=(R=180,G=200,B=220,A=255)
        TextFont="UT2SmallFont"
    End Object
    ShellHint=GUILabel'ShellHintControl'
}
