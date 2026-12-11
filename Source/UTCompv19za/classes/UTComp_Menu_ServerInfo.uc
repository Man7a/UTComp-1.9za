
class UTComp_Menu_ServerInfo extends UTComp_Menu_MainMenu;

var automated array<GUILabel> l_Mode;
var automated GUIImage i_UTCompLogo;
var automated GUIButton bu_Ready, bu_NotReady;

var automated GUILabel WarmupLabel;
var automated GUINumericEdit WarmupSeconds;
var automated GUIButton SaveWarmup;
var color GoldColor;

var UTComp_ServerReplicationInfo RepInfo;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
   // local mutator mut;

    l_Mode[2].Caption=class'MutUTComp'.default.FriendlyVersionPrefix $ class'Gameinfo'.Static.MakeColorCode(GoldColor) @ class'MutUTComp'.default.FriendlyVersionNumber;


  /*  for ( mut=PlayerOwner().Level.Game.BaseMutator; mut!=None; mut=mut.NextMutator )
	if ( mut.IsA('Forward_Mutator') )
	{
         i_UTCompLogo.Image = texture'ForwardLogo';
         return;
	}
  */
	Super.InitComponent(myController,MyOwner);
}

function RandomCrap()
{
    if(RepInfo==None)
       foreach PlayerOwner().DynamicActors(class'UTComp_ServerReplicationInfo', RepInfo)
          break;

    if(RepInfo==None || PlayerOwner().PlayerReplicationInfo==None) return;
    WarmupSeconds.SetValue(RepInfo.WarmupSeconds);
    SaveWarmup.bVisible=PlayerOwner().Level.NetMode!=NM_Client || PlayerOwner().PlayerReplicationInfo.bAdmin;
    SetControlEnabled(WarmupSeconds,SaveWarmup.bVisible);
    if (RepInfo.EnableBrightSkinsMode == 1)
        l_Mode[0].Caption = class'Gameinfo'.Static.MakeColorCode(GoldColor)$"Brightskins Mode:"$class'gameinfo'.Static.MakeColorCode(WhiteColor)$"  Brightskins Disabled";
    else if (RepInfo.EnableBrightSkinsMode == 2)
        l_Mode[0].Caption = class'Gameinfo'.Static.MakeColorCode(GoldColor)$"Brightskins Mode:"$class'gameinfo'.Static.MakeColorCode(WhiteColor)$"  Bright Epic Style Skins";
    else if (RepInfo.EnableBrightSkinsMode == 3)
        l_Mode[0].Caption = class'gameinfo'.Static.MakeColorCode(GoldColor)$"Brightskins Mode:"$class'gameinfo'.Static.MakeColorCode(WhiteColor)$"  UTComp Style Skins";
    if (RepInfo.EnableHitSoundsMode == 0)
       l_Mode[1].Caption = class'gameinfo'.Static.MakeColorCode(GoldColor)$"Hitsounds Mode:"$class'gameinfo'.Static.MakeColorCode(WhiteColor)$"  Disabled";
    else if (RepInfo.EnableHitSoundsMode == 1)
       l_Mode[1].Caption = class'gameinfo'.Static.MakeColorCode(GoldColor)$"Hitsounds Mode:"$class'gameinfo'.Static.MakeColorCode(WhiteColor)$"  Line Of Sight";
    else if (RepInfo.EnableHitSoundsMode == 2)
       l_Mode[1].Caption = class'gameinfo'.Static.MakeColorCode(GoldColor)$"Hitsounds Mode:"$class'gameinfo'.Static.MakeColorCode(WhiteColor)$"  Everywhere";
    if(RepInfo.benableDoubleDamage)
       l_Mode[3].Caption =class'gameinfo'.Static.MakeColorCode(GoldColor)$"Double Damage Mode:"$class'gameinfo'.Static.MakeColorCode(WhiteColor)$" Enabled";
    else
       l_Mode[3].Caption =class'GameInfo'.Static.MakeColorCode(GoldColor)$"Double Damage Mode:"$class'GameInfo'.Static.MakeColorCode(WhiteColor)$" Disabled";
    if(RepInfo.bEnableEnhancedNetCode)
       l_Mode[5].Caption =class'gameinfo'.Static.MakeColorCode(GoldColor)$"Enhanced Netcode:"$class'gameinfo'.Static.MakeColorCode(WhiteColor)$" Enabled";
    else
       l_Mode[5].Caption =class'GameInfo'.Static.MakeColorCode(GoldColor)$"Enhanced Netcode:"$class'GameInfo'.Static.MakeColorCode(WhiteColor)$" Disabled";

   if(!PlayerOwner().PlayerReplicationInfo.bOnlySpectator)
   {
     bu_Ready.Caption="Ready";
     bu_NotReady.Caption="Not Ready";
   }
   else
   {
     bu_Ready.Caption="Coach Red";
     bu_NotReady.Caption="Coach Blue";
   }
}

event opened(GUIComponent Sender)
{
    super.Opened(Sender);
    RandomCrap();
    i_UTCompLogo.SetPosition(0.45,0.28,0.32,0.11);
    l_Mode[2].SetPosition(0.31,0.41,0.60,0.035);
    l_Mode[6].SetPosition(0.31,0.46,0.60,0.035);
    l_Mode[0].SetPosition(0.31,0.52,0.60,0.035);
    l_Mode[1].SetPosition(0.31,0.57,0.60,0.035);
    l_Mode[3].SetPosition(0.31,0.62,0.60,0.035);
    l_Mode[5].SetPosition(0.31,0.67,0.60,0.035);

    bu_Ready.bVisible=false; bu_NotReady.bVisible=false;
}

