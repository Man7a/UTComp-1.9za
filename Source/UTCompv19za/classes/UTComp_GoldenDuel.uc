// UTComp 1.9za: Diabotical-style dynamic timer and fixed Golden Frag target.
class UTComp_GoldenDuel extends ZA_ClassicDuel;

var ZA_GoldenInfo GoldenInfo;
var bool bGoldenFrag, bHadTwoPlayers;
var int GoldenFragTarget;
var string WinningShot, LastShot;
var PlayerReplicationInfo LastScorer;

function bool BecomeSpectator(PlayerController P)
{
    local ZA_PlayerQueue Q;
    local Controller C;
    local PlayerReplicationInfo Opponent;
    local bool Accepted,WasActive;
    Q=GetPlayerQueue();
    WasActive=P.PlayerReplicationInfo!=None && !P.PlayerReplicationInfo.bOnlySpectator;
    if(Q!=None && Q.bPromoting) return Super.BecomeSpectator(P);
    Accepted=Super.BecomeSpectator(P);
    if(Accepted && WasActive && bHadTwoPlayers && !bGameEnded && !InWarmup())
    {
        for(C=Level.ControllerList; C!=None; C=C.NextController)
            if(C!=P && C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator)
                Opponent=C.PlayerReplicationInfo;
        if(Opponent!=None) EndGame(Opponent,"Forfeit");
    }
    return Accepted;
}

event InitGame(string Options, out string Error)
{
    Super.InitGame(Options, Error);
    TimeLimit = Max(1, TimeLimit);
    GoalScore = 0;
    MaxPlayers = 2;
    MinPlayers = Min(2, MinPlayers);
    MaxLives = 0;

}

function PostBeginPlay()
{
    Super.PostBeginPlay();
    GoldenInfo = Spawn(class'ZA_GoldenInfo');
    UpdateGoldenClock();
}

function int GetDuelScores(out int High, out int Low)
{
    local Controller C;
    local int Count, Score;
    for (C=Level.ControllerList; C!=None; C=C.NextController)
        if (C.bIsPlayer && C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator)
        {
            Score = int(C.PlayerReplicationInfo.Score);
            if (Count==0)
            {
                High=Score;
                Low=Score;
            }
            else
            {
                High=Max(High,Score);
                Low=Min(Low,Score);
            }
            Count++;
        }
    return Count;
}

static function int CalculateRemaining(int BaseMinutes, int Elapsed, int High, int Low)
{
    return Max(0, Max(1,BaseMinutes)*60 - 30*Abs(High-Low) - Elapsed);
}

function UpdateGoldenClock()
{
    local int High, Low, Count;
    if (GoldenInfo==None)
        return;
    Count=GetDuelScores(High,Low);
    GoldenInfo.bWarmup=InWarmup();
    GoldenInfo.bForfeitOnSpectate=bHadTwoPlayers && !bGameEnded && !GoldenInfo.bWarmup;
    GoldenInfo.bGolden=bGoldenFrag;
    GoldenInfo.FragTarget=GoldenFragTarget;
    if (GoldenInfo.bWarmup)
        RemainingTime=TimeLimit*60;
    else if (bGoldenFrag)
        RemainingTime=0;
    else
        RemainingTime=CalculateRemaining(TimeLimit,ElapsedTime,High,Low);
    GoldenInfo.SecondsRemaining=RemainingTime;
    GoldenInfo.SecondsElapsed=Max(0,ElapsedTime);
    GoldenInfo.NetUpdateTime=Level.TimeSeconds-1;
    GameReplicationInfo.RemainingTime=RemainingTime;
    GameReplicationInfo.RemainingMinute=RemainingTime;
    GameReplicationInfo.bStopCountDown=bGoldenFrag || GoldenInfo.bWarmup || Count<2;
}

function ResetGoldenMatch()
{
    LastScorer=None;
    WinningShot="";
    LastShot="";
    bGoldenFrag=false;
    bHadTwoPlayers=false;
    GoldenFragTarget=0;
    bOverTime=false;
    GoalScore=0;
    ElapsedTime=0;
    GameReplicationInfo.GoalScore=0;
    UpdateGoldenClock();
}

function StartMatch()
{
    ResetGoldenMatch();
    Super.StartMatch();
    UpdateGoldenClock();
}

