

class UTComp_Menu_Voting_GameType extends UTComp_Menu_MainMenu;

var automated GUIListBox lb_MapList;

var automated GUIEditBox eb_MapInput;
var automated GUINumericEdit ne_NumPlayers;
var automated GUIComboBox co_GameTypeList;

var automated GUIButton bu_QuickRestart, bu_ChangeMap;

var automated GUILabel l_MapName, l_GameType, l_MaxPlayers;

var automated moCheckBox cb_AirborneBalance;
var automated moCheckBox cb_UseAdvancedOptions;
var automated moCheckBox cb_Adren, cb_DD, cb_SuperWeapons, cb_WeaponStay;

var automated GUINumericEdit ne_GoalScore, ne_TimeLimit, ne_Grenades, ne_OverTime;
var automated GUILabel l_GoalScore, l_TimeLimit, l_grenades, l_OverTime;

var automated GUIButton bu_Refresh,AllMaps,Favorites,Rotation,FavoriteMap,QueueMap,MoveUp,MoveDown;
var automated GUILabel VoteSummary,RulesSummary;
var array<string> DraftMaps;
var int MapView,ReceivedMaps;
var bool bFillingList;
var string DraftPrefix,LoadedCycle;
var UTComp_ServerReplicationInfo CycleInfo;
var UTComp_PRI DraftOwner;

function SyncDraft()
{
    local UTComp_PRI U;
    local string Prefix;
    local int I,Mode;
    local array<string> ActiveMaps;

    Mode=co_GameTypeList.GetIndex();
    if(CycleInfo==None || Mode<0 || Mode>=ArrayCount(CycleInfo.VotingOptions)) return;
    U=BS_xPlayer(PlayerOwner()).UTCompPRI;
    Prefix=class'UTComp_VotingHandler'.static.VoteMapPrefix(CycleInfo.VotingOptions[Mode]);
    if(Prefix==DraftPrefix && U==DraftOwner && LoadedCycle==CycleInfo.GetActiveMapCycle()) return;
    DraftPrefix=Prefix;
    DraftOwner=U;
    LoadedCycle=CycleInfo.GetActiveMapCycle();
    DraftMaps.Length=0;
    if(U!=None)
        for(I=0;I<U.CycleDrafts.Length;I++)
            if(U.CycleDrafts[I].Prefix~=Prefix)
            {
                DraftMaps=U.CycleDrafts[I].Maps;
                return;
            }
    Split(LoadedCycle,",",ActiveMaps);
    for(I=0;I<ActiveMaps.Length;I++)
        if(Prefix!="" && (Left(ActiveMaps[I],Len(Prefix)+1)~=(Prefix $ "-")))
            DraftMaps[DraftMaps.Length]=ActiveMaps[I];
}

function SaveDraft()
{
    local int I;
    if(DraftOwner==None || DraftPrefix=="") return;
    for(I=0;I<DraftOwner.CycleDrafts.Length;I++)
        if(DraftOwner.CycleDrafts[I].Prefix~=DraftPrefix) break;
    if(I==DraftOwner.CycleDrafts.Length) DraftOwner.CycleDrafts.Length=I+1;
    DraftOwner.CycleDrafts[I].Prefix=DraftPrefix;
    DraftOwner.CycleDrafts[I].Maps=DraftMaps;
}

function int FindName(array<string> Names,string MapName)
{
    local int I;
    for(I=0;I<Names.Length;I++) if(Names[I]~=MapName) return I;
    return -1;
}

function string FirstMap()
{
    if(DraftMaps.Length>0) return DraftMaps[0];
    return eb_MapInput.GetText();
}

function string Proposal()
{
    local string S;
    local int I;
    S=FirstMap();
    if(DraftMaps.Length>0)
    {
        S $= "|" $ DraftMaps[0];
        for(I=1;I<DraftMaps.Length;I++) S $= "," $ DraftMaps[I];
    }
    return S;
}

