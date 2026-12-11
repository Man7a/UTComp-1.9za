class ZA_MenuNavButton extends GUIButton;
var bool bSelected;
function DrawSelection(Canvas C)
{
    local Color OldColor;
    local byte OldStyle;
    local float X,Y,W,H;
    if(!bVisible || !bSelected) return;
    OldColor=C.DrawColor; OldStyle=C.Style;
    X=ActualLeft(); Y=ActualTop(); W=ActualWidth(); H=ActualHeight();
    C.Style=5; C.SetDrawColor(95,215,255,255);
    C.SetPos(X,Y); C.DrawTile(Texture'Engine.WhiteSquareTexture',W,2,0,0,1,1);
    C.SetPos(X,Y+H-2); C.DrawTile(Texture'Engine.WhiteSquareTexture',W,2,0,0,1,1);
    C.SetPos(X,Y); C.DrawTile(Texture'Engine.WhiteSquareTexture',3,H,0,0,1,1);
    C.SetPos(X+W-2,Y); C.DrawTile(Texture'Engine.WhiteSquareTexture',2,H,0,0,1,1);
    C.DrawColor=OldColor; C.Style=OldStyle;
}
defaultproperties
{
    OnRendered=DrawSelection
    FontScale=FNS_Small
}
