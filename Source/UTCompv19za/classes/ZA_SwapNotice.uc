class ZA_SwapNotice extends LocalMessage;

static function string GetString(optional int Switch, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject)
{
    if(RelatedPRI_1==None) return "";
    return RelatedPRI_1.PlayerName $ " wants to swap teams. F5 to respond.";
}
defaultproperties
{
    bIsUnique=True
    bFadeMessage=True
    Lifetime=5
    PosY=0.29
    FontSize=0
    DrawColor=(R=145,G=215,B=255,A=255)
}
