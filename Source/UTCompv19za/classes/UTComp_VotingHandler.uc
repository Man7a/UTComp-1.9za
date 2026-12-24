

class UTComp_VotingHandler extends Info;

CONST fVOTINGTIMER = 1.0;
var float fVotingTime;
var float fVotingPercent;

var byte CurrentVoteID;
var byte iOldVoteID;

var string sVotingOptions;
var string ProposedCycle;

var string sVotingOptionsAlt;
var int VoteSwitch;
var int VoteSwitch2;
var bool bAdminBypassVote;
var bool bVoteFailed;
var string CallingPlayer;

var MutUTComp UTCompMutator;

// A map or mode vote that passed during a live duel without both duelists.
var byte HeldID, HeldSwitch, HeldSwitch2;
var string HeldOptions, HeldOptionsAlt, HeldCycle;
var bool bDuelistsAgreed, bPassedByAdmin;

function bool DuelInProgress()
{
    return ZA_ClassicDuel(Level.Game)!=None && ZA_ClassicDuel(Level.Game).LiveDuel();
}

function HoldVote()
{
    HeldID=CurrentVoteID;
    HeldSwitch=VoteSwitch;
    HeldSwitch2=VoteSwitch2;
    HeldOptions=sVotingOptions;
    HeldOptionsAlt=sVotingOptionsAlt;
    HeldCycle=ProposedCycle;
    Level.Game.Broadcast(self,"Vote passed. The change happens when this duel ends.");
}

// True when the held vote has started a map change.
function bool ApplyHeldVote()
{
    if(HeldID==255) return false;
    CurrentVoteID=HeldID;
    VoteSwitch=HeldSwitch;
    VoteSwitch2=HeldSwitch2;
    sVotingOptions=HeldOptions;
    sVotingOptionsAlt=HeldOptionsAlt;
    ProposedCycle=HeldCycle;
    HeldID=255;
    TakeActionOnVote(CurrentVoteID,VoteSwitch,sVotingOptions);
    ResetVoting();
    return Level.NextURL!="";
}

static function int MapCycleLimit()
{
    return 15;
}

function bool ValidCycle(string FirstMap,string Cycle,int Mode)
{
    local array<string> Names,Installed;
    local int I,J;
    if(Len(Cycle)>900 || Cycle=="" || Mode>=UTCompMutator.VotingGameType.Length) return false;
    Split(Cycle,",",Names);
    if(Names.Length<1 || Names.Length>MapCycleLimit() || !(Names[0]~=FirstMap)) return false;
    Level.Game.LoadMapList("",Installed);
    for(I=0;I<Names.Length;I++)
    {
        if(Names[I]=="" || InStr(Names[I],"?")>=0 || !MatchesGametypePrefix(Names[I],UTCompMutator.VotingGameType[Mode].GameTypeOptions)) return false;
        for(J=0;J<I;J++) if(Names[J]~=Names[I]) return false;
        for(J=0;J<Installed.Length;J++) if(Names[I]~=Installed[J]) break;
        if(J==Installed.Length) return false;
    }
    return true;
}

function InitializeVoting()
{
    SetTimer(fVOTINGTIMER, true);
}

function bool StartVote(byte b, byte p, string Options, optional string Caller, optional byte P2, optional string Options2, optional bool bAdminBypass)
{
    local int Sep;
    local string Cycle;
    if (b == 11 && (!UTCompMutator.bEnableVoting || !UTCompMutator.bAllowDodgeButtonVoting
        || p > 1 || (p == 1) == UTCompMutator.bEnableDodgeButton))
        return false;
    if (b == 12 && (!UTCompMutator.bEnableVoting || ZA_ClassicDuel(Level.Game) == None))
        return false;
    if(CurrentVoteID==255)
    {
        if(b==6)
        {
            if(p>=UTCompMutator.VotingGameType.Length) return false;
            Sep=InStr(Options,"|");
            if(Sep>=0)
            {
                Cycle=Mid(Options,Sep+1);
                Options=Left(Options,Sep);
                if(!ValidCycle(Options,Cycle,p)) return false;
            }
            if(Options=="" || InStr(Options,"?")>=0) return false;
        }
        ProposedCycle=Cycle;
        CurrentVoteID=b;
        VoteSwitch=p;
        VoteSwitch2=p2;
        sVotingOptions=Options;
        sVotingOptionsAlt=Options2;
        fVotingTime=default.fVotingTime;
        bAdminBypassVote=bAdminBypass;
        CallingPlayer = Caller;
        return true;
    }
    return false;
}

