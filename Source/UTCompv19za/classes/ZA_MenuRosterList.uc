class ZA_MenuRosterList extends GUIList;

function PlayerReplicationInfo PlayerAt(int Item)
{
    local PlayerController P;
    local GameReplicationInfo G;
    local PlayerReplicationInfo PRI;
    local int I, ID;

    if (Item < 0 || Item >= Elements.Length || Elements[Item].ExtraStrData == "")
        return None;

    P = PlayerOwner();
    if (P == None || P.GameReplicationInfo == None)
        return None;

    ID = int(Elements[Item].ExtraStrData);
    G = P.GameReplicationInfo;
    for (I=0; I<G.PRIArray.Length; I++)
    {
        PRI = G.PRIArray[I];
        if (PRI != None && !PRI.bDeleteMe && !PRI.bOnlySpectator && PRI.PlayerID == ID)
            return PRI;
    }
    return None;
}

function PlayerReplicationInfo SelectedPlayer()
{
    return PlayerAt(Index);
}

function DrawRosterItem(Canvas C,int Item,float X,float Y,float W,float H,bool Selected,bool Pending)
{
    local PlayerReplicationInfo P;
    local UTComp_PRI U;
    local string NameText,StatusText;
    local float SW,SH,NW,NH;
    local Color Saved;
    local Font SavedFont;
    local byte SavedStyle;
    P=PlayerAt(Item);
    if(P==None) return;
    Saved=C.DrawColor;SavedFont=C.Font;SavedStyle=C.Style;
    C.Style=1;
    if(Selected) C.SetDrawColor(29,68,99,255);
    else C.SetDrawColor(12,36,56,255);
    C.SetPos(X,Y);C.DrawTile(Texture'Engine.WhiteSquareTexture',W,H-1,0,0,1,1);
    C.Font=Controller.GetMenuFont("UT2SmallFont").GetFont(C.SizeX);
    NameText=P.PlayerName;
    if(P==PlayerOwner().PlayerReplicationInfo) NameText $= " (you)";
    U=class'UTComp_Util'.static.GetUTCompPRI(P);
    if(P.bBot) StatusText="BOT";
    else if(U!=None && U.bIsReady) StatusText="READY";
    else StatusText="NOT READY";
    C.StrLen(StatusText,SW,SH);
    C.StrLen(NameText,NW,NH);
    while(NW>W-SW-30 && Len(NameText)>3)
    {
        NameText=Left(NameText,Len(NameText)-1);
        C.StrLen(NameText $ "...",NW,NH);
    }
    if(NameText!=P.PlayerName && InStr(NameText,"(you)")==-1) NameText $= "...";
    C.SetDrawColor(225,235,245,255);
    C.SetPos(X+8,Y+(H-NH)*0.5);C.DrawTextClipped(NameText,false);
    if(P.bBot) C.SetDrawColor(142,173,195,255);
    else if(U!=None && U.bIsReady) C.SetDrawColor(135,222,164,255);
    else C.SetDrawColor(238,198,92,255);
    C.SetPos(X+W-SW-8,Y+(H-SH)*0.5);C.DrawTextClipped(StatusText,false);
    C.DrawColor=Saved;C.Font=SavedFont;C.Style=SavedStyle;
}
defaultproperties
{
    OnDrawItem=DrawRosterItem
    TextAlign=TXTA_Left
}
