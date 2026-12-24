// Local canvas preview only. Never draw this actor in the world, even
// between HUD frames, while spectating, or behind a menu or scoreboard.
class ZA_VictoryFigure extends UTComp_SpinnyWeap;

defaultproperties
{
    bHidden=True
    RemoteRole=ROLE_None
    bCollideActors=False
    bCollideWorld=False
    bBlockActors=False
    bProjTarget=False
    bPlayRandomAnims=False
    SpinRate=0
}