function Timer()
{
    if(!UTcompMutator.bEnableVoting)
        return;

    if(VoteInProgress() && !TimedOut() && VotePasses())
    {
        if((CurrentVoteID==6 || CurrentVoteID==7) && DuelInProgress() && !bDuelistsAgreed && !bPassedByAdmin)
            HoldVote();
        else
            TakeActionOnVote(CurrentVoteID, VoteSwitch, sVotingOptions);
        ResetVoting();
    }
}

function ResetVoting()
{
    ProposedCycle="";
    VoteSwitch=255;
    CurrentVoteID=255;
    iOldVoteID=255;
}

function bool TimedOut()
{
    fVotingTime-=fVOTINGTIMER;
    if(fVotingTime<=0)
    {
        CurrentVoteID=255;
        iOldVoteID=255;
        if(bVoteFailed)
        {
            NotifyPlayersFail();
            bVoteFailed=false;
        }
        else
            NotifyPlayersTimeOut();
        return true;
    }
    return false;
}

function string MergeAirborneOption(string URL, string Setting)
{
    local array<string> Fields;
    local int N;
    local string Result;
    Split(URL, "?", Fields);
    Result = Fields[0];
    for (N=1; N<Fields.Length; N++)
        if (!(Left(Fields[N],16) ~= "AirborneBalance="))
            Result = Result $ "?" $ Fields[N];
    return Result $ "?" $ Setting;
}