function RefreshProposal(GUIComponent Sender)
{
    local string Pick,Air;
    local int Index;
    if(BS_xPlayer(PlayerOwner()).UTCompPRI!=None && ReceivedMaps!=BS_xPlayer(PlayerOwner()).UTCompPRI.UTCompMapListClient.Length)
    {
        ReceivedMaps=BS_xPlayer(PlayerOwner()).UTCompPRI.UTCompMapListClient.Length;
        if(MapView!=2 && (eb_MapInput.GetText()=="" || eb_MapInput.GetText()==lb_MapList.List.SelectedText())) RefreshMapList();
    }
    if(CycleInfo!=None && (LoadedCycle!=CycleInfo.GetActiveMapCycle() || DraftOwner!=BS_xPlayer(PlayerOwner()).UTCompPRI)) RefreshMapList();
    Pick=lb_MapList.List.SelectedText();
    Index=FindName(DraftMaps,Pick);
    Rotation.Caption="Cycle " $ DraftMaps.Length $ "/15";
    ZA_MenuNavButton(AllMaps).bSelected=MapView==0;
    ZA_MenuNavButton(Favorites).bSelected=MapView==1;
    ZA_MenuNavButton(Rotation).bSelected=MapView==2;
    FavoriteMap.Caption="Favorite";
    if(Settings!=None && FindName(Settings.FavoriteMaps,Pick)>=0) FavoriteMap.Caption="Unfavorite";
    QueueMap.Caption="Add to cycle";
    if(Index>=0) QueueMap.Caption="Remove";
    else if(DraftMaps.Length>=15) QueueMap.Caption="Cycle full";
    SetControlEnabled(FavoriteMap,Pick!="" && Settings!=None);
    SetControlEnabled(QueueMap,Pick!="" && (Index>=0 || DraftMaps.Length<class'UTComp_VotingHandler'.static.MapCycleLimit()));
    SetControlEnabled(MoveUp,Index>0);
    SetControlEnabled(MoveDown,Index>=0 && Index<DraftMaps.Length-1);
    Air="off";
    if(cb_AirborneBalance.IsChecked()) Air="on";
    l_MapName.Caption="Map name";
    if(DraftMaps.Length>0) l_MapName.Caption="Map selection";
    VoteSummary.Caption=co_GameTypeList.GetText() $ "  /  " $ FirstMap();
    RulesSummary.Caption=ne_NumPlayers.Value $ " players  /  " $ ne_TimeLimit.Value $ " min";
    if(int(ne_TimeLimit.Value)==0) RulesSummary.Caption=ne_NumPlayers.Value $ " players  /  Unlimited";
    if(int(ne_GoalScore.Value)>0) RulesSummary.Caption $= "  /  " $ ne_GoalScore.Value $ " to win";
    RulesSummary.Caption $= "  /  Balance " $ Air;
    if(Len(Proposal())-Len(FirstMap())-1>900)
        RulesSummary.Caption="Map names exceed 900 characters. Remove a map.";
    SetControlEnabled(bu_ChangeMap,FirstMap()!="" && Len(Proposal())-Len(FirstMap())-1<=900);
}

function ChangeMapView(int View)
{
    MapView=View;
    RefreshMapList();
    RefreshProposal(None);
}


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{

    Super.Initcomponent(MyController, MyOwner);
    ne_Grenades.SetValue(4);
    Blehz();
}

function InternalOnChange( GUIComponent C )
{
    Switch(C)
    {
       case lb_MapList:  if(!bFillingList) eb_MapInput.SetText(lb_MapList.List.SelectedText()); break;
       case cb_UseAdvancedOptions: NewFunc(); break;
       case co_GameTypeList:
           if(DraftOwner!=None && co_GameTypeList.GetIndex()>=0)
               DraftOwner.LastDraftMode=co_GameTypeList.GetText();
           NewFunc(); RefreshMapList(); NE_numPlayersSetValue(); break;

    }
}

