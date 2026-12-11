

class UTComp_Menu_Crosshairs extends UTComp_Menu_MainMenu;


#exec texture Import File=textures\64_4_circle.dds Name=BigCircle Mips=Off Alpha=1
#exec texture Import File=textures\64_3_circle.dds Name=MedCircle Mips=Off Alpha=1
#exec texture Import File=textures\64_2_circle.dds Name=SmallCircle Mips=Off Alpha=1
#exec texture Import File=textures\64_1_circle.dds Name=UberSmallCircle Mips=Off Alpha=1

#exec texture Import File=textures\32_4_circle.dds Name=BigCircle_2 Mips=Off Alpha=1
#exec texture Import File=textures\32_3_circle.dds Name=MedCircle_2 Mips=Off Alpha=1
#exec texture Import File=textures\32_2_circle.dds Name=SmallCircle_2 Mips=Off Alpha=1
#exec texture Import File=textures\32_1_circle.dds Name=UberSmallCircle_2 Mips=Off Alpha=1

#exec texture Import File=textures\32_Square_1.dds Name=BigSquare Mips=Off Alpha=1
#exec texture Import File=textures\32_Square_2.dds Name=BigSquare_2 Mips=Off Alpha=1
#exec texture Import File=textures\32_Square_3.dds Name=BigSquare_3 Mips=Off Alpha=1

#exec texture Import File=textures\32_diamond_1.dds Name=Bigdiamond Mips=Off Alpha=1
#exec texture Import File=textures\32_diamond_2.dds Name=Bigdiamond_2 Mips=Off Alpha=1
#exec texture Import File=textures\32_diamond_3.dds Name=Bigdiamond_3 Mips=Off Alpha=1

#exec texture Import File=textures\32_bracket_0.dds Name=Bigbracket Mips=Off Alpha=1
#exec texture Import File=textures\32_bracket_1.dds Name=Bigbracket_1 Mips=Off Alpha=1
#exec texture Import File=textures\32_bracket_2.dds Name=Bigbracket_2 Mips=Off Alpha=1
#exec texture Import File=textures\32_bracket_3.dds Name=Bigbracket_3 Mips=Off Alpha=1
#exec texture Import File=textures\32_bracket_4.dds Name=Bigbracket_4 Mips=Off Alpha=1
#exec texture Import File=textures\32_bracket_5.dds Name=Bigbracket_5 Mips=Off Alpha=1
#exec texture Import File=textures\32_bracket_6.dds Name=Bigbracket_6 Mips=Off Alpha=1
#exec texture Import File=textures\32_bracket_7.dds Name=Bigbracket_7 Mips=Off Alpha=1


#exec texture Import File=textures\32_VertLine.dds Name=BigHoriz Mips=Off Alpha=1
#exec texture Import File=textures\32_HorizLine.dds Name=BigVert Mips=Off Alpha=1


#exec texture Import File=textures\64_VertLine.dds Name=SmallHoriz Mips=Off Alpha=1
#exec texture Import File=textures\64_HorizLine.dds Name=SmallVert Mips=Off Alpha=1






var automated GUIListBox lb_CrossHairs;
var automated GUIComboBox co_UTCompCrosshairs;
var automated GUIButton bu_MoveUp,bu_MoveDown,bu_AddHair,bu_DeleteHair;
var automated GUIButton bu_CentreLayer,bu_CentreAll;
var automated moCheckBox ch_UseFactory,ch_SizeIncrease;
var automated GUISlider sl_RedHair,sl_GreenHair,sl_BlueHair,sl_OpacityHair;
var automated ZA_PreciseFloatEdit ed_Size,ed_Horizontal,ed_Vertical;
var automated GUILabel l_Red,l_Green,l_Blue,l_Opacity,l_LayerCount;
var automated GUILabel l_Layers,l_Appearance,l_Position,l_Zero,l_X,l_Y,l_Size,l_Preview,l_Saved;
var automated GUIImage bg_Layers,bg_Appearance,bg_Position,bg_Preview;
var bool bReady,bUpdatingControls;
struct UTCompCrosshair
{
    var string xHairName;
    var texture xHairTexture;
};
var array<UTCompCrosshair> UTCompNewHairs;