function TakeActionOnVote(byte VoteType, byte VoteSwitch, string Options)
{
    local string S;
    local array<String> Parts, Parts2;
    local int i, j;
    local bool bMutatorFound, bUseAdren, bUseSuper, bfoundadren, bfoundsuper;

    fVotingTime=0;

    if(VoteType==1 && UTCompMutator.bEnableBrightskinsVoting)
    {
        UTCompMutator.EnableBrightSkinsMode=Min(VoteSwitch+1, 3);
        UTCompMutator.default.EnableBrightSkinsMode=Min(VoteSwitch+1, 3);
        UTCompMutator.RepInfo.EnableBrightSkinsMode=Min(VoteSwitch+1, 3);
    }
    else if(VoteType==2 && UTCompMutator.bEnableHitSoundsVoting)
    {
        UTCompMutator.EnableHitSoundsMode=Min(VoteSwitch, 2);
        UTCompMutator.default.EnableHitSoundsMode=Min(VoteSwitch, 2);
        UTCompMutator.RepInfo.EnableHitSoundsMode=Min(VoteSwitch, 2);
    }
    else if(VoteType==3 && UTCompMutator.bEnableTeamOverlayVoting)
    {
        UTCompMutator.bEnableTeamOverlay=(VoteSwitch==1);
        UTCompMutator.default.bEnableTeamOverlay=(VoteSwitch==1);
        UTCompMutator.RepInfo.bEnableTeamOverlay=(VoteSwitch==1);
    }
    else if(VoteType==4 && UTCompMutator.bEnableWarmupVoting)
    {
        UTCompMutator.bEnableWarmup=(VoteSwitch==1);
        UTCompMutator.default.bEnableWarmup=(VoteSwitch==1);
        UTCompMutator.RepInfo.bEnableWarmup=(VoteSwitch==1);
    }
    else if(VoteType==5 && UTCompMutator.WarmupClass!=None && (UTCompMutator.bEnableMapVoting || UTCompMutator.bAllowRestartVoteEvenIfMapVotingIsTurnedOff) )
    {
        UTCompMutator.WarmupClass.SoftRestart();
    }
    else if(VoteType==6 && UTCompMutator.bEnableGameTypeVoting && UTCompMutator.bEnableMapVoting)
    {
        if ((UTCompMutator.bForceMapVoteMatchPrefix && !MatchesGametypePrefix(sVotingOptions, UTCompMutator.VotingGameType[Voteswitch].GameTypeOptions))
            || !ValidVotingOptions(sVotingOptions)
            || !ValidVotingOptions(sVotingOptionsAlt))
        {
            BroadcastLocalizedMessage(class'UTComp_VoteFailed');
            return;
        }
        S=sVotingOptions$UTCompMutator.VotingGameType[Voteswitch].GameTypeOptions$"?MaxPlayers="$Min(VoteSwitch2, UTCompMutator.ServerMaxPlayers);

        Split(S,"?",Parts);
        for(i=0; i<Parts.Length; i++)
        {
            if(Left(Parts[i],7)~="Mutator")
            {
               bMutatorFound=True;
               for(j=0; j<UTCompMutator.AlwaysUseThisMutator.Length; j++)
                  Parts[i]=Parts[i]$","$UTCompMutator.AlwaysUseThisMutator[j];
            }
        }

        S=Parts[0];
        for(i=1; i<Parts.Length; i++)
        {
            S=S$"?"$Parts[i];
        }
        if(!bMutatorFound)
        {
            S=S$"?Mutator=";

            if(UTCompMutator.AlwaysUseThisMutator.Length>0)
            {
                S=S$UTCompMutator.AlwaysUseThisMutator[0];
            }
            for(j=1; j<UTCompMutator.AlwaysUseThisMutator.Length; j++)
                S=S$","$UTCompMutator.AlwaysUseThisMutator[j];
        }
        bMutatorFound=False;
        if(UTCompMutator.bEnableAdvancedVotingOptions)
        {
            split(sVotingOptionsAlt, "?", Parts2);

            for(j=0; j<Parts2.Length; j++)
            {
                if(Left(Parts2[j],16) ~= "AirborneBalance="
                    && (Mid(Parts2[j],16) ~= "true" || Mid(Parts2[j],16) ~= "false"))
                {
                    S = MergeAirborneOption(S, Parts2[j]);
                }
                //Add DD
                else if(Left(Parts2[j], 13)~="DoubleDamage="
                && (Right(Parts2[j], Len(Parts2[j])-13)~="True" || Right(Parts2[j], Len(Parts2[j])-13)~="False"))
                {
                    if(InstrNonCaseSensitive(S, "DoubleDamage="))
                    {
                        for(i=0; i<Parts.Length; i++)
                        {
                            if(Left(Parts[i], 13)~="DoubleDamage=")
                                S=Repl(S,Parts[i],Parts2[j]);
                        }
                    }
                    else
                        S=S$"?"$Parts2[j];
                }
                //Add GrenadesOnSpawn
                else if(Left(Parts2[j], 16)~="GrenadesOnSpawn=")
                {
                    if(InstrNonCaseSensitive(S, "GrenadesOnSpawn="))
                    {
                        for(i=0; i<Parts.Length; i++)
                        {
                            if(Left(Parts[i], 16)~="GrenadesOnSpawn=")
                                S=Repl(S,Parts[i],Parts2[j]);
                        }
                    }
                    else
                        S=S$"?"$Parts2[j];
                }
                else if(Left(Parts2[j], 20)~="TimedOverTimeLength=")
                {
                    if(InstrNonCaseSensitive(S, "TimedOverTimeLength="))
                    {
                        for(i=0; i<Parts.Length; i++)
                        {
                            if(Left(Parts[i], 20)~="TimedOverTimeLength=")
                                S=Repl(S,Parts[i],Parts2[j]);
                        }
                    }
                    else
                        S=S$"?"$Parts2[j];
                }
                //Add WepStay
                else if(Left(Parts2[j], 11)~="WeaponStay="
                && (Right(Parts2[j], Len(Parts2[j])-11)~="True" || Right(Parts2[j], Len(Parts2[j])-11)~="False"))
                {
                    if(InstrNonCaseSensitive(S, "WeaponStay="))
                    {
                        for(i=0; i<Parts.Length; i++)
                        {
                            if(Left(Parts[i], 11)~="WeaponStay=")
                                S=Repl(S,Parts[i],Parts2[j]);
                        }
                    }
                    else
                        S=S$"?"$Parts2[j];
                }
                //Add GoalScore
                else if(Left(Parts2[j], 10)~="GoalScore=")
                {
                    if(InstrNonCaseSensitive(S, "GoalScore="))
                    {
                        for(i=0; i<Parts.Length; i++)
                        {
                            if(Left(Parts[i], 10)~="GoalScore=")
                                S=Repl(S,Parts[i],Parts2[j]);
                        }
                    }
                    else
                        S=S$"?"$Parts2[j];
                }
                //Add TimeLimit
                else if(Left(Parts2[j], 10)~="TimeLimit=")
                {
                    if(InstrNonCaseSensitive(S, "TimeLimit="))
                    {
                        for(i=0; i<Parts.Length; i++)
                        {
                            if(Left(Parts[i], 10)~="TimeLimit=")
                                S=Repl(S,Parts[i],Parts2[j]);
                        }
                    }
                    else
                        S=S$"?"$Parts2[j];
                }
                //Add SuperWeps/Adren
                else if(Left(Parts2[j],6)~="Adren=")
                {
                    bFoundAdren=True;
                    bUseAdren=(Right(Parts2[j], Len(Parts2[j])-6)~="False");
                }
                else if(Left(Parts2[j],10)~="SuperWeps=")
                {
                    bFoundSuper=True;
                    bUseSuper=(Right(Parts2[j], Len(Parts2[j])-10)~="False");
                }
            }
            for(i=0; i<UTCompMutator.AlwaysUseThisMutator.Length; i++)
            {
               if(UTCompMutator.AlwaysUseThisMutator[i]~="xGame.MutNoAdrenaline")
                   bUseAdren=False;
               if(UTCompMutator.AlwaysUseThisMutator[i]~="xWeapons.MutNoSuperWeapon")
                   bUseSuper=False;
            }

            if(bFoundAdren || bFoundSuper)
            {
                if(InstrNonCaseSensitive(S, "Mutator="))
                {
                    if(bFoundAdren && bUseAdren)
                    {
                        if(instrNonCaseSensitive(S, "xGame.MutNoAdrenaline"))
                        {
                            S=repl(S, ",xGame.MutNoAdrenaline", "");
                            S=repl(S, "=xGame.MutNoAdrenaline,", "=");
                            S=repl(S, "xGame.MutNoAdrenaline", "");
                        }
                    }
                    if(bFoundSuper && bUseSuper)
                    {
                        if(InstrNonCaseSensitive(S, "xWeapons.MutNoSuperWeapon"))
                        {
                            S=repl(S, ",xWeapons.MutNoSuperWeapon", "");
                            S=repl(S, "=xWeapons.MutNoSuperWeapon,", "=");
                            S=repl(S, "xWeapons.MutNoSuperWeapon", "");
                        }
                    }
                    if(bFoundAdren && !bUseAdren)
                    {
                        if(!instrNonCaseSensitive(S, "xGame.MutNoAdrenaline"))
                            S=Repl(S, "Mutator=", "Mutator=xGame.MutNoAdrenaline,");
                    }
                    if(bFoundSuper && !bUseSuper)
                    {
                        if(!instrNonCaseSensitive(S, "xWeapons.MutNoSuperWeapon"))
                            S=Repl(S, "Mutator=", "Mutator=xWeapons.MutNoSuperWeapon,");
                    }
                }
                else
                {
                    if(bFoundSuper && bFoundAdren)
                    {
                        if(bUseSuper && bUseAdren)
                            S=S$"?Mutator=xGame.MutNoAdrenaline,xWeapons.MutNoSuperWeapon";
                        else if(bUseSuper)
                           S=S$"?Mutator=xWeapons.MutNoSuperWeapon";
                        else if(bUseAdren)
                           S=S$"?Mutator=xGame.MutNoAdrenaline";
                    }
                    else if(bFoundSuper && bUseSuper)
                        S=S$"?Mutator=xWeapons.MutNoSuperWeapon";
                    else if(bFoundAdren && bUseAdren)
                        S=S$"?Mutator=xGame.MutNoAdrenaline";
                }
            }
        }
        if(UTComp_AimArenaDoubles(Level.Game)!=None)
            UTComp_AimArenaDoubles(Level.Game).SaveTeamRoster(true);
        // Only the two-player stock 1v1 preset gets winner-stays queue behaviour.
        if(UTCompMutator.VotingGameType[VoteSwitch].GametypeName~="1v1" && VoteSwitch2==2 &&
           Level.Game.ParseOption(UTCompMutator.VotingGameType[VoteSwitch].GameTypeOptions,"Game")~="XGame.xDeathMatch")
            S=Repl(S,Level.Game.ParseOption(UTCompMutator.VotingGameType[VoteSwitch].GameTypeOptions,"Game"),"UTCompv19za.ZA_ClassicDuel");
        S $= class'UTComp_GameRules'.static.CycleTravelOption(Level,ProposedCycle);
        Level.ServerTravel(S,False);
    }
    else if(VoteType==7 && UTCompMutator.bEnableMapVoting)
    {
        if(!UTCompMutator.bForceMapVoteMatchPrefix || Left(sVotingOptions, Len(Level.Game.MapPrefix))~=Level.Game.MapPrefix)
        {
            // Should only contain a map name! No other options.
            if (InstrNonCaseSensitive(sVotingOptions, "?"))
            {
                Log("UTComp_Vote: Tried to vote for a map change, but specified advanced parameters:"@sVotingOptions);
                BroadcastLocalizedMessage(class'UTComp_VoteFailed');
            }
            else
            {
                if(UTComp_AimArenaDoubles(Level.Game)!=None)
                    UTComp_AimArenaDoubles(Level.Game).SaveTeamRoster(true);
                S="off";
                if(UTCompMutator.RepInfo!=None)
                {
                    Split(UTCompMutator.RepInfo.GetActiveMapCycle(),",",Parts);
                    for(i=0;i<Parts.Length;i++)
                        if(Parts[i]~=sVotingOptions) S=UTCompMutator.RepInfo.GetActiveMapCycle();
                }
                Level.ServerTravel(sVotingOptions $ class'UTComp_GameRules'.static.CycleTravelOption(Level,S),False);
            }
        }
        else
            BroadcastLocalizedMessage(class'UTComp_VoteFailed');
    }
    else if(VoteType==8 && UTCompMutator.bEnableTimedOvertimeVoting)
    {
        UTCompMutator.bEnableTimedOverTime=(VoteSwitch==1);
        UTCompMutator.default.bEnableTimedOverTime=(VoteSwitch==1);
        UTCompMutator.RepInfo.bEnableTimedOverTime=(VoteSwitch==1);
    }
    else if(VoteType==9 && UTCompMutator.bEnableEnhancedNetCodeVoting)
    {
        UTCompMutator.bEnableEnhancedNetCode=(VoteSwitch==1);
        UTCompMutator.default.bEnableEnhancedNetCode=(VoteSwitch==1);
        UTCompMutator.RepInfo.bEnableEnhancedNetCode=(VoteSwitch==1);
    }
    else if(VoteType==10 && UTCompMutator.bEnableForwardVoting)
    {
        UTCompMutator.bForward=(VoteSwitch==1);
        UTCompMutator.default.bForward=(VoteSwitch==1);
    }
    else if (VoteType == 12)
    {
        if(UTCompMutator.PlayerQueue!=None) UTCompMutator.PlayerQueue.bRotateWinner=true;
        Level.Game.Broadcast(self,"The winner of this duel moves to the back of the queue.");
        return;
    }
    else if (VoteType == 11 && UTCompMutator.bAllowDodgeButtonVoting)
    {
        UTCompMutator.bEnableDodgeButton = VoteSwitch == 1;
        UTCompMutator.default.bEnableDodgeButton = UTCompMutator.bEnableDodgeButton;
        UTCompMutator.RepInfo.bEnableDodgeButton = UTCompMutator.bEnableDodgeButton;
    }
    UTCompMutator.static.StaticSaveConfig();
}

