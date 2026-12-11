// Server-only preferences and last connected roster for the next map.
class ZA_AimTeamMemory extends Object config(UTComp19za);

struct SavedTeam
{
    var string PlayerKey;
    var byte Team;
};
var config bool bKeepTeams;
var config array<SavedTeam> Roster;

function Store()
{
    // New objects on map travel copy class defaults; keep those and disk in sync.
    default.bKeepTeams=bKeepTeams;
    default.Roster=Roster;
    SaveConfig();
}

function int FindTeam(string Key)
{
    local int I;
    if(!bKeepTeams || Key=="") return -1;
    for(I=0; I<Roster.Length; I++)
        if(Roster[I].PlayerKey==Key) return Roster[I].Team;
    return -1;
}

defaultproperties
{
    bKeepTeams=True
}