function InitComponent(GUIController MyController,GUIComponent MyOwner)
{
    local array<CacheManager.CrosshairRecord> CustomCrosshairs;
    local int I;
    bUpdatingControls=true;
    Super.InitComponent(MyController,MyOwner);
    class'CacheManager'.static.GetCrosshairList(CustomCrosshairs);
    for(I=0; I<CustomCrosshairs.Length; I++)
        co_UTCompCrosshairs.AddItem(CustomCrosshairs[I].FriendlyName,CustomCrosshairs[I].CrosshairTexture);
    for(I=0; I<UTCompNewHairs.Length; I++)
        co_UTCompCrosshairs.AddItem(UTCompNewHairs[I].xHairName,UTCompNewHairs[I].xHairTexture);
    co_UTCompCrosshairs.ReadOnly(true);
    ch_UseFactory.Checked(HUDSettings.bEnableUTCompCrosshairs);
    ch_SizeIncrease.Checked(HUDSettings.bEnableCrosshairSizing);
    bReady=true;
    RebuildLayerList(0);
}

function bool HasLayer()
{
    return lb_CrossHairs.List.Index>=0 && lb_CrossHairs.List.Index<HUDSettings.CrosshairLayers.Length;
}

function string FindDescriptionFor(Texture T)
{
    local array<CacheManager.CrosshairRecord> Custom;
    local int I;
    class'CacheManager'.static.GetCrosshairList(Custom);
    for(I=0; I<Custom.Length; I++)
        if(T==Custom[I].CrosshairTexture) return Custom[I].FriendlyName;
    for(I=0; I<UTCompNewHairs.Length; I++)
        if(T==UTCompNewHairs[I].xHairTexture) return UTCompNewHairs[I].xHairName;
    return string(T);
}

function RebuildLayerList(int Selected)
{
    local int I;
    bUpdatingControls=true;
    lb_CrossHairs.List.Clear();
    for(I=0; I<HUDSettings.CrosshairLayers.Length; I++)
        lb_CrossHairs.List.Add(FindDescriptionFor(HUDSettings.GetCrosshairTexture(I)),HUDSettings.GetCrosshairTexture(I));
    if(HUDSettings.CrosshairLayers.Length>0)
        lb_CrossHairs.List.SetIndex(Clamp(Selected,0,HUDSettings.CrosshairLayers.Length-1));
    UpdateControls();
}

function EnableControl(GUIComponent C,bool bEnabled)
{
    if(bEnabled) C.EnableMe();
    else C.DisableMe();
}

function UpdateControls()
{
    local int I;
    local bool bSelected,bFactory;
    bUpdatingControls=true;
    bFactory=HUDSettings.bEnableUTCompCrosshairs;
    bSelected=HasLayer();
    if(bSelected)
    {
        I=lb_CrossHairs.List.Index;
        sl_RedHair.SetValue(HUDSettings.CrosshairLayers[I].CrossColor.R);
        sl_GreenHair.SetValue(HUDSettings.CrosshairLayers[I].CrossColor.G);
        sl_BlueHair.SetValue(HUDSettings.CrosshairLayers[I].CrossColor.B);
        sl_OpacityHair.SetValue(HUDSettings.CrosshairLayers[I].CrossColor.A);
        ed_Size.SetValue(HUDSettings.CrosshairLayers[I].CrossScale);
        // Existing configs retain their normalized coordinates; only the UI
        // converts them into signed percentages with zero at screen centre.
        ed_Horizontal.SetValue((HUDSettings.CrosshairLayers[I].OffsetX-0.5)*100);
        ed_Vertical.SetValue((HUDSettings.CrosshairLayers[I].OffsetY-0.5)*100);
        co_UTCompCrosshairs.SetIndex(co_UTCompCrosshairs.FindIndex(FindDescriptionFor(HUDSettings.GetCrosshairTexture(I))));
    }
    else
    {
        ed_Size.SetValue(1);
        ed_Horizontal.SetValue(0);
        ed_Vertical.SetValue(0);
    }
    EnableControl(lb_CrossHairs,bFactory);
    EnableControl(co_UTCompCrosshairs,bFactory && bSelected);
    EnableControl(sl_RedHair,bFactory && bSelected);
    EnableControl(sl_GreenHair,bFactory && bSelected);
    EnableControl(sl_BlueHair,bFactory && bSelected);
    EnableControl(sl_OpacityHair,bFactory && bSelected);
    EnableControl(ed_Size,bFactory && bSelected);
    EnableControl(ed_Horizontal,bFactory && bSelected);
    EnableControl(ed_Vertical,bFactory && bSelected);
    EnableControl(bu_CentreLayer,bFactory && bSelected);
    EnableControl(bu_CentreAll,bFactory && HUDSettings.CrosshairLayers.Length>0);
    EnableControl(bu_AddHair,bFactory && HUDSettings.CrosshairLayers.Length<12);
    EnableControl(bu_DeleteHair,bFactory && bSelected);
    EnableControl(bu_MoveUp,bFactory && bSelected && lb_CrossHairs.List.Index>0);
    EnableControl(bu_MoveDown,bFactory && bSelected && lb_CrossHairs.List.Index<HUDSettings.CrosshairLayers.Length-1);
    RefreshLabels();
    bUpdatingControls=false;
}