function BeginGoldenFrag()
{
    local int High,Low;
    if (bGoldenFrag || InWarmup() || bGameEnded || GetDuelScores(High,Low)<2)
        return;
    bGoldenFrag=true;
    // Freeze this target. A comeback can win; running the clock cannot.
    GoldenFragTarget=High+1;
    GameReplicationInfo.GoalScore=GoldenFragTarget;
    BroadcastLocalizedMessage(class'ZA_GoldenMessage',GoldenFragTarget);
    Log("Golden Frag begins: first to " $ GoldenFragTarget, 'UTComp19za');
    UpdateGoldenClock();
}

function CheckScore(PlayerReplicationInfo Scorer)
{
    local int High,Low;
    local Controller C;
    local UTComp_PRI U;
    if (bGameEnded || InWarmup())
        return;
    if (GameRulesModifiers!=None && GameRulesModifiers.CheckScore(Scorer))
        return;
    if(GetDuelScores(High,Low)==2)
        for(C=Level.ControllerList;C!=None;C=C.NextController)
            if(C.bIsPlayer && C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator)
            {
                U=class'UTComp_Util'.static.GetUTCompPRI(C.PlayerReplicationInfo);
                if(U!=None) U.LargestDeficit=Max(U.LargestDeficit,High-int(C.PlayerReplicationInfo.Score));
            }
    if (bGoldenFrag)
    {
        if (Scorer!=None && Scorer.Score>=GoldenFragTarget)
        {
            if(Scorer==LastScorer) WinningShot=LastShot;
            EndGame(Scorer,"GoldenFrag");
        }
    }
    else if (GetDuelScores(High,Low)>=2 && CalculateRemaining(TimeLimit,ElapsedTime,High,Low)==0)
        BeginGoldenFrag();
    UpdateGoldenClock();
}

function bool CheckEndGame(PlayerReplicationInfo Winner, string Reason)
{
    if (Reason ~= "TimeLimit" || Reason ~= "fraglimit")
        return false;
    return Super.CheckEndGame(Winner,Reason);
}

function EndGame(PlayerReplicationInfo Winner, string Reason)
{
    // DeathMatch.EndGame accepts only its built-in reason strings.
    // ZA_ClassicDuel translates Forfeit.
    if (Reason ~= "GoldenFrag")
        Super.EndGame(Winner,"triggered");
    else
        Super.EndGame(Winner,Reason);
}

state MatchInProgress
{
    function Timer()
    {
        local Controller C;
        local int High,Low,Count;
        Global.Timer();
        if (bGameEnded)
            return;
        if (!bFinalStartup)
        {
            bFinalStartup=true;
            PlayStartupMessage();
        }
        if (bForceRespawn)
            for (C=Level.ControllerList; C!=None; C=C.NextController)
                if (C.Pawn==None && PlayerController(C)!=None && C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator)
                    PlayerController(C).ServerRestartPlayer();
        if (NeedPlayers() && AddBot() && RemainingBots>0)
            RemainingBots--;
        if (InWarmup())
        {
            UpdateGoldenClock();
            return;
        }
        Count=GetDuelScores(High,Low);
        if (Count>=2)
        {
            bHadTwoPlayers=true;
            ElapsedTime++;
            GameReplicationInfo.ElapsedTime=ElapsedTime;
            if (!bGoldenFrag && CalculateRemaining(TimeLimit,ElapsedTime,High,Low)==0)
                BeginGoldenFrag();
        }
        UpdateGoldenClock();
    }
}

function Logout(Controller Exiting)
{
    local Controller C;
    local bool WasPlayer;
    WasPlayer=Exiting.PlayerReplicationInfo!=None && !Exiting.PlayerReplicationInfo.bOnlySpectator;
    Super.Logout(Exiting);
    if (!WasPlayer || !bHadTwoPlayers || bGameEnded || InWarmup())
        return;
    for (C=Level.ControllerList; C!=None; C=C.NextController)
        if (C!=Exiting && C.bIsPlayer && C.PlayerReplicationInfo!=None && !C.PlayerReplicationInfo.bOnlySpectator)
        {
            EndGame(C.PlayerReplicationInfo,"Forfeit");
            return;
        }
}

defaultproperties
{
    GameName="Golden Frag Duel"
    Description="Duel with a dynamic timer: each point of score difference removes 30 seconds. When time expires, the target freezes at the leader's score plus one. Either player can reach it to win."
    Acronym="GFD"
    MapPrefix="DM"
    TimeLimit=12
    GoalScore=0
    MaxPlayers=2
    MaxSpectators=16
    MinPlayers=0
    MaxLives=0
    bWeaponStay=False
    bAllowTrans=False
}
