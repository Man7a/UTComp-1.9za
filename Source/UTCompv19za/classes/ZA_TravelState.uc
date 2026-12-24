// Server-only state carried through a level load, where package defaults can be reloaded.
class ZA_TravelState extends Object
    PerObjectConfig
    config(UTComp19zaTravel);

var config string Cycle;
var config string DuelMap, DuelPlayers, DuelWaiters, DuelWatchers;

static function ZA_TravelState Open(LevelInfo ServerLevel, string Purpose)
{
    local string Port, URL;
    URL=ServerLevel.GetLocalURL();
    Port=class'GameInfo'.static.ParseOption(Mid(URL,InStr(URL,"?")),"Port");
    if(int(Port)<=0) Port="default";
    return new(None,Purpose $ "_" $ Port) class'ZA_TravelState';
}

static function string MapName(string URL)
{
    local int Separator;
    Separator=InStr(URL,"?");
    if(Separator>=0) URL=Left(URL,Separator);
    // The stock map rotation travels with the file extension; Level names never have it.
    if(Right(URL,4) ~= ".ut2") URL=Left(URL,Len(URL)-4);
    return URL;
}