function RefreshLabels()
{
    l_Red.Caption="R  " $ int(sl_RedHair.Value);
    l_Green.Caption="G  " $ int(sl_GreenHair.Value);
    l_Blue.Caption="B  " $ int(sl_BlueHair.Value);
    l_Opacity.Caption="A  " $ int(sl_OpacityHair.Value);
    l_LayerCount.Caption=HUDSettings.CrosshairLayers.Length $ " / 12 layers";
}

function InternalOnChange(GUIComponent C)
{
    local int I;
    if(!bReady || bUpdatingControls) return;
    if(C==lb_CrossHairs) { UpdateControls(); return; }
    if(C==ch_UseFactory)
    {
        HUDSettings.bEnableUTCompCrosshairs=ch_UseFactory.IsChecked();
        HUDSettings.SaveCrosshairLayers();
        UpdateControls();
        return;
    }
    if(C==ch_SizeIncrease)
        HUDSettings.bEnableCrosshairSizing=ch_SizeIncrease.IsChecked();
    else if(HasLayer())
    {
        I=lb_CrossHairs.List.Index;
        if(C==sl_RedHair) HUDSettings.CrosshairLayers[I].CrossColor.R=sl_RedHair.Value;
        else if(C==sl_GreenHair) HUDSettings.CrosshairLayers[I].CrossColor.G=sl_GreenHair.Value;
        else if(C==sl_BlueHair) HUDSettings.CrosshairLayers[I].CrossColor.B=sl_BlueHair.Value;
        else if(C==sl_OpacityHair) HUDSettings.CrosshairLayers[I].CrossColor.A=sl_OpacityHair.Value;
        else if(C==ed_Size || C==ed_Size.MyEditBox)
            HUDSettings.CrosshairLayers[I].CrossScale=FClamp(float(ed_Size.Value),0.01,4);
        else if(C==ed_Horizontal || C==ed_Horizontal.MyEditBox)
            HUDSettings.CrosshairLayers[I].OffsetX=0.5+FClamp(float(ed_Horizontal.Value),-10,10)/100;
        else if(C==ed_Vertical || C==ed_Vertical.MyEditBox)
            HUDSettings.CrosshairLayers[I].OffsetY=0.5+FClamp(float(ed_Vertical.Value),-10,10)/100;
        else if(C==co_UTCompCrosshairs && Texture(co_UTCompCrosshairs.GetObject())!=None)
        {
            HUDSettings.SetCrosshairTexture(I,Texture(co_UTCompCrosshairs.GetObject()));
            lb_CrossHairs.List.SetObjectAtIndex(I,co_UTCompCrosshairs.GetObject());
            lb_CrossHairs.List.SetItemAtIndex(I,FindDescriptionFor(HUDSettings.GetCrosshairTexture(I)));
        }
    }
    HUDSettings.SaveCrosshairLayers();
    RefreshLabels();
}

