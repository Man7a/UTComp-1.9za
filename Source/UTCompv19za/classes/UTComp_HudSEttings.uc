class UTComp_HUDSettings extends Object
    Config(UTComp)
    PerObjectConfig;

struct SpecialCrosshair
{
    var texture CrossTex;
    var float CrossScale;
    var color CrossColor;
    var float OffsetX;
    var float OffsetY;
    var string TextureReference;
};

// Keep the original INI section and key. Import each legacy tuple as a whole
// line before resolving its texture, so a missing package cannot zero the layer.
var config array<string> UTCompCrosshairs;
var config bool bEnableUTCompCrosshairs;
var config bool bEnableCrosshairSizing;
var config bool bMatchHudColor;

var transient array<SpecialCrosshair> CrosshairLayers;
var transient SpecialCrosshair ParsedCrosshair, TempXHair;

function LoadCrosshairLayers()
{
    local int I, Start, Comma, Paren, ValueLength;
    local string Entry, Value, Tail;
    local SpecialCrosshair EmptyLayer;

    CrosshairLayers.Length=UTCompCrosshairs.Length;
    for(I=0;I<UTCompCrosshairs.Length;I++)
    {
        Entry=UTCompCrosshairs[I];
        ParsedCrosshair=EmptyLayer;
        Value="None";
        Start=InStr(Caps(Entry),"CROSSTEX=");
        if(Start>=0)
        {
            Start+=9;
            Tail=Mid(Entry,Start);
            Comma=InStr(Tail,",");
            Paren=InStr(Tail,")");
            ValueLength=Len(Tail);
            if(Comma>=0) ValueLength=Comma;
            if(Paren>=0) ValueLength=Min(ValueLength,Paren);
            Value=Left(Tail,ValueLength);
            Entry=Left(Entry,Start) $ "None" $ Mid(Tail,ValueLength);
        }
        SetPropertyText("ParsedCrosshair",Entry);
        ParsedCrosshair.TextureReference=Value;
        ParsedCrosshair.CrossTex=ResolveCrosshairTexture(Value);
        CrosshairLayers[I]=ParsedCrosshair;
    }
    ParsedCrosshair=EmptyLayer;
}

function texture ResolveCrosshairTexture(string Reference)
{
    local string Path, PackageName;
    local texture Image;
    local int Dot;

    Path=Reference;
    if(Left(Path,8)~="Texture'" && Right(Path,1)=="'")
        Path=Mid(Path,8,Len(Path)-9);
    Dot=InStr(Path,".");
    if(Dot<=0) return None;
    if(Left(Path,7)~="UTCompv")
    {
        PackageName=string(Class);
        PackageName=Left(PackageName,InStr(PackageName,"."));
        Image=Texture(DynamicLoadObject(PackageName $ Mid(Path,Dot),class'Texture',true));
    }
    if(Image==None) Image=Texture(DynamicLoadObject(Path,class'Texture',true));
    return Image;
}

function texture GetCrosshairTexture(int Index)
{
    return CrosshairLayers[Index].CrossTex;
}

function SetCrosshairTexture(int Index, texture Image)
{
    CrosshairLayers[Index].CrossTex=Image;
    CrosshairLayers[Index].TextureReference="Texture'" $ string(Image) $ "'";
}

function bool HasCrosshairTexture()
{
    local int I;
    if(!bEnableUTCompCrosshairs) return false;
    for(I=0;I<CrosshairLayers.Length;I++)
        if(CrosshairLayers[I].CrossTex!=None) return true;
    return false;
}

function SaveCrosshairLayers()
{
    local int I;
    local SpecialCrosshair Layer;
    local string Reference;

    UTCompCrosshairs.Length=CrosshairLayers.Length;
    for(I=0;I<CrosshairLayers.Length;I++)
    {
        Layer=CrosshairLayers[I];
        Reference=Layer.TextureReference;
        if(Reference=="") Reference="None";
        UTCompCrosshairs[I]="(CrossTex=" $ Reference $ ",CrossScale=" $ Layer.CrossScale $
            ",CrossColor=(B=" $ Layer.CrossColor.B $ ",G=" $ Layer.CrossColor.G $
            ",R=" $ Layer.CrossColor.R $ ",A=" $ Layer.CrossColor.A $ "),OffsetX=" $
            Layer.OffsetX $ ",OffsetY=" $ Layer.OffsetY $ ")";
    }
    SaveConfig();
}

defaultproperties
{
    bEnableCrosshairSizing=True
}