function Blehz()
{
    local UTComp_ServerReplicationInfo RepInfo;
    local int i,InitialMode;
    local string LastMode;

    foreach PlayerOwner().DynamicActors(class'UTComp_ServerReplicationInfo', RepInfo)
        break;
    CycleInfo=RepInfo;
    if(BS_xPlayer(PlayerOwner()).UTCompPRI!=None)
        LastMode=BS_xPlayer(PlayerOwner()).UTCompPRI.LastDraftMode;
    InitialMode=-1;
    co_GameTypeList.ReadOnly(False);
    co_GameTypeList.Clear();
    for(i=0; RepInfo!=None && i<ArrayCount(RepInfo.VotingNames); i++)
    {
        if(RepInfo.VotingNames[i]!="")
            co_GameTypeList.AddItem(RepInfo.VotingNames[i]);
    }
    if(LastMode!="") InitialMode=co_GameTypeList.FindIndex(LastMode);
    if(InitialMode<0 && RepInfo!=None && PlayerOwner().GameReplicationInfo!=None)
        for(i=0;i<co_GameTypeList.ItemCount();i++)
            if(class'GameInfo'.static.ParseOption(RepInfo.VotingOptions[i],"Game")~=PlayerOwner().GameReplicationInfo.GameClass)
            { InitialMode=i; break; }
    if(InitialMode<0 && RepInfo!=None && RepInfo.GetActiveMapCycle()!="")
        for(i=0;i<co_GameTypeList.ItemCount();i++)
            if(class'UTComp_VotingHandler'.static.MatchesGametypePrefix(RepInfo.GetActiveMapCycle(),RepInfo.VotingOptions[i]))
            { InitialMode=i; break; }
    if(InitialMode>=0) co_GameTypeList.SetIndex(InitialMode);
    co_GameTypeList.ReadOnly(True);

 /*   if(RepInfo!=None && !RepInfo.bEnableWarmup)
        bu_QuickRestart.DisableMe();
    else
       bu_QuickRestart.EnableMe();  */
    if(RepInfo==None) return;
    ne_NumPlayers.SetValue(RepInfo.MaxPlayersClone);
    NE_NumPlayersSetValue();
    ne_NumPlayers.MaxValue=RepInfo.ServerMaxPlayers;

    l_MaxPlayers.Caption="Player limit";

    bu_QuickRestart.DisableMe();
    Newfunc();
}

function NE_NumPlayersSetValue()
{
    local int i;
    local string S;
    S = co_gameTypeList.GetText();
    if(S == "1v1" || S == "Golden Frag Duel")
        i = 2;
    else if(S == "2v2 Aim Arena")
        i = 4;
    else if(S == "FFA")
        i = 8;
    else if(S == "Team Deathmatch")
        i = 8;
    else if(S == "Capture the Flag")
        i = 10;
    else if(S == "Onslaught")
        i = 12;
    else if(S == "Assault")
        i = 12;
    else if(S == "Double Domination")
        i = 8;
    else if(S == "Bombing Run")
        i =10;
    else if(S == "Clan Arena")
        i =8;
    else
        return;
    ne_numPlayers.SetValue(i);
}

