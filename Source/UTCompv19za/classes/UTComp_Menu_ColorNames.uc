

class UTComp_Menu_ColorNames extends UTComp_Menu_MainMenu;

var automated GUILabel l_ColorNameLetters[20];
var automated GUILabel l_LetterSelection;
var automated moCheckBox ch_ColorChat, ch_ColorScoreboard, ch_ColorQ3, ch_EnemyNames/*, ch_ColorRedBlue, ch_ColorDeath*/;
var automated GUIComboBox co_SavedNames;
var automated GUIButton bu_SaveName, bu_DeleteName, bu_ResetWhite, bu_Apply;
var automated GUISlider sl_RedColor, sl_BlueColor, sl_GreenColor;
var automated GUILabel l_RedLabel, l_BlueLabel, l_GreenLabel;
var automated GUISlider sl_LetterSelect;
var automated moComboBox co_DeathSelect;

event Opened(GUIComponent Sender)
{
    InitSliderAndLetters();
    super.Opened(Sender);
}

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
     local int i;

     Super.InitComponent(myController,MyOwner);

     for(i=0; i<Settings.ColoredName.Length; i++)
         co_SavedNames.AddItem(BS_xPlayer(PlayerOwner()).FindColoredName(i));
     co_SavedNames.ReadOnly(True);

     InitSliderAndLetters();

     SetColorSliders(0);

     ch_ColorChat.Checked(Settings.bEnableColoredNamesInTalk);
     ch_ColorScoreboard.Checked(class'UTComp_ScoreBoard'.default.bEnableColoredNamesOnScoreboard);
     ch_ColorQ3.Checked(Settings.bAllowColoredMessages);
     ch_EnemyNames.Checked(Settings.bEnableColoredNamesOnEnemies);
   //  ch_ColorRedBlue.Checked(class'UTComp_xDeathMessage'.default.bEnableTeamColoredDeaths);
   //  ch_ColorDeath.Checked(class'UTComp_xDeathMessage'.default.drawcolorednamesindeathmessages);
     co_DeathSelect.AddItem("Disabled");
     co_DeathSelect.AddItem("Colored Names");
     co_DeathSelect.AddItem("Red/Blue Colored Names");
     co_DeathSelect.ReadOnly(True);

     if(class'UTComp_xDeathMessage'.default.bEnableTeamColoredDeaths)
         co_DeathSelect.SetIndex(2);
     else if(class'UTComp_xDeathMessage'.default.drawcolorednamesindeathmessages)
         co_DeathSelect.SetIndex(1);
}

function InitSliderAndLetters()
{
     local int i;

     for(i=0; i<Min(20,Len(PlayerOwner().PlayerReplicationInfo.PlayerName)); i++)
     {
          Settings.ColorName[i].A=255;     //make sure someone didnt change this
          l_ColorNameLetters[i].TextFont="UT2LargeFont";
          l_ColorNameLetters[i].WinTop=0.4705;
          l_ColorNameLetters[i].WinWidth=0.0232;
          l_ColorNameLetters[i].WinLeft=(0.61-(0.50*0.024*Len(PlayerOwner().PlayerReplicationInfo.PlayerName))+(0.024*i));
          l_ColorNameLetters[i].StyleName="TextLabel";
          l_ColorNameLetters[i].Caption=Right(Left(PlayerOwner().PlayerReplicationInfo.PlayerName, (i+1)), 1);
          l_ColorNameLetters[i].TextColor=Settings.ColorName[i];
          l_ColorNameLetters[i].TextAlign=TXTA_Center;
     }
     for(i=Len(PlayerOwner().PlayerReplicationInfo.PlayerName); i<20; i++)
          l_ColorNameLetters[i].Caption="";

      sl_LetterSelect.MinValue=1;
      sl_LetterSelect.WinLeft=(0.61-(0.50*0.024*Len(PlayerOwner().PlayerReplicationInfo.PlayerName)));
      sl_LetterSelect.MaxValue=Min((Len(PlayerOwner().PlayerReplicationInfo.PlayerName)), 20);
      sl_LetterSelect.WinWidth=(0.02376*Min((Len(PlayerOwner().PlayerReplicationInfo.PlayerName)), 20));
      sl_LetterSelect.BarStyle=None;
      sl_LetterSelect.FillImage=None;
}