function bool InternalOnClick( GUIComponent C )
{

    if(C==SaveWarmup)
    {
        PlayerOwner().ConsoleCommand("mutate ZAWarmup " $ int(WarmupSeconds.Value));
        return true;
    }
    switch (C)
    {
      case bu_Ready:   if(PlayerOwner().IsA('BS_xPlayer'))
                           {
                              if(PlayerOwner().PlayerReplicationInfo.bOnlySpectator)
                                BS_xPlayer(PlayerOwner()).SpecLockRed();
                              else
                                BS_xPlayer(PlayerOwner()).Ready();
                           }
                           Navigate();
                           return false;

      case bu_NotReady:
                           if(PlayerOwner().IsA('BS_xPlayer'))
                           {
                              if(PlayerOwner().PlayerReplicationInfo.bOnlySpectator)
                                BS_xPlayer(PlayerOwner()).SpecLockBlue();
                              else
                                BS_xPlayer(PlayerOwner()).NotReady();
                           }
                           Navigate();
                           return false;
    }

    return super.internalonclick(C);
}

DefaultProperties
{
    PageTitle="SERVER INFO"
    PageSubtitle="Current server configuration"
    SectionIndex=9
    Begin Object Class=GUILabel Name=WarmupLabelControl
        Caption="Warmup seconds (0 = untimed)"
        WinTop=0.745
        WinLeft=0.32
        WinWidth=0.35
        WinHeight=0.038
        TextColor=(R=205,G=220,B=235,A=255)
    End Object
    WarmupLabel=GUILabel'WarmupLabelControl'
    Begin Object Class=GUINumericEdit Name=WarmupSecondsControl
        MinValue=0
        MaxValue=1800
        WinTop=0.745
        WinLeft=0.67
        WinWidth=0.10
        WinHeight=0.038
    End Object
    WarmupSeconds=GUINumericEdit'WarmupSecondsControl'
    Begin Object Class=GUIButton Name=SaveWarmupControl
        Caption="Apply"
        WinTop=0.745
        WinLeft=0.79
        WinWidth=0.12
        WinHeight=0.038
        bVisible=False
        OnClick=InternalOnClick
    End Object
    SaveWarmup=GUIButton'SaveWarmupControl' 
     Begin Object Class=GUILabel Name=BrightSkinsModeLabel
         TextColor=(B=255,G=255,R=255)
		WinWidth=0.640000
		WinHeight=0.051959
		WinLeft=0.290000
		WinTop=0.464655
         TextAlign=TXTA_Center
     End Object
     l_Mode(0)=GUILabel'BrightSkinsModeLabel'

     Begin Object Class=GUILabel Name=HitSoundsModeLabel
         TextColor=(B=255,G=255,R=255)
         WinTop=0.502000
         WinLeft=0.290000
         WinHeight=0.035000
         TextAlign=TXTA_Center
         WinWidth=0.400000
     End Object
     l_Mode(1)=GUILabel'HitSoundsModeLabel'

     Begin Object Class=GUILabel Name=VersionLabel
         TextColor=(B=255,G=255,R=255)
		WinWidth=0.640000
		WinHeight=0.051959
		WinLeft=0.290000
		WinTop=0.383362
         TextAlign=TXTA_Center
     End Object
     l_Mode(2)=GUILabel'VersionLabel'

     Begin Object class=GUIButton name=ReadyButton
         WinTop=0.628000
         WinLeft=0.410000
         WinWidth=0.160000
         WinHeight=0.063000
         OnClick=InternalOnClick
     End Object
     bu_Ready=GUIButton'readybutton'

     Begin Object class=GUIButton name=NotReadyButton
         WinTop=0.628000
         WinLeft=0.650000
         WinWidth=0.160000
         WinHeight=0.063000
         OnClick=InternalOnClick
     End Object
     bu_NotReady=GUIButton'notreadybutton'


     Begin Object Class=GUILabel Name=AmpModeLabel
         TextColor=(B=255,G=255,R=255)
         WinTop=0.544000
         WinLeft=0.290000
         WinHeight=0.035000
         TextAlign=TXTA_Center
         WinWidth=0.400000
     End Object
     l_Mode(3)=GUILabel'AmpModeLabel'

     Begin Object Class=GUILabel Name=NetCodeModeLabel
         TextColor=(B=255,G=255,R=255)
         WinTop=0.586000
         WinLeft=0.290000
         WinHeight=0.035000
         TextAlign=TXTA_Center
         WinWidth=0.400000
     End Object
     l_Mode(5)=GUILabel'NetCodeModeLabel'

     Begin Object Class=GUILabel Name=ServerSetLabel
		WinWidth=0.640000
		WinHeight=0.051959
		WinLeft=0.290000
		WinTop=0.422655
		TextColor=(B=0,G=200,R=230)
        Caption = "------Server Settings------"
         TextAlign=TXTA_Center
     End Object
     l_Mode(6)=GUILabel'ServerSetLabel'

     Begin Object class=GUIImage name=UTCompLogo
     ImageStyle=ISTY_Scaled
         ImageRenderStyle=MSTY_Alpha
		WinWidth=0.300000
		WinHeight=0.131250
		WinLeft=0.460000
		WinTop=0.267969
        Image=Texture'UTCompLogo'
     End Object
     i_UTCompLogo=GUIImage'UTCompLogo'


     GoldColor=(B=0,G=200,R=230)
}