function NewFunc()
{
    local UTComp_ServerReplicationInfo RepInfo;
    local array<string> Parts;
    local int i;
    local bool MutsFound, ddFound;

    foreach PlayerOwner().DynamicActors(class'UTComp_ServerReplicationInfo', RepInfo)
        break;

    if(RepInfo==None || RepInfo.bEnableAdvancedVotingOptions)
        cb_UseAdvancedOptions.EnableMe();
    else
        cb_UseAdvancedOptions.DisableMe();

    if(cb_UseAdvancedOptions.IsChecked() && (RepInfo==None || RepInfo.bEnableAdvancedVotingOptions))
    {
         ne_GoalScore.EnableMe();
         ne_TimeLimit.EnableMe();
         ne_Grenades.EnableMe();
         ne_OverTime.EnableMe();
         cb_AirborneBalance.EnableMe();
         cb_Adren.EnableMe();
         cb_DD.EnableMe();
         cb_SuperWeapons.EnableMe();
         cb_WeaponStay.EnableMe();
         l_GoalScore.EnableMe();
         l_TimeLimit.EnableMe();
         l_Grenades.EnableMe();
         l_OverTime.EnableMe();
    }
    else
    {
         ne_GoalScore.disableme();
         ne_TimeLimit.disableme();
         ne_Grenades.DisableMe();
         ne_OverTime.DisableMe();
         cb_AirborneBalance.DisableMe();
         cb_Adren.disableme();
         cb_DD.disableme();
         cb_SuperWeapons.disableme();
         cb_WeaponStay.disableme();
         l_GoalScore.disableme();
         l_TimeLimit.disableme();
         l_Grenades.disableme();
         l_OverTime.disableme();
    }

    cb_DD.bVisible=cb_UseAdvancedOptions.IsChecked();
    cb_SuperWeapons.bVisible=cb_UseAdvancedOptions.IsChecked();
    cb_Adren.bVisible=cb_UseAdvancedOptions.IsChecked();
    cb_WeaponStay.bVisible=cb_UseAdvancedOptions.IsChecked();
    ne_GoalScore.bVisible=cb_UseAdvancedOptions.IsChecked();
    ne_TimeLimit.bVisible=cb_UseAdvancedOptions.IsChecked();
    ne_Grenades.bVisible=cb_UseAdvancedOptions.IsChecked();
    ne_OverTime.bVisible=cb_UseAdvancedOptions.IsChecked();
    l_GoalScore.bVisible=cb_UseAdvancedOptions.IsChecked();
    l_TimeLimit.bVisible=cb_UseAdvancedOptions.IsChecked();
    l_Grenades.bVisible=cb_UseAdvancedOptions.IsChecked();
    l_OverTime.bVisible=cb_UseAdvancedOptions.IsChecked();
    l_GoalScore.Caption="Goal score";
    if(co_GameTypeList.GetText() == "Golden Frag Duel")
    {
        ne_NumPlayers.SetValue(2);
        ne_NumPlayers.DisableMe();
        ne_GoalScore.SetValue(0);
        ne_GoalScore.DisableMe();
        ne_OverTime.SetValue(0);
        ne_OverTime.DisableMe();
        l_GoalScore.Caption="Auto Frag Target";
    }
    else if(co_GameTypeList.GetText() == "2v2 Aim Arena")
    {
        ne_NumPlayers.SetValue(4);
        ne_NumPlayers.DisableMe();
        ne_OverTime.SetValue(0);
        ne_OverTime.DisableMe();
        l_GoalScore.Caption="Rounds to Win";
    }
    else
        ne_NumPlayers.EnableMe();
    if(RepInfo==None)
        return;
    cb_AirborneBalance.Checked(RepInfo.bUseAirborneBalance);

    if(co_GameTypeList.GetIndex()>=0 &&  co_GameTypeList.GetIndex()<ArrayCount(RepInfo.VotingOptions))
        Split(RepInfo.VotingOptions[co_GameTypeList.GetIndex()], "?", Parts);
    for(i=0; i<Parts.Length; i++)
    {
        if(Left(Parts[i],10)~="GoalScore=")
        {
            ne_GoalScore.SetValue(int(Right(Parts[i], Len(Parts[i])-10)));
        }
        else if(Left(Parts[i],16)~="AirborneBalance=")
            cb_AirborneBalance.Checked(Mid(Parts[i],16) ~= "true");
        else if(Left(Parts[i],10)~="TimeLimit=")
        {
            ne_TimeLimit.SetValue(int(Right(Parts[i], Len(Parts[i])-10)));
        }
        else if(Left(Parts[i],16)~="GrenadesOnSpawn=")
        {
            ne_Grenades.SetValue(int(Right(Parts[i], Len(Parts[i])-16)));
        }
        else if(Left(Parts[i],20)~="TimedOverTimeLength=")
        {
            ne_OverTime.SetValue(int(Right(Parts[i], Len(Parts[i])-20)));
        }
        else if(Left(Parts[i],8)~="Mutator=")
        {
            cb_Adren.Checked(!InStrNonCaseSensitive(Parts[i], "xGame.MutNoAdrenaline"));
            cb_SuperWeapons.Checked(!InStrNonCaseSensitive(Parts[i], "xWeapons.MutNoSuperWeapon"));
            MutsFound=True;
        }
        else if(Left(Parts[i],13)~="DoubleDamage=")
        {
             cb_DD.Checked(Right(Parts[i], Len(Parts[i])-13)~="True");
             ddFound=True;
        }
        else if(Left(Parts[i],11)~="WeaponStay=")
        {
             cb_WeaponStay.Checked(Right(Parts[i], Len(Parts[i])-11)~="True");
        }
    }
    if(!MutsFound)
    {
       cb_Adren.Checked(True);
       cb_SuperWeapons.Checked(True);
    }
    if(!ddFound)
    {
        cb_DD.Checked(RepInfo==None || RepInfo.bEnableDoubleDamage);
    }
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


function bool InternalOnClick( GUIComponent Sender )
{

    local UTComp_ServerReplicationInfo RepInfo;
    foreach PlayerOwner().DynamicActors(class'UTComp_ServerReplicationInfo', RepInfo)
        break;

    return ClickMatchControl(Sender,RepInfo);
}

function bool ClickMatchControl(GUIComponent Sender, UTComp_ServerReplicationInfo RepInfo)
{
    local string Pick;
    local int I,J;
    Pick=lb_MapList.List.SelectedText();
    if(Sender==AllMaps || Sender==Favorites || Sender==Rotation)
    {
        if(Sender==AllMaps) ChangeMapView(0);
        else if(Sender==Favorites) ChangeMapView(1);
        else ChangeMapView(2);
        return true;
    }
    if(Sender==FavoriteMap && Settings!=None && Pick!="")
    {
        I=FindName(Settings.FavoriteMaps,Pick);
        if(I<0) Settings.FavoriteMaps[Settings.FavoriteMaps.Length]=Pick;
        else Settings.FavoriteMaps.Remove(I,1);
        SaveSettings();
        ChangeMapView(MapView);
        return true;
    }
    if(Sender==QueueMap || Sender==MoveUp || Sender==MoveDown)
    {
        if(Pick=="") return true;
        I=FindName(DraftMaps,Pick);
        if(Sender==QueueMap)
        {
            if(I>=0) DraftMaps.Remove(I,1);
            else if(DraftMaps.Length<class'UTComp_VotingHandler'.static.MapCycleLimit()) DraftMaps[DraftMaps.Length]=Pick;
        }
        else if(I>=0)
        {
            J=I-1;
            if(Sender==MoveDown) J=I+1;
            if(J>=0 && J<DraftMaps.Length)
            {DraftMaps[I]=DraftMaps[J]; DraftMaps[J]=Pick;}
        }
        SaveDraft();
        ChangeMapView(MapView);
        return true;
    }
    switch (Sender)
    {
        case bu_ChangeMap:    if(RepInfo==None || FirstMap()=="" || Len(Proposal())-Len(FirstMap())-1>900) return true;
                              ne_NumPlayers.SetValue(Min(int(ne_NumPlayers.Value), RepInfo.ServerMaxPlayers));
                              if(DraftMaps.Length>0)
                                  BS_xPlayer(PlayerOwner()).CallCycleVote(co_GameTypeList.GetIndex(),DraftMaps,int(ne_NumPlayers.Value),ConstructMapTravelText());
                              else
                                  BS_xPlayer(PlayerOwner()).CallVote(6,co_GameTypeList.GetIndex(),FirstMap(),int(ne_NumPlayers.Value),ConstructMapTravelText());
                              Navigate();  break;
        case  bu_QuickRestart:  BS_xPlayer(PlayerOwner()).CallVote(5);
                              Navigate();  break;
        case bu_Refresh:  RefreshMapList(); break;

    }
    return super.InternalOnClick(Sender);
}

function RefreshMapList()
{
    local int i;
    local UTComp_ServerReplicationInfo RepInfo;
    local string filter,Selected,MapName;
    local int SelectedIndex;
    foreach PlayerOwner().DynamicActors(class'UTComp_ServerReplicationInfo', RepInfo) break;
    CycleInfo=RepInfo;
    SyncDraft();
    filter=DraftPrefix;
    Selected=lb_MapList.List.SelectedText();
    bFillingList=true;
    lb_MapList.List.Clear();
    if(MapView==2)
    {
        for(I=0;I<DraftMaps.Length;I++) lb_MapList.List.Add(DraftMaps[I]);
    }
    else if(BS_xPlayer(PlayerOwner()).UTCompPRI!=None)
    {
        for(I=0;I<BS_xPlayer(PlayerOwner()).UTCompPRI.UTCompMapListClient.Length;I++)
        {
            MapName=BS_xPlayer(PlayerOwner()).UTCompPRI.UTCompMapListClient[I];
            if(filter!="" && !(Left(MapName,Len(filter))~=filter)) continue;
            if(MapView==1 && (Settings==None || FindName(Settings.FavoriteMaps,MapName)<0)) continue;
            lb_MapList.List.Add(MapName);
        }
    }
    SelectedIndex=lb_MapList.List.FindIndex(Selected);
    if(lb_MapList.List.ItemCount>0) lb_MapList.List.SetIndex(Max(0,SelectedIndex));
    bFillingList=false;
    eb_MapInput.SetText(lb_MapList.List.SelectedText());
}

function string ConstructMapTravelText()
{
    local string S;

    if(!cb_UseAdvancedOptions.IsChecked())
        return "";

     S=S$"?AirborneBalance="$GetTrueFalse(cb_AirborneBalance.IsChecked());
     S=S$"?DoubleDamage="$GetTrueFalse(cb_DD.IsChecked());
     S=S$"?Adren="$GetTrueFalse(!cb_Adren.IsChecked());
     S=S$"?Timelimit="$ne_TimeLimit.Value;
     S=S$"?TimedOverTimeLength="$ne_OverTime.Value;
     S=S$"?GrenadesOnSpawn="$ne_Grenades.Value;
     S=S$"?GoalScore="$ne_GoalScore.Value;
     S=S$"?SuperWeps="$GetTrueFalse(!cb_SuperWeapons.IsChecked());
     S=S$"?WeaponStay="$GetTrueFalse(cb_WeaponStay.IsChecked());
     return S;
}

function string GetTrueFalse(bool b)
{
   if(b)
       return "true";
   return "false";
}

event Opened(GUIComponent Sender)
{
    super.Opened(Sender);
    cb_UseAdvancedOptions.Checked(False);
    refreshmaplist();
    Blehz();
    eb_MapInput.SetText(lb_MapList.List.SelectedText());
    RefreshProposal(None); SetTimer(0.35,true);
}
function OnClose(optional bool bCancelled) {KillTimer();Super.OnClose(bCancelled);}

defaultproperties
{
    PageTitle="MATCH SETTINGS"
    PageSubtitle="Pick one map or build a cycle in play order"
    OnTimer=RefreshProposal
    SectionIndex=5
     Begin Object Class=moCheckBox Name=AirborneBalanceCheck
         WinTop=0.452
         WinLeft=0.579
         WinWidth=0.346
         WinHeight=0.034
         Caption="Weapon Balance"
         Hint="Shock and Link beams lose ground push. Link beam keeps 300 airborne push. Link bolts fizzle enemy Shock Cores within twice the normal hit radius and keep going."
     End Object
     cb_AirborneBalance=moCheckBox'AirborneBalanceCheck'
     Begin Object Class=GUIEditBox Name=MapInputEditBox
		WinWidth=0.22
		WinHeight=0.034
		WinLeft=0.706
		WinTop=0.36
         OnActivate=MapInputEditBox.InternalActivate
         OnDeActivate=MapInputEditBox.InternalDeactivate
         OnKeyType=MapInputEditBox.InternalOnKeyType
         OnKeyEvent=MapInputEditBox.InternalOnKeyEvent
     End Object
     eb_MapInput=GUIEditBox'UTComp_Menu_Voting_GameType.MapInputEditBox'

     Begin Object Class=GUINumericEdit Name=MaxPlayersNE
         MinValue=2
		WinWidth=0.172
		WinHeight=0.034
		WinLeft=0.754
		WinTop=0.315
         OnDeActivate=MaxPlayersNE.ValidateValue
     End Object
     ne_NumPlayers=GUINumericEdit'UTComp_Menu_Voting_GameType.MaxPlayersNE'

     Begin Object Class=GUIComboBox Name=MapInputComboBox
		WinWidth=0.22
		WinHeight=0.034
		WinLeft=0.706
		WinTop=0.269
		OnChange=InternalOnChange
         OnKeyEvent=MapInputComboBox.InternalOnKeyEvent
     End Object
     co_GameTypeList=GUIComboBox'UTComp_Menu_Voting_GameType.MapInputComboBox'

     Begin Object Class=GUIButton Name=quickrestartButton
        bVisible=false
        Caption="Restart map"
		WinWidth=0.174000
		WinHeight=0.049875
		WinLeft=0.513750
		WinTop=0.686189
         OnClick=UTComp_Menu_Voting_GameType.InternalOnClick
         OnKeyEvent=quickrestartButton.InternalOnKeyEvent
     End Object
     bu_QuickRestart=GUIButton'UTComp_Menu_Voting_GameType.quickrestartButton'

     Begin Object Class=GUIButton Name=ChangeMapButton
         Caption="Call Vote"
		WinWidth=0.171
		WinHeight=0.044
		WinLeft=0.754
		WinTop=0.778
         OnClick=UTComp_Menu_Voting_GameType.InternalOnClick
         OnKeyEvent=ChangeMapButton.InternalOnKeyEvent
     End Object
     bu_ChangeMap=GUIButton'UTComp_Menu_Voting_GameType.ChangeMapButton'

     Begin Object Class=GUILabel Name=MapNameLabel
         Caption="Map Name"
         TextColor=(B=255,G=255,R=255)
		WinWidth=0.125
		WinHeight=0.032
		WinLeft=0.579
		WinTop=0.36
     End Object
     l_MapName=GUILabel'UTComp_Menu_Voting_GameType.MapNameLabel'

     Begin Object Class=GUILabel Name=gametypeLabel
         Caption="Gametype"
         TextColor=(B=255,G=255,R=255)
		WinWidth=0.14
		WinHeight=0.034
		WinLeft=0.579
		WinTop=0.269
     End Object
     l_GameType=GUILabel'UTComp_Menu_Voting_GameType.gametypeLabel'

     Begin Object Class=GUILabel Name=MaxPlayersLabe
         Caption="Max Players"
         TextColor=(B=255,G=255,R=255)
		WinWidth=0.14
		WinHeight=0.034
		WinLeft=0.579
		WinTop=0.315
     End Object
     l_MaxPlayers=GUILabel'UTComp_Menu_Voting_GameType.MaxPlayersLabe'

     Begin Object class=GUIListBox name=MapListBox
		WinWidth=0.269
		WinHeight=0.292
		WinLeft=0.29
		WinTop=0.327
        bVisibleWhenEmpty=True
        OnChange=InternalOnChange
     End Object
     lb_MapList=GUIListBox'MapListBox'

     Begin Object class=moCheckBox name=AdrenCheck
		WinWidth=0.161
		WinHeight=0.03
		WinLeft=0.763
		WinTop=0.504
        Caption="Adren"
     End Object
     cb_Adren=moCheckBox'AdrenCheck'

     Begin Object class=moCheckBox name=WeaponStayCheck
        WinTop=0.546
        WinLeft=0.763
        WinWidth=0.161
        Caption="WeaponStay"
         WinHeight=0.03
     End Object
     cb_WeaponStay=moCheckBox'WeaponStayCheck'

     Begin Object class=moCheckBox name=DDCheck
        WinTop=0.546
        WinLeft=0.579
        WinWidth=0.171
        Caption="DD"
         WinHeight=0.03
     End Object
     cb_DD=moCheckBox'DDCheck'

     Begin Object class=moCheckBox name=SuperWeaponsCheck
        WinTop=0.504
        WinLeft=0.579
        WinWidth=0.171
        Caption="Super weapons"
         WinHeight=0.03
     End Object
     cb_SuperWeapons=moCheckBox'SuperWeaponsCheck'

     Begin Object class=moCheckBox name=AdvancedOptionsCheck
        WinTop=0.408
        WinLeft=0.579
        WinWidth=0.346
        Caption="Advanced Options"
        OnChange=InternalOnChange
         WinHeight=0.035
     End Object
     cb_UseAdvancedOptions=moCheckBox'AdvancedOptionsCheck'

     Begin Object Class=GUINumericEdit Name=GoalScoreNE
        MinValue=0
		WinWidth=0.045
		WinHeight=0.032
		WinLeft=0.722
		WinTop=0.591
         OnDeActivate=GoalScoreNE.ValidateValue
     End Object
     ne_GoalScore=GUINumericEdit'UTComp_Menu_Voting_GameType.GoalScoreNE'

     Begin Object Class=GUINumericEdit Name=timelimitNE
        MinValue=1
		WinWidth=0.045
		WinHeight=0.032
		WinLeft=0.881
		WinTop=0.591
        OnDeActivate=timelimitNE.ValidateValue
     End Object
     ne_timelimit=GUINumericEdit'UTComp_Menu_Voting_GameType.timelimitNE'


    Begin Object Class=GUINumericEdit Name=GrenadeNE
        MinValue=0
		WinWidth=0.045
		WinHeight=0.032
		WinLeft=0.881
		WinTop=0.64
		MaxValue=8
        OnDeActivate=GrenadeNE.ValidateValue
     End Object
     ne_grenades=GUINumericEdit'UTComp_Menu_Voting_GameType.grenadeNE'

     Begin Object Class=GUINumericEdit Name=OvertimeNE
        MinValue=0
		WinWidth=0.045
		WinHeight=0.032
		WinLeft=0.722
		WinTop=0.64
		MaxValue = 10
        OnDeActivate=OvertimeNE.ValidateValue
     End Object
     ne_Overtime=GUINumericEdit'UTComp_Menu_Voting_GameType.OvertimeNE'




     Begin Object Class=GUILabel Name=timelimitLabel
         Caption="Time Limit"
         TextColor=(B=255,G=255,R=255)
		WinWidth=0.1
		WinHeight=0.033
		WinLeft=0.773
		WinTop=0.591
     End Object
     l_timelimit=GUILabel'UTComp_Menu_Voting_GameType.timelimitLabel'

     Begin Object Class=GUILabel Name=grenadeLabel
         Caption="Grenades"
         TextColor=(B=255,G=255,R=255)
		WinWidth=0.101
		WinHeight=0.033
		WinLeft=0.773
		WinTop=0.64
     End Object
     l_grenades=GUILabel'UTComp_Menu_Voting_GameType.grenadeLabel'

     Begin Object Class=GUILabel Name=OvertimeLabel
         Caption="OT Length"
         TextColor=(B=255,G=255,R=255)
		WinWidth=0.14
		WinHeight=0.033
		WinLeft=0.579
		WinTop=0.64
     End Object
     l_OverTime=GUILabel'UTComp_Menu_Voting_GameType.OvertimeLabel'


     Begin Object Class=GUILabel Name=GoalScoreLabel
        Caption="GoalScore"
        TextColor=(B=255,G=255,R=255)
		WinWidth=0.143
		WinHeight=0.033
		WinLeft=0.579
		WinTop=0.591
     End Object
     l_GoalScore=GUILabel'UTComp_Menu_Voting_GameType.GoalScoreLabel'

    Begin Object Class=GUIButton Name=RefreshButton
        Caption="Refresh Maps"
		WinWidth=0.13
		WinHeight=0.032
		WinLeft=0.29
		WinTop=0.711
		OnClick=InternalOnClick
     End Object
     bu_Refresh=GUIButton'RefreshButton'

    Begin Object Class=ZA_MenuNavButton Name=AllMapsControl
         Caption="All maps"
         WinLeft=0.29
         WinTop=0.279
         WinWidth=0.088
         WinHeight=0.035
         OnClick=InternalOnClick
         FontScale=FNS_Small
    End Object
    AllMaps=ZA_MenuNavButton'AllMapsControl'
    Begin Object Class=ZA_MenuNavButton Name=FavoritesControl
         Caption="Favorites"
         WinLeft=0.38
         WinTop=0.279
         WinWidth=0.091
         WinHeight=0.035
         OnClick=InternalOnClick
         FontScale=FNS_Small
    End Object
    Favorites=ZA_MenuNavButton'FavoritesControl'
    Begin Object Class=ZA_MenuNavButton Name=RotationControl
         Caption="Cycle"
         WinLeft=0.473
         WinTop=0.279
         WinWidth=0.086
         WinHeight=0.035
         OnClick=InternalOnClick
         FontScale=FNS_Small
    End Object
    Rotation=ZA_MenuNavButton'RotationControl'
    Begin Object Class=GUIButton Name=FavoriteMapControl
         Caption="Favorite"
         WinLeft=0.29
         WinTop=0.631
         WinWidth=0.13
         WinHeight=0.035
         OnClick=InternalOnClick
         FontScale=FNS_Small
    End Object
    FavoriteMap=GUIButton'FavoriteMapControl'
    Begin Object Class=GUIButton Name=QueueMapControl
         Caption="Add to cycle"
         WinLeft=0.429
         WinTop=0.631
         WinWidth=0.13
         WinHeight=0.035
         OnClick=InternalOnClick
         FontScale=FNS_Small
    End Object
    QueueMap=GUIButton'QueueMapControl'
    Begin Object Class=GUIButton Name=MoveUpControl
         Caption="Earlier"
         WinLeft=0.29
         WinTop=0.671
         WinWidth=0.13
         WinHeight=0.035
         OnClick=InternalOnClick
         FontScale=FNS_Small
    End Object
    MoveUp=GUIButton'MoveUpControl'
    Begin Object Class=GUIButton Name=MoveDownControl
         Caption="Later"
         WinLeft=0.429
         WinTop=0.671
         WinWidth=0.13
         WinHeight=0.035
         OnClick=InternalOnClick
         FontScale=FNS_Small
    End Object
    MoveDown=GUIButton'MoveDownControl'
    Begin Object Class=GUILabel Name=VoteSummaryControl
         TextColor=(R=248,G=205,B=92,A=255)
         Caption=""
         WinLeft=0.29
         WinTop=0.758
         WinWidth=0.451
         WinHeight=0.03
         TextFont="UT2SmallFont"
    End Object
    VoteSummary=GUILabel'VoteSummaryControl'
    Begin Object Class=GUILabel Name=RulesSummaryControl
         TextColor=(R=210,G=225,B=235,A=255)
         Caption=""
         WinLeft=0.29
         WinTop=0.793
         WinWidth=0.452
         WinHeight=0.03
         TextFont="UT2SmallFont"
    End Object
    RulesSummary=GUILabel'RulesSummaryControl'
}