function SpecialInitSliderAndLetters(int j)
{
     local int i;

     for(i=0; i<Min(20,Len(Settings.ColoredName[j].SavedName)); i++)
     {
          Settings.ColorName[i].A=255;     //make sure someone didnt change this
          l_ColorNameLetters[i].TextFont="UT2LargeFont";
          l_ColorNameLetters[i].WinTop=0.4705;
          l_ColorNameLetters[i].WinWidth=0.0232;
          l_ColorNameLetters[i].WinLeft=(0.61-(0.50*0.024*Len(Settings.ColoredName[j].SavedName))+(0.024*i));
          l_ColorNameLetters[i].StyleName="TextLabel";
          l_ColorNameLetters[i].Caption=Right(Left(Settings.ColoredName[j].SavedName, (i+1)), 1);
          l_ColorNameLetters[i].TextColor=Settings.ColoredName[j].SavedColor[i];
          l_ColorNameLetters[i].TextAlign=TXTA_Center;
     }
     for(i=Len(Settings.ColoredName[j].SavedName); i<20; i++)
          l_ColorNameLetters[i].Caption="";

      sl_LetterSelect.MinValue=1;
      sl_LetterSelect.WinLeft=(0.61-(0.50*0.024*Len(PlayerOwner().PlayerReplicationInfo.PlayerName)));
      sl_LetterSelect.MaxValue=Min((Len(PlayerOwner().PlayerReplicationInfo.PlayerName)), 20);
      sl_LetterSelect.WinWidth=(0.02376*Min((Len(PlayerOwner().PlayerReplicationInfo.PlayerName)), 20));
      sl_LetterSelect.BarStyle=None;
      sl_LetterSelect.FillImage=None;
}
function SetColorSliders(byte offset)
{
    sl_RedColor.SetValue(Settings.colorname[offset].R);
    sl_BlueColor.SetValue(Settings.colorname[offset].B);
    sl_GreenColor.SetValue(Settings.colorname[offset].G);
}

function InternalOnChange( GUIComponent C )
{

    switch(C)
    {
    case ch_ColorChat: Settings.bEnableColoredNamesInTalk=ch_ColorChat.IsChecked();  break;
    case ch_ColorScoreboard: class'UTComp_ScoreBoard'.default.bEnableColoredNamesOnScoreboard=ch_ColorScoreboard.IsChecked(); break;
    case ch_ColorQ3: Settings.bAllowColoredMessages=ch_ColorQ3.IsChecked(); break;
    case ch_EnemyNames: Settings.bEnableColoredNamesOnEnemies=ch_EnemyNames.IsChecked(); break;
  //  case ch_ColorRedBlue: class'UTComp_xDeathMessage'.default.bEnableTeamColoredDeaths=ch_ColorRedBlue.IsChecked(); break;
 //   case ch_ColorDeath: class'UTComp_xDeathMessage'.default.drawcolorednamesindeathmessages=ch_ColorDeath.IsChecked(); break;
    case co_DeathSelect:  class'UTComp_xDeathMessage'.default.bEnableTeamColoredDeaths=(co_DeathSelect.GetIndex()==2);
                          class'UTComp_xDeathMessage'.default.drawcolorednamesindeathmessages=(co_DeathSelect.GetIndex()==1); break;
    case sl_LetterSelect: SetColorSliders(sl_LetterSelect.Value-1); break;

    case sl_RedColor:   Settings.ColorName[sl_LetterSelect.Value-1].R=sl_RedColor.Value;
                        BS_xPlayer(PlayerOwner()).SetColoredNameOldStyle();
                        l_ColorNameLetters[sl_LetterSelect.Value-1].TextColor.R=sl_RedColor.Value;  break;
    case sl_BlueColor:  Settings.ColorName[sl_LetterSelect.Value-1].B=sl_BlueColor.Value;
                        BS_xPlayer(PlayerOwner()).SetColoredNameOldStyle();
                        l_ColorNameLetters[sl_LetterSelect.Value-1].TextColor.B=sl_BlueColor.Value;  break;
    case sl_GreenColor: Settings.ColorName[sl_LetterSelect.Value-1].G=sl_GreenColor.Value;
                        BS_xPlayer(PlayerOwner()).SetColoredNameOldStyle();
                        l_ColorNameLetters[sl_LetterSelect.Value-1].TextColor.G=sl_GreenColor.Value;  break;

    case co_SavedNames:   /* BS_xPlayer(PlayerOwner()).default.CurrentSelectedColoredName=co_savedNames.GetIndex();
                           BS_xPlayer(PlayerOwner()).SetInitialColoredName();
                           InitSliderAndLetters();*/   break;
    }
    class'BS_xPlayer'.Static.StaticSaveConfig();
    class'UTComp_ScoreBoard'.Static.StaticSaveConfig();
    class'UTComp_xDeathMessage'.Static.StaticSaveConfig();
    SaveSettings();
}

