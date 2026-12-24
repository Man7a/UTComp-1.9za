class ZA_Victory extends ReplicationInfo;

// Immutable end-of-match data. Never use a viewer's forced pawn skin.
struct Result
{
    var string Nick, Model, Best;
    var int Points, Frags, Losses, Given, Taken;
    var byte Big, Small, Icon, Accuracy;
};
var Result Cards[4];
var int Deficit;
var string Honors[2];
var byte SideCount[2];
var bool Arena;
var int FirstScore, SecondScore;
var byte Mode, Side;
var string Finisher;
var bool Complete;
var PlayerReplicationInfo Performer[2];
// Low four bits select a species taunt. A new serial restarts even the same sequence.
var int Cue[2];
var float NextCue[2];
replication
{
    reliable if(Role==ROLE_Authority)
        Cards, Deficit, Honors, SideCount, Arena, FirstScore, SecondScore, Mode, Side, Finisher, Performer, Cue, Complete;
}

// Only the match-ending server creates this actor. Assault ends in RoundEnded,
// and spectators are not guaranteed to enter either player state.
simulated function Tick(float DT)
{
    local BS_xPlayer B;
    if(Level.bLevelChange || bDeleteMe || Level.NetMode==NM_DedicatedServer || !Complete || Cards[0].Nick=="") return;
    B=BS_xPlayer(Level.GetLocalPlayerController());
    if(B==None || B.Overlay==None || B.GameReplicationInfo==None || B.myHUD==None) return;
    if(B.Overlay.Showcase!=None && B.Overlay.Showcase.V!=Self)
    {
        if(B.Overlay.Showcase.V!=None && !B.Overlay.Showcase.V.bDeleteMe) return;
        B.Overlay.Showcase.Release();
        B.Overlay.Showcase=None;
    }
    if(B.Overlay.Showcase==None)
    {
        B.Overlay.Showcase=new(None) class'ZA_VictoryView';
        B.Overlay.Showcase.Init(B,Self);
    }
    Disable('Tick');
}

simulated function int Slot(PlayerReplicationInfo P)
{
    if(P==None || !Complete) return -1;
    if(P==Performer[0]) return 0;
    if(Mode==2 && P==Performer[1]) return 1;
    return -1;
}

function RequestPose(PlayerReplicationInfo P,byte Index)
{
    local int i;
    i=Slot(P);
    if(i<0 || Index>=16 || Level.TimeSeconds<NextCue[i]) return;
    NextCue[i]=Level.TimeSeconds+0.055;
    Cue[i]=(Cue[i] & 2147483632)+16+Index;
    NetUpdateTime=Level.TimeSeconds-1;
}

function Result ReadResult(PlayerReplicationInfo P)
{
    local Result R;
    local UTComp_PRI U;
    local int i,D,Top,Shots,Hits;
    R.Accuracy=255;
    R.Nick=P.PlayerName;
    R.Model=P.CharacterName;
    R.Points=int(P.Score);
    R.Losses=int(P.Deaths);
    R.Frags=P.Kills;
    U=class'UTComp_Util'.static.GetUTCompPRI(P);
    if(U==None) return R;
    if(!P.bBot) R.Frags=U.RealKills;
    R.Given=U.DamG;
    R.Taken=U.DamR;
    R.Big=Min(255,U.PickedUpHundred);
    R.Small=Min(255,U.PickedUpFifty);
    if(P==Level.Game.GameReplicationInfo.Winner) Deficit=U.LargestDeficit;
    for(i=0;i<15;i++)
    {
        D=U.NormalWepStatsPrimDamage[i]+U.NormalWepStatsAltDamage[i];
        if(D<=Top) continue;
        Top=D;
        R.Best=class'BS_xPlayer'.default.WepStatNames[i];
        if(i==10) R.Best="Shock Rifle";
        if(i==9) R.Best="Link Gun";
        if(i==7) R.Best="Flak Cannon";
        if(i==6) R.Best="Rocket Launcher";
        R.Accuracy=255;
        R.Icon=0;
        if(i>=5 && i<=13) R.Icon=14-i;
        if(i==0 || i==1) R.Icon=4;
        if(i==2) R.Icon=14;
        if(i==3) R.Icon=13;
        if(i==4) R.Icon=12;
        Shots=U.NormalWepStatsPrim[i]+U.NormalWepStatsAlt[i];
        Hits=U.NormalWepStatsPrimHit[i]+U.NormalWepStatsAltHit[i];
        if(Shots>0 && Hits<=Shots) R.Accuracy=int(0.5+100.0*Hits/Shots);
    }
    return R;
}

