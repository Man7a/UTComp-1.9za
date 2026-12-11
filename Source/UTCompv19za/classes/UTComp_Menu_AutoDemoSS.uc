

class UTComp_Menu_AutoDemoSS extends UTComp_Menu_MainMenu;

var automated moCheckBox ch_AutoDemo;
var automated moCheckBox ch_AutoSS;

var automated GUIComboBox co_DemoMask;
var automated GUIComboBox co_SSMask;


var automated GUILabel l_AutoDemoMask;
var automated GUILabel l_AutoSSMask;

var automated GUILabel l_SSHeading, l_DemoHeading;


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
    Super.InitComponent(myController,MyOwner);

    ch_AutoDemo.Checked(Settings.bEnableUTCompAutoDemorec);
    ch_AutoSS.Checked(Settings.bEnableAutoScreenshot);

    co_DemoMask.AddItem(Settings.DemoRecordingMask);

    co_SSMask.AddItem(Settings.ScreenShotMask);

    DisableStuff();
}

function DisableStuff()
{
    if(!ch_AutoDemo.IsChecked())
        co_DemoMask.DisableMe();
    else
        co_DemoMask.EnableMe();
    if(!ch_AutoSS.IsChecked())
        co_SSMask.DisableMe();
    else
        co_SSMask.EnableMe();
}


function InternalOnChange( GUIComponent C )
{
    switch(C)
    {
        case co_SSMask:   Settings.ScreenShotMask=co_SSMask.GetText(); break;
        case co_DemoMask:   Settings.DemoRecordingMask=co_DemoMask.GetText(); break;
        case ch_AutoDemo:   Settings.bEnableUTCompAutoDemorec=ch_AutoDemo.IsChecked(); break;
        case ch_AutoSS:   Settings.bEnableAutoScreenshot=ch_AutoSS.IsChecked(); break;
    }
    class'BS_xPlayer'.Static.StaticSaveConfig();
    SaveSettings();
    DisableStuff();
}

function bool InternalOnKeyEvent(out byte Key, out byte State, float delta)
{
    if (Key == 0x1B)
        return false;
    Settings.ScreenShotMask=co_SSMask.GetText();
    Settings.DemoRecordingMask=co_DemoMask.GetText();
    class'BS_xPlayer'.Static.StaticSaveConfig();
    SaveSettings();
}

defaultproperties
{
    PageTitle="DEMOS & SCREENSHOTS"
    PageSubtitle="Automatic match recordings and screenshots"
    SectionIndex=6
     Begin Object Class=moCheckBox Name=AutoDemoCheck
         Caption="Automatically record a demo of each match."
         OnCreateComponent=AutoDemoCheck.InternalOnCreateComponent
		WinWidth=0.592000
		WinHeight=0.031500
		WinLeft=0.322000
		WinTop=0.378187
         OnChange=UTComp_Menu_AutoDemoSS.InternalOnChange
     End Object
     ch_AutoDemo=moCheckBox'UTComp_Menu_AutoDemoSS.AutoDemoCheck'

     Begin Object Class=moCheckBox Name=AutoSSCheck
         Caption="Automatically take a screenshot at the end of each match."
         OnCreateComponent=AutoSSCheck.InternalOnCreateComponent
		WinWidth=0.592000
		WinHeight=0.031500
		WinLeft=0.322000
		WinTop=0.564126
         OnChange=UTComp_Menu_AutoDemoSS.InternalOnChange
     End Object
     ch_AutoSS=moCheckBox'UTComp_Menu_AutoDemoSS.AutoSSCheck'

     Begin Object Class=GUIComboBox Name=AutoDemoInput
		WinWidth=0.256000
		WinHeight=0.036750
		WinLeft=0.560000
		WinTop=0.428500
         OnChange=UTComp_Menu_AutoDemoSS.InternalOnChange
         OnKeyEvent=UTComp_Menu_AutoDemoSS.InternalOnKeyEvent
     End Object
     co_DemoMask=GUIComboBox'UTComp_Menu_AutoDemoSS.AutoDemoInput'

     Begin Object Class=GUIComboBox Name=AutoSSInput
		WinWidth=0.256000
		WinHeight=0.036750
		WinLeft=0.560000
		WinTop=0.623189
         OnChange=UTComp_Menu_AutoDemoSS.InternalOnChange
         OnKeyEvent=UTComp_Menu_AutoDemoSS.InternalOnKeyEvent
     End Object
     co_SSMask=GUIComboBox'UTComp_Menu_AutoDemoSS.AutoSSInput'

     Begin Object Class=GUILabel Name=DemoMaskLabel
         Caption="Demo Mask:"
         TextColor=(B=255,G=255,R=255)
		WinWidth=0.540000
		WinHeight=0.063000
		WinLeft=0.390000
		WinTop=0.418000
     End Object
     l_AutoDemoMask=GUILabel'UTComp_Menu_AutoDemoSS.DemoMaskLabel'

     Begin Object Class=GUILabel Name=SSMaskLabel
         Caption="Screenshot Mask:"
         TextColor=(B=255,G=255,R=255)
		WinWidth=0.540000
		WinHeight=0.063000
		WinLeft=0.390000
		WinTop=0.610064
     End Object
     l_AutoSSMask=GUILabel'UTComp_Menu_AutoDemoSS.SSMaskLabel'

     Begin Object Class=GUILabel Name=SSHeadingLabel
        Caption="Auto Screenshot"
        TextColor=(B=0,G=200,R=230)
		WinWidth=0.446250
		WinHeight=0.063000
		WinLeft=0.483750
		WinTop=0.485375
     End Object
     l_SSHeading=GUILabel'UTComp_Menu_AutoDemoSS.SSHeadingLabel'

     Begin Object class=GUILabel Name=DemnoHeadingLabel
        Caption="Auto Demo Recording"
        TextColor=(B=0,G=200,R=230)
		WinWidth=0.458750
		WinHeight=0.063000
		WinLeft=0.471250
		WinTop=0.310375
     End Object
     l_DemoHeading=GUILabel'DemnoHeadingLabel'

}
