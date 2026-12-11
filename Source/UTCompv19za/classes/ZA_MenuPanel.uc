class ZA_MenuPanel extends GUIImage;

function bool DrawPanel(Canvas C)
{
    local Color Saved;
    local byte SavedStyle;
    local float X,Y,W,H;
    Saved=C.DrawColor; SavedStyle=C.Style;
    X=ActualLeft();Y=ActualTop();W=ActualWidth();H=ActualHeight();
    C.Style=1;
    C.SetDrawColor(53,91,122,255);
    C.SetPos(X,Y);C.DrawTile(Texture'Engine.WhiteSquareTexture',W,H,0,0,1,1);
    C.SetDrawColor(12,36,56,255);
    C.SetPos(X+1,Y+1);C.DrawTile(Texture'Engine.WhiteSquareTexture',W-2,H-2,0,0,1,1);
    C.DrawColor=Saved;C.Style=SavedStyle;
    return true;
}
defaultproperties
{
    OnDraw=DrawPanel
    bAcceptsInput=False
}