function bool InternalOnClick(GUIComponent Sender)
{
    local int I,J;
    local Texture T;
    if(!bReady) return true;
    I=lb_CrossHairs.List.Index;
    if(Sender==bu_AddHair && HUDSettings.CrosshairLayers.Length<12)
    {
        T=Texture(co_UTCompCrosshairs.GetObject());
        if(T==None) T=Texture'BigCircle_2';
        I=HUDSettings.CrosshairLayers.Length;
        HUDSettings.CrosshairLayers.Length=I+1;
        HUDSettings.SetCrosshairTexture(I,T);
        HUDSettings.CrosshairLayers[I].CrossScale=1;
        HUDSettings.CrosshairLayers[I].CrossColor=class'HUD'.default.WhiteColor;
        HUDSettings.CrosshairLayers[I].OffsetX=0.5;
        HUDSettings.CrosshairLayers[I].OffsetY=0.5;
    }
    else if(Sender==bu_CentreAll)
    {
        for(J=0; J<HUDSettings.CrosshairLayers.Length; J++)
        {
            HUDSettings.CrosshairLayers[J].OffsetX=0.5;
            HUDSettings.CrosshairLayers[J].OffsetY=0.5;
        }
    }
    else if(Sender==bu_CentreLayer && HasLayer())
    {
        HUDSettings.CrosshairLayers[I].OffsetX=0.5;
        HUDSettings.CrosshairLayers[I].OffsetY=0.5;
    }
    else if(Sender==bu_DeleteHair && HasLayer())
        HUDSettings.CrosshairLayers.Remove(I,1);
    else if((Sender==bu_MoveUp || Sender==bu_MoveDown) && HasLayer())
    {
        J=I;
        if(Sender==bu_MoveUp) J--;
        else J++;
        if(J>=0 && J<HUDSettings.CrosshairLayers.Length)
        {
            HUDSettings.TempXHair=HUDSettings.CrosshairLayers[I];
            HUDSettings.CrosshairLayers[I]=HUDSettings.CrosshairLayers[J];
            HUDSettings.CrosshairLayers[J]=HUDSettings.TempXHair;
            I=J;
        }
    }
    else return Super.InternalOnClick(Sender);
    HUDSettings.SaveCrosshairLayers();
    RebuildLayerList(I);
    return true;
}

function DrawCombinedPreview(Canvas C)
{
    local int I;
    local float L,T,W,H,CentreX,CentreY,Size,X,Y,X1,Y1,X2,Y2;
    local float OldOrgX,OldOrgY,OldClipX,OldClipY,OldX,OldY,OldYL;
    local byte OldStyle;
    local color OldColor;
    local plane OldModulate;
    if(!bReady || C.SizeX<=0 || C.SizeY<=0) return;

    // Read the laid-out panel in pixels, after native GUI positioning.
    // Both guides and layers use this one origin; no GUIImage alignment or
    // sub-two-pixel coordinate normalization participates in layer rendering.
    L=bg_Preview.ActualLeft()+4;
    T=bg_Preview.ActualTop()+4;
    W=bg_Preview.ActualWidth()-8;
    H=bg_Preview.ActualHeight()-8;
    if(W<=0 || H<=0) return;
    CentreX=W*0.5;
    CentreY=H*0.5;
    OldOrgX=C.OrgX; OldOrgY=C.OrgY;
    OldClipX=C.ClipX; OldClipY=C.ClipY;
    OldX=C.CurX; OldY=C.CurY; OldYL=C.CurYL;
    OldStyle=C.Style; OldColor=C.DrawColor; OldModulate=C.ColorModulate;
    C.SetOrigin(L,T);
    C.SetClip(W,H);
    C.Style=5;
    C.ColorModulate.X=1; C.ColorModulate.Y=1;
    C.ColorModulate.Z=1; C.ColorModulate.W=1;
    C.SetDrawColor(85,100,120,110);
    C.SetPos(CentreX-0.5,8);
    C.DrawTile(Texture'Engine.WhiteSquareTexture',1,H-16,0,0,1,1);
    C.SetPos(8,CentreY-0.5);
    C.DrawTile(Texture'Engine.WhiteSquareTexture',W-16,1,0,0,1,1);

    for(I=0; I<HUDSettings.CrosshairLayers.Length; I++)
    {
        if(HUDSettings.GetCrosshairTexture(I)==None) continue;
        // Match DrawUTCompCrosshair: 64x64 UVs, scale * 0.5, HUDScale 1,
        // and ResScaleY = full viewport height / 480 (not the panel height).
        Size=32*HUDSettings.CrosshairLayers[I].CrossScale*C.SizeY/480.0;
        if(Size<=0) continue;
        X=CentreX+(HUDSettings.CrosshairLayers[I].OffsetX-0.5)*C.SizeX-Size*0.5;
        Y=CentreY+(HUDSettings.CrosshairLayers[I].OffsetY-0.5)*C.SizeY-Size*0.5;
        // Crop the tile and its UVs together; large layers/offsets must not
        // spill outside the preview or shrink to fit it.
        X1=FMax(0,X); Y1=FMax(0,Y);
        X2=FMin(W,X+Size); Y2=FMin(H,Y+Size);
        if(X2<=X1 || Y2<=Y1) continue;
        C.DrawColor=HUDSettings.CrosshairLayers[I].CrossColor;
        C.SetPos(X1,Y1);
        C.DrawTile(HUDSettings.GetCrosshairTexture(I),X2-X1,Y2-Y1,
            (X1-X)*64/Size,(Y1-Y)*64/Size,(X2-X1)*64/Size,(Y2-Y1)*64/Size);
    }
    C.SetOrigin(OldOrgX,OldOrgY);
    C.SetClip(OldClipX,OldClipY);
    C.SetPos(OldX,OldY); C.CurYL=OldYL;
    C.Style=OldStyle; C.DrawColor=OldColor; C.ColorModulate=OldModulate;
}