function bool InternalOnClick( GUIComponent Sender )
{
    local int i;

    switch (Sender)
    {

    case bu_SaveName:
                       BS_xPlayer(PlayerOwner()).SaveNewColoredName();
                       co_SavedNames.ReadOnly(False);
                       co_SavedNames.AddItem(BS_xPlayer(PlayerOwner()).AddNewColoredName(Settings.ColoredName.Length-1));
                       co_SavedNames.ReadOnly(True); break;


    case bu_DeleteName:  if(Settings.ColoredName.Length>co_SavedNames.GetIndex() && co_SavedNames.GetIndex()>=0)
                             Settings.ColoredName.Remove(co_SavedNames.GetIndex(), 1);
                        // BS_xPlayer(PlayerOwner()).ColoredName=Settings.ColoredName;
                         co_SavedNames.ReadOnly(False);
                         co_SavedNames.RemoveItem(co_SavedNames.GetIndex());
                         co_SavedNames.ReadOnly(True); break;

    case bu_ResetWhite:   for(i=0; i<20; i++)
                          {
                              Settings.colorname[i].R=255;
                              Settings.colorname[i].G=255;
                              Settings.colorname[i].B=255;
                              l_ColorNameLetters[i].TextColor.R=255;
                              l_ColorNameLetters[i].TextColor.G=255;
                              l_ColorNameLetters[i].TextColor.B=255;
                          }   break;
    case bu_Apply:
                    BS_xPlayer(PlayerOwner()).SetColoredNameOldStyleCustom(,co_SavedNames.GetIndex());
                    Settings.CurrentSelectedColoredName=co_savedNames.GetIndex();
                    SpecialInitSliderAndLetters(co_SavedNames.GetIndex());
                    SetColorSliders(sl_LetterSelect.Value-1);  break;
    }
    class'BS_xPlayer'.Static.StaticSaveConfig();
    SaveSettings();

    Super.InternalOnClick(Sender);
    return true;
}