function string Contribution(PlayerReplicationInfo P)
{
    local UTComp_PRI U;
    U=class'UTComp_Util'.static.GetUTCompPRI(P);
    if(Level.Game.IsA('xCTFGame') && U!=None)
        return "CAPTURES"@U.FlagCaps@"  /  ASSISTS"@U.Assists;
    if(Level.Game.IsA('xBombingRun')) return "GOALS"@P.GoalsScored;
    if(ASPlayerReplicationInfo(P)!=None)
        return "OBJECTIVES"@ASPlayerReplicationInfo(P).DisabledObjectivesCount@"  /  VEHICLES"@ASPlayerReplicationInfo(P).DestroyedVehicles;
    return "SCORE"@int(P.Score);
}

function Capture()
{
    local Controller C;
    local PlayerReplicationInfo P,W;
    local TeamInfo T;
    local Result R;
    local int i,j,A,B;
    local GameReplicationInfo G;
    if(Level.Game==None || Level.bLevelChange) return;
    G=Level.Game.GameReplicationInfo;
    if(G==None) return;
    W=PlayerReplicationInfo(G.Winner);
    T=TeamInfo(G.Winner);
    if(Level.Game.IsA('UTComp_GoldenDuel')) Mode=1;
    else if(Level.Game.IsA('ZA_ClassicDuel')) Mode=3;
    if(Level.Game.bTeamGame)
    {
        if(T==None && W!=None) T=W.Team;
        if(T==None || T.TeamIndex>1 || G.Teams[0]==None || G.Teams[1]==None) return;
        Mode=2;
        Arena=Level.Game.IsA('UTComp_AimArenaDoubles');
        Side=T.TeamIndex;
        FirstScore=int(T.Score);
        SecondScore=int(G.Teams[1-Side].Score);
    }
    else if(W==None) return;
    for(C=Level.ControllerList;C!=None;C=C.NextController)
    {
        P=C.PlayerReplicationInfo;
        if(!C.bIsPlayer || P==None || P.bOnlySpectator || P.PlayerName=="") continue;
        R=ReadResult(P);
        if(Mode==2)
        {
            if(P.Team==None || P.Team.TeamIndex>1) continue;
            A=0;
            if(P.Team!=T) A=2;
            B=A+2;
            SideCount[A/2]++;
        }
        else if(P==W)
        {
            Performer[0]=P;
            Cards[0]=R;
            FirstScore=R.Points;
            continue;
        }
        else { A=1; B=3; }
        for(i=A;i<B;i++)
            if(Cards[i].Nick=="" || R.Points>Cards[i].Points ||
              (R.Points==Cards[i].Points && (R.Losses<Cards[i].Losses || (R.Losses==Cards[i].Losses && R.Given>Cards[i].Given))))
            {
                for(j=B-1;j>i;j--) Cards[j]=Cards[j-1];
                if(Mode==2 && i<2)
                {
                    if(i==0)
                    {
                        Honors[1]=Honors[0];
                        Performer[1]=Performer[0];
                    }
                    Performer[i]=P;
                    Honors[i]=Contribution(P);
                }
                Cards[i]=R;
                break;
            }
    }
    if(Mode==1 || Mode==3)
    {
        if(Cards[1].Nick=="" && ZA_ClassicDuel(Level.Game).QuitterName!="")
        {
            Cards[1].Nick=ZA_ClassicDuel(Level.Game).QuitterName;
            Cards[1].Model=ZA_ClassicDuel(Level.Game).QuitterModel;
            Cards[1].Points=ZA_ClassicDuel(Level.Game).QuitterScore;
            Cards[1].Accuracy=255;
        }
        SecondScore=Cards[1].Points;
        if(Mode==1) Finisher=UTComp_GoldenDuel(Level.Game).WinningShot;
    }
    Complete=Cards[0].Nick!="";
    Log("Result mode="$Mode@"champion="$Cards[0].Nick@"model="$Cards[0].Model@"score="$FirstScore@"opponent="$Cards[1].Nick@"finish="$Finisher@"weapon="$Cards[0].Best@"accuracy="$Cards[0].Accuracy@"teams="$SideCount[0]$"/"$SideCount[1],'Victory');
}

defaultproperties
{
    RemoteRole=ROLE_SimulatedProxy
    bAlwaysRelevant=True
    NetUpdateFrequency=3
}