defaultproperties
{
    PageTitle="CROSSHAIRS"
    PageSubtitle="Build and preview your layered crosshair"
    SectionIndex=3
    Begin Object Class=ZA_MenuPanel Name=LayersPanel
        Image=Texture'2K4Menus.Controls.thinpipe_b'
        ImageStyle=ISTY_Stretched
        WinLeft=0.302000
        WinTop=0.323500
        WinWidth=0.168000
        WinHeight=0.456750
        RenderWeight=0.02
        bAcceptsInput=False
    End Object
    bg_Layers=GUIImage'LayersPanel'
    Begin Object Class=ZA_MenuPanel Name=AppearancePanel
        Image=Texture'2K4Menus.Controls.thinpipe_b'
        ImageStyle=ISTY_Stretched
        WinLeft=0.478000
        WinTop=0.323500
        WinWidth=0.228000
        WinHeight=0.456750
        RenderWeight=0.02
        bAcceptsInput=False
    End Object
    bg_Appearance=GUIImage'AppearancePanel'
    Begin Object Class=ZA_MenuPanel Name=PositionPanel
        Image=Texture'2K4Menus.Controls.thinpipe_b'
        ImageStyle=ISTY_Stretched
        WinLeft=0.718000
        WinTop=0.323500
        WinWidth=0.200000
        WinHeight=0.456750
        RenderWeight=0.02
        bAcceptsInput=False
    End Object
    bg_Position=GUIImage'PositionPanel'
    Begin Object Class=GUILabel Name=LayersTitle
        TextFont="UT2SmallFont"
        Caption="LAYERS"
        WinLeft=0.314000
        WinTop=0.334000
        WinWidth=0.144000
        WinHeight=0.028350
        TextColor=(R=230,G=200,B=95,A=255)
        TextAlign=TXTA_Left
    End Object
    l_Layers=GUILabel'LayersTitle'
    Begin Object Class=GUILabel Name=AppearanceTitle
        TextFont="UT2SmallFont"
        Caption="APPEARANCE"
        WinLeft=0.490000
        WinTop=0.334000
        WinWidth=0.204000
        WinHeight=0.028350
        TextColor=(R=230,G=200,B=95,A=255)
        TextAlign=TXTA_Left
    End Object
    l_Appearance=GUILabel'AppearanceTitle'
    Begin Object Class=GUILabel Name=PositionTitle
        TextFont="UT2SmallFont"
        Caption="POSITION (%)"
        WinLeft=0.730000
        WinTop=0.334000
        WinWidth=0.176000
        WinHeight=0.028350
        TextColor=(R=230,G=200,B=95,A=255)
        TextAlign=TXTA_Left
    End Object
    l_Position=GUILabel'PositionTitle'
    Begin Object Class=moCheckBox Name=FactoryCheck
        Caption="Use Crosshair Factory"
        WinLeft=0.306000
        WinTop=0.290950
        WinWidth=0.280000
        WinHeight=0.029400
        OnChange=InternalOnChange
    End Object
    ch_UseFactory=moCheckBox'FactoryCheck'
    Begin Object Class=moCheckBox Name=SizePulseCheck
        Caption="Pickup size pulse"
        WinLeft=0.650000
        WinTop=0.290950
        WinWidth=0.256000
        WinHeight=0.029400
        OnChange=InternalOnChange
    End Object
    ch_SizeIncrease=moCheckBox'SizePulseCheck'
    Begin Object Class=GUIListBox Name=LayerList
        WinLeft=0.314000
        WinTop=0.376000
        WinWidth=0.144000
        WinHeight=0.246750
        bVisibleWhenEmpty=True
        OnChange=InternalOnChange
    End Object
    lb_CrossHairs=GUIListBox'LayerList'
    Begin Object Class=GUIButton Name=AddLayer
        FontScale=FNS_Small
        Caption="Add"
        WinLeft=0.314000
        WinTop=0.643750
        WinWidth=0.068000
        WinHeight=0.038850
        OnClick=InternalOnClick
    End Object
    bu_AddHair=GUIButton'AddLayer'
    Begin Object Class=GUIButton Name=RemoveLayer
        FontScale=FNS_Small
        Caption="Remove"
        WinLeft=0.390000
        WinTop=0.643750
        WinWidth=0.068000
        WinHeight=0.038850
        OnClick=InternalOnClick
    End Object
    bu_DeleteHair=GUIButton'RemoveLayer'
    Begin Object Class=GUIButton Name=RaiseLayer
        FontScale=FNS_Small
        Caption="Up"
        WinLeft=0.314000
        WinTop=0.693100
        WinWidth=0.068000
        WinHeight=0.038850
        OnClick=InternalOnClick
    End Object
    bu_MoveUp=GUIButton'RaiseLayer'
    Begin Object Class=GUIButton Name=LowerLayer
        FontScale=FNS_Small
        Caption="Down"
        WinLeft=0.390000
        WinTop=0.693100
        WinWidth=0.068000
        WinHeight=0.038850
        OnClick=InternalOnClick
    End Object
    bu_MoveDown=GUIButton'LowerLayer'
    Begin Object Class=GUILabel Name=LayerCount
        TextFont="UT2SmallFont"
        Caption="0 / 12 layers"
        WinLeft=0.314000
        WinTop=0.743500
        WinWidth=0.144000
        WinHeight=0.028350
        TextColor=(R=210,G=215,B=225,A=255)
        TextAlign=TXTA_Center
    End Object
    l_LayerCount=GUILabel'LayerCount'
    Begin Object Class=GUIComboBox Name=TextureChoice
        WinLeft=0.490000
        WinTop=0.376000
        WinWidth=0.204000
        WinHeight=0.036750
        OnChange=InternalOnChange
    End Object
    co_UTCompCrosshairs=GUIComboBox'TextureChoice'
    Begin Object Class=GUILabel Name=RedValue
        TextFont="UT2SmallFont"
        Caption="R  255"
        WinLeft=0.490000
        WinTop=0.433750
        WinWidth=0.060000
        WinHeight=0.028350
        TextColor=(R=255,G=120,B=110,A=255)
        TextAlign=TXTA_Left
    End Object
    l_Red=GUILabel'RedValue'
    Begin Object Class=GUISlider Name=RedSlider
        WinLeft=0.554000
        WinTop=0.433750
        WinWidth=0.140000
        WinHeight=0.029400
        MinValue=0
        MaxValue=255
        Value=255
        bIntSlider=True
        OnChange=InternalOnChange
    End Object
    sl_RedHair=GUISlider'RedSlider'
    Begin Object Class=GUILabel Name=GreenValue
        TextFont="UT2SmallFont"
        Caption="G  255"
        WinLeft=0.490000
        WinTop=0.481000
        WinWidth=0.060000
        WinHeight=0.028350
        TextColor=(R=130,G=230,B=140,A=255)
        TextAlign=TXTA_Left
    End Object
    l_Green=GUILabel'GreenValue'
    Begin Object Class=GUISlider Name=GreenSlider
        WinLeft=0.554000
        WinTop=0.481000
        WinWidth=0.140000
        WinHeight=0.029400
        MinValue=0
        MaxValue=255
        Value=255
        bIntSlider=True
        OnChange=InternalOnChange
    End Object
    sl_GreenHair=GUISlider'GreenSlider'
    Begin Object Class=GUILabel Name=BlueValue
        TextFont="UT2SmallFont"
        Caption="B  255"
        WinLeft=0.490000
        WinTop=0.528250
        WinWidth=0.060000
        WinHeight=0.028350
        TextColor=(R=130,G=180,B=255,A=255)
        TextAlign=TXTA_Left
    End Object
    l_Blue=GUILabel'BlueValue'
    Begin Object Class=GUISlider Name=BlueSlider
        WinLeft=0.554000
        WinTop=0.528250
        WinWidth=0.140000
        WinHeight=0.029400
        MinValue=0
        MaxValue=255
        Value=255
        bIntSlider=True
        OnChange=InternalOnChange
    End Object
    sl_BlueHair=GUISlider'BlueSlider'
    Begin Object Class=GUILabel Name=AlphaValue
        TextFont="UT2SmallFont"
        Caption="A  255"
        WinLeft=0.490000
        WinTop=0.575500
        WinWidth=0.060000
        WinHeight=0.028350
        TextColor=(R=210,G=215,B=225,A=255)
        TextAlign=TXTA_Left
    End Object
    l_Opacity=GUILabel'AlphaValue'
    Begin Object Class=GUISlider Name=AlphaSlider
        WinLeft=0.554000
        WinTop=0.575500
        WinWidth=0.140000
        WinHeight=0.029400
        MinValue=0
        MaxValue=255
        Value=255
        bIntSlider=True
        OnChange=InternalOnChange
    End Object
    sl_OpacityHair=GUISlider'AlphaSlider'
    Begin Object Class=GUILabel Name=SizeLabel
        TextFont="UT2SmallFont"
        Caption="Size"
        WinLeft=0.490000
        WinTop=0.639550
        WinWidth=0.056000
        WinHeight=0.028350
        TextColor=(R=210,G=215,B=225,A=255)
        TextAlign=TXTA_Left
    End Object
    l_Size=GUILabel'SizeLabel'
    Begin Object Class=ZA_PreciseFloatEdit Name=SizeEdit
        WinLeft=0.554000
        WinTop=0.628000
        WinWidth=0.140000
        WinHeight=0.042000
        MinValue=0.01
        MaxValue=4
        Step=0.01
        Value="1.000"
        Hint="Exact crosshair size; arrows change it by 0.010."
        OnChange=InternalOnChange
    End Object
    ed_Size=ZA_PreciseFloatEdit'SizeEdit'
    Begin Object Class=GUILabel Name=SavedNote
        TextFont="UT2SmallFont"
        Caption="Saved automatically"
        WinLeft=0.490000
        WinTop=0.727750
        WinWidth=0.204000
        WinHeight=0.028350
        TextColor=(R=210,G=215,B=225,A=255)
        TextAlign=TXTA_Center
    End Object
    l_Saved=GUILabel'SavedNote'
    Begin Object Class=GUILabel Name=ZeroNote
        TextFont="UT2SmallFont"
        Caption="0.000 = centred"
        WinLeft=0.730000
        WinTop=0.367600
        WinWidth=0.176000
        WinHeight=0.028350
        TextColor=(R=210,G=215,B=225,A=255)
        TextAlign=TXTA_Left
    End Object
    l_Zero=GUILabel'ZeroNote'
    Begin Object Class=GUILabel Name=XLabel
        TextFont="UT2SmallFont"
        Caption="X (+ right)"
        WinLeft=0.730000
        WinTop=0.402250
        WinWidth=0.176000
        WinHeight=0.028350
        TextColor=(R=210,G=215,B=225,A=255)
        TextAlign=TXTA_Left
    End Object
    l_X=GUILabel'XLabel'
    Begin Object Class=ZA_PreciseFloatEdit Name=HorizontalEdit
        WinLeft=0.730000
        WinTop=0.431650
        WinWidth=0.176000
        WinHeight=0.039900
        Hint="Offset as a percentage of screen width. Arrows step by 0.010%."
        OnChange=InternalOnChange
    End Object
    ed_Horizontal=ZA_PreciseFloatEdit'HorizontalEdit'
    Begin Object Class=GUILabel Name=YLabel
        TextFont="UT2SmallFont"
        Caption="Y (+ down)"
        WinLeft=0.730000
        WinTop=0.475750
        WinWidth=0.176000
        WinHeight=0.028350
        TextColor=(R=210,G=215,B=225,A=255)
        TextAlign=TXTA_Left
    End Object
    l_Y=GUILabel'YLabel'
    Begin Object Class=ZA_PreciseFloatEdit Name=VerticalEdit
        WinLeft=0.730000
        WinTop=0.505150
        WinWidth=0.176000
        WinHeight=0.039900
        Hint="Offset as a percentage of screen height. Arrows step by 0.010%."
        OnChange=InternalOnChange
    End Object
    ed_Vertical=ZA_PreciseFloatEdit'VerticalEdit'
    Begin Object Class=GUIButton Name=CentreLayer
        FontScale=FNS_Small
        Caption="Centre layer"
        WinLeft=0.730000
        WinTop=0.558700
        WinWidth=0.176000
        WinHeight=0.038850
        OnClick=InternalOnClick
    End Object
    bu_CentreLayer=GUIButton'CentreLayer'
    Begin Object Class=GUIButton Name=CentreAll
        FontScale=FNS_Small
        Caption="Centre all layers"
        WinLeft=0.730000
        WinTop=0.604900
        WinWidth=0.176000
        WinHeight=0.038850
        OnClick=InternalOnClick
    End Object
    bu_CentreAll=GUIButton'CentreAll'
    Begin Object Class=GUIImage Name=CombinedPreview
        Image=Texture'2K4Menus.Controls.thinpipe_b'
        ImageStyle=ISTY_Stretched
        WinLeft=0.730000
        WinTop=0.667900
        WinWidth=0.176000
        WinHeight=0.101850
        RenderWeight=0.04
        bAcceptsInput=False
        OnRendered=DrawCombinedPreview
    End Object
    bg_Preview=GUIImage'CombinedPreview'
    Begin Object Class=GUILabel Name=PreviewLabel
        TextFont="UT2SmallFont"
        Caption="Preview - actual size"
        WinLeft=0.730000
        WinTop=0.643750
        WinWidth=0.176000
        WinHeight=0.028350
        TextColor=(R=210,G=215,B=225,A=255)
        TextAlign=TXTA_Center
    End Object
    l_Preview=GUILabel'PreviewLabel'
    UTCompNewHairs(0)=(xHairName="Big Circle(0)",xHairTexture=Texture'BigCircle')
    UTCompNewHairs(1)=(xHairName="Big Circle(1)",xHairTexture=Texture'MedCircle')
    UTCompNewHairs(2)=(xHairName="Big Circle(2)",xHairTexture=Texture'SmallCircle')
    UTCompNewHairs(3)=(xHairName="Big Circle(3)",xHairTexture=Texture'UberSmallCircle')

    UTCompNewHairs(4)=(xHairName="Small Circle(0)",xHairTexture=Texture'BigCircle_2')
    UTCompNewHairs(5)=(xHairName="Small Circle(1)",xHairTexture=Texture'MedCircle_2')
    UTCompNewHairs(6)=(xHairName="Small Circle(2)",xHairTexture=Texture'SmallCircle_2')
    UTCompNewHairs(7)=(xHairName="Small Circle(3)",xHairTexture=Texture'UberSmallCircle_2')

    UTCompNewHairs(8)=(xHairName="Big Square(0)",xHairTexture=Texture'BigSquare')
    UTCompNewHairs(9)=(xHairName="Big Square(1)",xHairTexture=Texture'BigSquare_2')
    UTCompNewHairs(10)=(xHairName="Big Square(2)",xHairTexture=Texture'BigSquare_3')

    UTCompNewHairs(11)=(xHairName="Big diamond(0)",xHairTexture=Texture'Bigdiamond')
    UTCompNewHairs(12)=(xHairName="Big Diamond(1)",xHairTexture=Texture'Bigdiamond_2')
    UTCompNewHairs(13)=(xHairName="Big Diamond(2)",xHairTexture=Texture'Bigdiamond_3')

    UTCompNewHairs(14)=(xHairName="Big Horiz",xHairTexture=Texture'SmallVert')
    UTCompNewHairs(15)=(xHairName="Small Horiz",xHairTexture=Texture'BigVert')
    UTCompNewHairs(16)=(xHairName="Big Vert",xHairTexture=Texture'SmallHoriz')
    UTCompNewHairs(17)=(xHairName="Small Vert",xHairTexture=Texture'BigHoriz')

    UTCompNewHairs(18)=(xHairName="Big 'L'(0)",xHairTexture=Texture'BigBracket')
    UTCompNewHairs(19)=(xHairName="Big 'L'(1)",xHairTexture=Texture'BigBracket_1')
    UTCompNewHairs(20)=(xHairName="Big 'L'(2)",xHairTexture=Texture'BigBracket_2')
    UTCompNewHairs(21)=(xHairName="Big 'L'(3)",xHairTexture=Texture'BigBracket_3')
    UTCompNewHairs(22)=(xHairName="Big 'L'(4)",xHairTexture=Texture'BigBracket_4')
    UTCompNewHairs(23)=(xHairName="Big 'L'(5)",xHairTexture=Texture'BigBracket_5')
    UTCompNewHairs(24)=(xHairName="Big 'L'(6)",xHairTexture=Texture'BigBracket_6')
    UTCompNewHairs(25)=(xHairName="Big 'L'(7)",xHairTexture=Texture'BigBracket_7')

}