function bool ValidMutator(string mutatorsString)
{
    local array<string> mutators;
    local int i;
    local int j;

    Split(mutatorsString, ",", mutators);
    for(i = 0; i < mutators.length; i++)
    {
        if (mutators[i] ~= "xGame.MutNoAdrenaline" || mutators[i] ~= "xWeapons.MutNoSuperWeapon")
            continue;

        for (j = 0; j < UTCompMutator.AlwaysUseThisMutator.length; j++)
        {
            if (UTCompMutator.AlwaysUseThisMutator[j] ~= mutators[i])
                continue;
        }

        Log("UTComp_Vote: Invalid voted mutator:"@mutators[i]);

        return false;
    }

}

function bool ValidVotingOptions(string votingOptions)
{
    local array<string> Fields;
    local int I,Sep;
    local string Key,V;
    if(InStr(votingOptions,"?")<0) return true;
    if(Left(votingOptions,1)!="?" || !UTCompMutator.bEnableAdvancedVotingOptions) return false;
    Split(votingOptions,"?",Fields);
    for(I=0;I<Fields.Length;I++)
    {
        if(Fields[I]=="") continue;
        Sep=InStr(Fields[I],"=");
        if(Sep<1) return false;
        Key=Caps(Left(Fields[I],Sep));
        V=Mid(Fields[I],Sep+1);
        switch(Key)
        {
            case "AIRBORNEBALANCE": case "DOUBLEDAMAGE": case "WEAPONSTAY": case "ADREN": case "SUPERWEPS":
                if(!(V~="true" || V~="false")) return false;
                break;
            case "GOALSCORE": case "TIMELIMIT": case "GRENADESONSPAWN": case "TIMEDOVERTIMELENGTH":
                if(string(int(V))!=V || int(V)<0) return false;
                break;
            default: return false;
        }
    }
    return true;
}

