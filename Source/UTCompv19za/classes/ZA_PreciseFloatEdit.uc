class ZA_PreciseFloatEdit extends GUIFloatEdit;

static function string FormatValue(float V)
{
    local int N,Whole,Fraction;
    local string Sign;
    N=int(Abs(V)*1000.0+0.5);
    // UnrealScript int/int produces a float. Cast before converting to text.
    Whole=int(float(N)/1000.0);
    Fraction=N-Whole*1000;
    if(V<0 && N!=0) Sign="-";
    return Sign $ string(Whole) $ "." $ Right("000" $ string(Fraction),3);
}

function CalcMaxLen()
{
    MyEditBox.MaxWidth=12;
}

function SetValue(float V)
{
    MyEditBox.SetText(FormatValue(FClamp(V,MinValue,MaxValue)));
}

defaultproperties
{
    MinValue=-10
    MaxValue=10
    Step=0.01
    Value="0.000"
}