defaultproperties
{
    PageTitle="COLOURED NAMES"
    PageSubtitle="Personalise your name and chat colours"
    SectionIndex=1
     Begin Object Class=GUILabel Name=Label0
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(0)=GUILabel'UTComp_Menu_ColorNames.Label0'

     Begin Object Class=GUILabel Name=Label1
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(1)=GUILabel'UTComp_Menu_ColorNames.Label1'

     Begin Object Class=GUILabel Name=Label2
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(2)=GUILabel'UTComp_Menu_ColorNames.Label2'

     Begin Object Class=GUILabel Name=Label3
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(3)=GUILabel'UTComp_Menu_ColorNames.Label3'

     Begin Object Class=GUILabel Name=Label4
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(4)=GUILabel'UTComp_Menu_ColorNames.Label4'

     Begin Object Class=GUILabel Name=Label5
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(5)=GUILabel'UTComp_Menu_ColorNames.Label5'

     Begin Object Class=GUILabel Name=Label6
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(6)=GUILabel'UTComp_Menu_ColorNames.Label6'

     Begin Object Class=GUILabel Name=Label7
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(7)=GUILabel'UTComp_Menu_ColorNames.Label7'

     Begin Object Class=GUILabel Name=Label8
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(8)=GUILabel'UTComp_Menu_ColorNames.Label8'

     Begin Object Class=GUILabel Name=Label9
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(9)=GUILabel'UTComp_Menu_ColorNames.Label9'

     Begin Object Class=GUILabel Name=Label10
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(10)=GUILabel'UTComp_Menu_ColorNames.Label10'

     Begin Object Class=GUILabel Name=Label11
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(11)=GUILabel'UTComp_Menu_ColorNames.Label11'

     Begin Object Class=GUILabel Name=Label12
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(12)=GUILabel'UTComp_Menu_ColorNames.Label12'

     Begin Object Class=GUILabel Name=Label13
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(13)=GUILabel'UTComp_Menu_ColorNames.Label13'

     Begin Object Class=GUILabel Name=Label14
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(14)=GUILabel'UTComp_Menu_ColorNames.Label14'

     Begin Object Class=GUILabel Name=Label15
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(15)=GUILabel'UTComp_Menu_ColorNames.Label15'

     Begin Object Class=GUILabel Name=Label16
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(16)=GUILabel'UTComp_Menu_ColorNames.Label16'

     Begin Object Class=GUILabel Name=Label17
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(17)=GUILabel'UTComp_Menu_ColorNames.Label17'

     Begin Object Class=GUILabel Name=Label18
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(18)=GUILabel'UTComp_Menu_ColorNames.Label18'

     Begin Object Class=GUILabel Name=Label19
     TextColor=(R=205,G=220,B=235,A=255)
     End Object
     l_ColorNameLetters(19)=GUILabel'UTComp_Menu_ColorNames.Label19'

     Begin Object Class=moCheckBox Name=ColorChatCheck
         Caption="Show colored names in chat messages"
         OnCreateComponent=ColorChatCheck.InternalOnCreateComponent
         WinTop=0.292000
         WinLeft=0.370000
         WinWidth=0.480000
         OnChange=UTComp_Menu_ColorNames.InternalOnChange
         WinHeight=0.031500
     End Object
     ch_ColorChat=moCheckBox'UTComp_Menu_ColorNames.ColorChatCheck'

     Begin Object Class=moCheckBox Name=ColorScoreboardCheck
         Caption="Show colored names on scoreboard"
         OnCreateComponent=ColorScoreboardCheck.InternalOnCreateComponent
         WinTop=0.328750
         WinLeft=0.370000
         WinWidth=0.480000
         OnChange=UTComp_Menu_ColorNames.InternalOnChange
         WinHeight=0.031500
     End Object
     ch_ColorScoreboard=moCheckBox'UTComp_Menu_ColorNames.ColorScoreboardCheck'

     Begin Object Class=moCheckBox Name=Colorq3Check
        Caption="Show colored text in chat messages(Q3 Style)"
        OnCreateComponent=Colorq3Check.InternalOnCreateComponent
		WinWidth=0.480000
		WinHeight=0.031500
		WinLeft=0.370000
		WinTop=0.401005
        OnChange=UTComp_Menu_ColorNames.InternalOnChange
     End Object
     ch_ColorQ3=moCheckBox'UTComp_Menu_ColorNames.Colorq3Check'

     Begin Object Class=moCheckBox Name=EnemyNamesCheck
         Caption="Show colored enemy names on targeting"
         OnCreateComponent=EnemyNamesCheck.InternalOnCreateComponent
         WinTop=0.365500
         WinLeft=0.370000
         WinWidth=0.480000
         OnChange=UTComp_Menu_ColorNames.InternalOnChange
         WinHeight=0.031500
     End Object
     ch_EnemyNames=moCheckBox'UTComp_Menu_ColorNames.EnemyNamesCheck'

     Begin Object Class=GUIComboBox Name=ComboSaved
         WinTop=0.588436
         WinLeft=0.322500
         WinWidth=0.240000
         WinHeight=0.033469
         OnChange=UTComp_Menu_ColorNames.InternalOnChange
         OnKeyEvent=ComboSaved.InternalOnKeyEvent
     End Object
     co_SavedNames=GUIComboBox'UTComp_Menu_ColorNames.ComboSaved'

     Begin Object Class=GUIButton Name=ButtonSave
         Caption="Save"
		WinWidth=0.106750
		WinHeight=0.042000
		WinLeft=0.323750
		WinTop=0.628000
         OnClick=UTComp_Menu_ColorNames.InternalOnClick
         OnKeyEvent=ButtonSave.InternalOnKeyEvent
     End Object
     bu_SaveName=GUIButton'UTComp_Menu_ColorNames.ButtonSave'

     Begin Object Class=GUIButton Name=ButtonDelete
         Caption="Delete"
		WinWidth=0.106500
		WinHeight=0.042000
		WinLeft=0.452500
		WinTop=0.628000
         OnClick=UTComp_Menu_ColorNames.InternalOnClick
         OnKeyEvent=ButtonDelete.InternalOnKeyEvent
     End Object
     bu_DeleteName=GUIButton'UTComp_Menu_ColorNames.ButtonDelete'

     Begin Object Class=GUIButton Name=ButtonWhite
         Caption="Reset entire name to white"
		WinWidth=0.275250
		WinHeight=0.042000
		WinLeft=0.642500
		WinTop=0.722064
         OnClick=UTComp_Menu_ColorNames.InternalOnClick
         OnKeyEvent=ButtonWhite.InternalOnKeyEvent
     End Object
     bu_ResetWhite=GUIButton'UTComp_Menu_ColorNames.ButtonWhite'

     Begin Object Class=GUIButton Name=ButtonApply
         Caption="Use This Name"
		WinWidth=0.237750
		WinHeight=0.042000
		WinLeft=0.322500
		WinTop=0.676125
         OnClick=UTComp_Menu_ColorNames.InternalOnClick
         OnKeyEvent=ButtonApply.InternalOnKeyEvent
     End Object
     bu_Apply=GUIButton'UTComp_Menu_ColorNames.ButtonApply'

     Begin Object Class=GUISlider Name=RedSlider
         MaxValue=255.000000
         bIntSlider=True
         WinTop=0.575500
         WinLeft=0.690000
         WinWidth=0.240000
         OnClick=RedSlider.InternalOnClick
         OnMousePressed=RedSlider.InternalOnMousePressed
         OnMouseRelease=RedSlider.InternalOnMouseRelease
         OnChange=UTComp_Menu_ColorNames.InternalOnChange
         OnKeyEvent=RedSlider.InternalOnKeyEvent
         OnCapturedMouseMove=RedSlider.InternalCapturedMouseMove
         WinHeight=0.031500
     End Object
     sl_RedColor=GUISlider'UTComp_Menu_ColorNames.RedSlider'

     Begin Object Class=GUISlider Name=BlueSlider
         MaxValue=255.000000
         bIntSlider=True
         WinTop=0.680500
         WinLeft=0.690000
         WinWidth=0.240000
         OnClick=BlueSlider.InternalOnClick
         OnMousePressed=BlueSlider.InternalOnMousePressed
         OnMouseRelease=BlueSlider.InternalOnMouseRelease
         OnChange=UTComp_Menu_ColorNames.InternalOnChange
         OnKeyEvent=BlueSlider.InternalOnKeyEvent
         OnCapturedMouseMove=BlueSlider.InternalCapturedMouseMove
         WinHeight=0.031500
     End Object
     sl_BlueColor=GUISlider'UTComp_Menu_ColorNames.BlueSlider'

     Begin Object Class=GUISlider Name=GreenSlider
         MaxValue=255.000000
         bIntSlider=True
         WinTop=0.628000
         WinLeft=0.690000
         WinWidth=0.240000
         OnClick=GreenSlider.InternalOnClick
         OnMousePressed=GreenSlider.InternalOnMousePressed
         OnMouseRelease=GreenSlider.InternalOnMouseRelease
         OnChange=UTComp_Menu_ColorNames.InternalOnChange
         OnKeyEvent=GreenSlider.InternalOnKeyEvent
         OnCapturedMouseMove=GreenSlider.InternalCapturedMouseMove
         WinHeight=0.031500
     End Object
     sl_GreenColor=GUISlider'UTComp_Menu_ColorNames.GreenSlider'

     Begin Object Class=GUILabel Name=RedLabel
         Caption="Red"
         TextColor=(R=255)
         WinTop=0.562375
         WinLeft=0.632500
         WinWidth=0.297500
         WinHeight=0.031500
     End Object
     l_RedLabel=GUILabel'UTComp_Menu_ColorNames.RedLabel'

     Begin Object Class=GUILabel Name=BlueLabel
         Caption="Blue"
         TextColor=(R=110,G=170,B=255)
         WinTop=0.665185
         WinLeft=0.632500
         WinWidth=0.297500
         WinHeight=0.031500
     End Object
     l_BlueLabel=GUILabel'UTComp_Menu_ColorNames.BlueLabel'

     Begin Object Class=GUILabel Name=GreenLabel
         Caption="Green"
         TextColor=(G=255)
         WinTop=0.612688
         WinLeft=0.632500
         WinWidth=0.297500
         WinHeight=0.031500
     End Object
     l_GreenLabel=GUILabel'UTComp_Menu_ColorNames.GreenLabel'

     Begin Object Class=GUISlider Name=LetterSlider
         Value=1.000000
         bIntSlider=True
         WinTop=0.507250
         OnClick=LetterSlider.InternalOnClick
         OnMousePressed=LetterSlider.InternalOnMousePressed
         OnMouseRelease=LetterSlider.InternalOnMouseRelease
         OnChange=UTComp_Menu_ColorNames.InternalOnChange
         OnKeyEvent=LetterSlider.InternalOnKeyEvent
         OnCapturedMouseMove=LetterSlider.InternalCapturedMouseMove
         WinLeft=0.290000
         WinWidth=0.400000
         WinHeight=0.031500
     End Object
     sl_LetterSelect=GUISlider'UTComp_Menu_ColorNames.LetterSlider'

     Begin Object Class=moComboBox Name=ColorDeathCombo
         Caption="Death Message Color:"
         OnCreateComponent=ColorDeathCombo.InternalOnCreateComponent
		WinWidth=0.528749
		WinHeight=0.031500
		WinLeft=0.344999
		WinTop=0.436890
         OnChange=UTComp_Menu_ColorNames.InternalOnChange
     End Object
     co_DeathSelect=moComboBox'UTComp_Menu_ColorNames.ColorDeathCombo'

}