static function string VoteMapPrefix(string Options)
{
    local class<GameInfo> G;
    local string GameClassName;
    GameClassName=class'GameInfo'.static.ParseOption(Options,"Game");
    if(GameClassName!="")
        G=class<GameInfo>(DynamicLoadObject(GameClassName,class'Class',true));
    if(G!=None) return G.default.MapPrefix;
    return "";
}

static function bool MatchesGametypePrefix(string MapName,string Options)
{
    local string Prefix;
    Prefix=VoteMapPrefix(Options);
    return Prefix!="" && (Left(MapName,Len(Prefix)+1)~=(Prefix $ "-"));
}

simulated function bool InStrNonCaseSensitive(String S, string S2)
{                                //S2 in S
    local int i;
    for(i=0; i<=(Len(S)-Len(S2)); i++)
    {
        if(Mid(S, i, Len(s2))~=S2)
            return true;
    }
    return false;
}


function bool VoteInProgress()
{
    if(CurrentVoteID!=255)
    {
        if(CurrentVoteID!=iOldVoteID)
        {
            NotifyPlayersStart();
            iOldVoteID=CurrentVoteID;
        }
        return true;
    }
    return false;
}

function NotifyPlayersPasses()
{
    NotifyPlayersEnd();
    if(CurrentVoteID==8 || CurrentVoteID==9 || CurrentVoteID==10)
        BroadCastLocalizedMessage(class'UTComp_Vote_Passed', 1);
    else
        BroadCastLocalizedMessage(class'UTComp_Vote_Passed');
}

