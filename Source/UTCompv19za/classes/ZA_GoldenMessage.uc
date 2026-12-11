class ZA_GoldenMessage extends LocalMessage;

static function string GetString(optional int Switch, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject)
{
    return "GOLDEN FRAG! First to " $ Switch $ " wins.";
}

defaultproperties
{
    bIsUnique=True
    bIsConsoleMessage=True
    bFadeMessage=True
    Lifetime=6
    DrawColor=(R=255,G=210,B=60,A=255)
    PosY=0.25
    FontSize=1
}