function NotifyPlayersStart()
{
    NotifyPlayers();
    BroadCastLocalizedMessage(class'UTComp_Vote_Started', CurrentVoteID);
    Level.Game.Broadcast(Self, "A vote has started by "$CallingPlayer$", press F5 to vote.");
}

function NotifyPlayersTimeOut()
{
    NotifyPlayersEnd();
    BroadCastLocalizedMessage(class'UTComp_Vote_TimeOut');
}

function NotifyPlayersFail()
{
    NotifyPlayersEnd();
    BroadCastLocalizedMessage(class'UTComp_Vote_Failed');
}

function NotifyPlayers()
{
    local controller C;
    local UTComp_PRI uPRI;
    for(C=Level.ControllerList; C!=None; C=C.NextController)
    {
        uPRI=None;
        if(PlayerController(C)!=None && C.PlayerReplicationInfo!=None)
            uPRI=Class'UTComp_Util'.static.GetUTCompPRI(C.PlayerReplicationInfo);
        if(uPRI!=None)
        {
            uPRI.CurrentVoteID=CurrentVoteID;
            uPRI.VoteSwitch=VoteSwitch;
            uPRI.VoteSwitch2=VoteSwitch2;
            uPRI.SetVoteCycle(ProposedCycle);
            uPRI.VoteOptions=sVotingOptions;
            uPRI.VoteOptions2=sVotingOptionsAlt;
        }
    }
}

function NotifyPlayersEnd()
{
    local controller C;
    local UTComp_PRI uPRI;
    for(C=Level.ControllerList; C!=None; C=C.NextController)
    {
        uPRI=None;
        if(PlayerController(C)!=None && C.PlayerReplicationInfo!=None)
            uPRI=Class'UTComp_Util'.static.GetUTCompPRI(C.PlayerReplicationInfo);
        if(uPRI!=None)
        {
            uPRI.CurrentVoteID=255;
            uPRI.VoteSwitch=255;
            uPRI.Vote=255;
            uPRI.VoteOptions="";
        }
    }
}

function bool VotePasses()
{
    local Controller C;
    local PlayerController PC;
    local UTComp_PRI uPRI;
    local float fTotalVoteYes;
    local float fTotalVoteNo;
    local float fTotalAbstained;
    local float fSpecAbstained;
    local int ActiveVoters, ActiveYes;
    local bool bDuelistsOnly;

    // Restarting a live duel is up to the two people playing it.
    bDuelistsOnly=CurrentVoteID==5 && DuelInProgress();
    bPassedByAdmin=bAdminBypassVote;

    for(C=Level.ControllerList; C!=None; C=C.NextController)
    {
        uPRI=None;
        PC=PlayerController(C);
        if(PC!=None && C.PlayerReplicationInfo!=None && !PC.bDemoOwner && UTV_BS_xPlayer(PC)==None
            && !(bDuelistsOnly && C.PlayerReplicationInfo.bOnlySpectator))
        {
            uPRI=Class'UTComp_Util'.static.GetUTCompPRI(C.PlayerReplicationInfo);
        }
        if(uPRI!=None)
        {
            if(!C.PlayerReplicationInfo.bOnlySpectator)
            {
                ActiveVoters++;
                if(uPRI.Vote==1) ActiveYes++;
            }
            if(uPRI.Vote==1)
                fTotalVoteYes+=1.0;
            else if(uPRI.Vote==2)
                fTotalVoteNo+=1.0;
            else if(!C.PlayerReplicationInfo.bOnlySpectator)
                fTotalAbstained+=1.0;
            else
                fSpecAbstained+=1.0;
        }
    }
    bDuelistsAgreed=ActiveVoters>0 && ActiveYes==ActiveVoters;
    if(ActiveVoters==0)
        fTotalAbstained+=fSpecAbstained;
    UpdatePlayersOfTotal(fTotalVoteYes, fTotalVoteNo);

     if(fTotalVoteYes>=1.0 && fTotalVoteYes/(fTotalVoteNo+fTotalAbstained+fTotalVoteYes)>=(fVotingPercent/100.0))
     {
         NotifyPlayersPasses();
         return true;
     }

     if(bAdminBypassVote)
     {
         NotifyPlayersPasses();
         bAdminBypassVote=False;
         return true;
     }

     if(fTotalVoteNo>=1.0 && fTotalVoteNo/(fTotalVoteYes+fTotalVoteNo+fTotalAbstained)>(100.0-fVotingPercent)/100.0)
     {
         fVotingTime=0.0;
         bVoteFailed=true;
     }
     return false;
}

function UpdatePlayersOfTotal(float VotedYes, float VotedNo)
{
    local controller C;
    local UTComp_PRI uPRI;

    for(C=Level.ControllerList; C!=None; C=C.NextController)
    {
        uPRI=None;
        if(PlayerController(C)!=None && C.PlayerReplicationInfo!=None)
            uPRI=Class'UTComp_Util'.static.GetUTCompPRI(C.PlayerReplicationInfo);
        if(uPRI!=None)
        {
            uPRI.VotedYes=VotedYes;
            uPRI.VotedNo=VotedNo;
        }
    }
}

defaultproperties
{
     fVotingTime=30.000000
     fVotingPercent=51.000000
     CurrentVoteID=255
     iOldVoteID=255
     HeldID=255
     VoteSwitch=255
     bHidden=True
}
