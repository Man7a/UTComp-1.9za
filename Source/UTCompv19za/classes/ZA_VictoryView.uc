class ZA_VictoryView extends Object;

#exec texture Import File=textures\VictoryTitles.tga Name=VictoryTitles Mips=Off Alpha=1
#exec texture Import File=textures\VictoryTrim.tga Name=VictoryTrim Mips=Off Alpha=1
#exec texture Import File=textures\VictoryFlare.tga Name=VictoryFlare Mips=Off Alpha=1
#exec texture Import File=textures\VictoryMedal.tga Name=VictoryMedal Mips=Off Alpha=1
#exec texture Import File=textures\VictoryMist.tga Name=VictoryMist Mips=Off Alpha=1
#exec texture Import File=textures\VictoryBurst.tga Name=VictoryBurst Mips=Off Alpha=1
#exec texture Import File=textures\VictoryCrest.tga Name=VictoryCrest Mips=Off Alpha=1

var ZA_Victory V;
var BS_xPlayer PC;
var UTComp_SpinnyWeap Figure[2];
var Material Photo[4];
var Font Face;
var float Start,S,OX,OY,Age;
var bool Started;
var byte Posed[2];
var class<SpeciesType> Species[2];
var int LastCue[2], Pending[2], Outgoing;
var float SendAfter;
var Color Gold,White,Silver,Bronze,Ink,Blue,Red,Slate,Dim;
var Canvas C;
var TexRotator Rays;
var string ScoreKey,LobbyKey,DisplayName[4];
var int RosterPage;
var array<string> Winners,Others;
var bool LargeTeams;

static function bool OnStage(PlayerController P)
{
    local BS_xPlayer B;
    if(P==None) return false;
    B=BS_xPlayer(P);
    return B!=None && B.Overlay!=None && B.Overlay.Showcase!=None && B.Overlay.Showcase.Started && B.Overlay.Showcase.V!=None && B.GameReplicationInfo!=None && !B.Level.bLevelChange;
}

// Use the viewer's scoreboard preference. Only accept colour codes decorating
// the real player's name. Never let a stale colour record rename a winner.
function string PlayerLabel(PlayerReplicationInfo P)
{
    local UTComp_PRI U;
    local string Text;
    local byte Dark;
    if(!class'UTComp_ScoreBoard'.default.bEnableColoredNamesOnScoreboard) return P.PlayerName;
    U=class'UTComp_Util'.static.GetUTCompPRI(P);
    if(U==None || U.ColoredName=="" || Len(U.ColoredName)>100) return P.PlayerName;
    Text=Plain(U.ColoredName,Dark);
    if(Text==P.PlayerName) return U.ColoredName;
    return P.PlayerName;
}

function string Plain(string Text,out byte Dark)
{
    local int i;
    local string Result;
    if(InStr(Text,Chr(27))<0) return Text;
    for(i=0;i<Len(Text);i++)
    {
        if(Mid(Text,i,1)!=Chr(27)) Result=Result$Mid(Text,i,1);
        else
        {
            if(i+3>=Len(Text)) return "";
            if(Asc(Mid(Text,i+1,1))*3+Asc(Mid(Text,i+2,1))*6+Asc(Mid(Text,i+3,1))<780) Dark=1;
            i+=3;
        }
    }
    return Result;
}

function ReadRoster()
{
    local PlayerReplicationInfo P;
    local int i;
    local string Row;
    for(i=0;i<PC.GameReplicationInfo.PRIArray.Length;i++)
    {
        P=PC.GameReplicationInfo.PRIArray[i];
        if(P==None || P.bOnlySpectator || P.Team==None || P.Team.TeamIndex>1) continue;
        Row=PlayerLabel(P)$class'UTComp_Util'.static.MakeColorCode(White)@"    "@int(P.Score);
        if(P.Team.TeamIndex==V.Side) Winners[Winners.Length]=Row;
        else Others[Others.Length]=Row;
    }
}

function Init(BS_xPlayer OwnerPC,ZA_Victory Data)
{
    local int i,j;
    local PlayerReplicationInfo PRI;
    local xUtil.PlayerRecord R;
    local Mesh M;
    local Material Suit,Head;
    PC=OwnerPC;
    V=Data;
    Start=PC.Level.TimeSeconds;
    LargeTeams=V.Mode==2 && (V.SideCount[0]>2 || V.SideCount[1]>2);
    if(LargeTeams) ReadRoster();
    ScoreKey=class'GameInfo'.static.GetKeyBindName("ShowScores",PC);
    LobbyKey=class'GameInfo'.static.GetKeyBindName("MyMenu",PC);
    if(ScoreKey=="" || ScoreKey~="ShowScores") ScoreKey="F1";
    if(LobbyKey=="" || LobbyKey~="MyMenu") LobbyKey="F5";
    Rays=new(None) class'TexRotator';
    Rays.Material=Texture'VictoryBurst';
    Rays.TexRotationType=TR_ConstantlyRotating;
    Rays.Rotation.Yaw=510;
    Rays.UOffset=64;
    Rays.VOffset=64;
    Face=Font(DynamicLoadObject("2K4Fonts.Verdana34",class'Font'));
    for(i=0;i<4;i++)
    {
        if(V.Cards[i].Nick=="") continue;
        DisplayName[i]=V.Cards[i].Nick;
        for(j=0;j<PC.GameReplicationInfo.PRIArray.Length;j++)
        {
            PRI=PC.GameReplicationInfo.PRIArray[j];
            if(PRI!=None && PRI.PlayerName==V.Cards[i].Nick)
            {
                DisplayName[i]=PlayerLabel(PRI);
                break;
            }
        }
        R=class'xUtil'.static.FindPlayerRecord(V.Cards[i].Model);
        Photo[i]=R.Portrait;
        if(R.MeshName=="" || R.BodySkinName=="" || R.FaceSkinName=="") continue;
        if(Photo[i]!=None) Log("Portrait"@Photo[i]@Photo[i].MaterialUSize()@Photo[i].MaterialVSize(),'Victory');
        if(i>1 || (i==1 && V.Mode!=2)) continue;
        Species[i]=R.Species;
        if(Species[i]==None) Species[i]=class'SpeciesType';
        M=Mesh(DynamicLoadObject(R.MeshName,class'Mesh',true));
        Suit=Material(DynamicLoadObject(R.BodySkinName,class'Material',true));
        Head=Material(DynamicLoadObject(R.FaceSkinName,class'Material',true));
        if(M==None || Suit==None || Head==None) continue;
        Figure[i]=PC.Spawn(class'ZA_VictoryFigure');
        if(Figure[i]==None) continue;
        Figure[i].SetDrawType(DT_Mesh);
        Figure[i].SpinRate=0;
        Figure[i].bPlayRandomAnims=false;
        Figure[i].AmbientGlow=174;
        Figure[i].SetDrawScale(0.72);
        Figure[i].LinkMesh(M);
        Figure[i].Skins[0]=Suit;
        Figure[i].Skins[1]=Head;
        if(Figure[i].Mesh==None || !Figure[i].HasAnim('Idle_Rest'))
        {
            Figure[i].Destroy();
            Figure[i]=None;
            continue;
        }
        Figure[i].LoopAnim('Idle_Rest');
    }
}

function Release()
{
    local int i;
    for(i=0;i<2;i++)
    {
        if(Figure[i]!=None && !Figure[i].bDeleteMe) Figure[i].Destroy();
        Figure[i]=None;
    }
    Started=false;
    Outgoing=0;
    C=None;
    Rays=None;
    PC=None;
    V=None;
}

function Box(float X,float Y,float W,float H,color Tint,optional int Alpha)
{
    C.DrawColor=Tint;
    if(Alpha>0) C.DrawColor.A=Alpha;
    C.SetPos(OX+S*X,OY+S*Y);
    C.DrawTile(Texture'Engine.WhiteSquareTexture',W*S,H*S,0,0,1,1);
}

function Label(coerce string T,float X,float Y,float Size,float MaxW,color Tint,optional int Align)
{
    local float W,H,K,D;
    local string Base;
    local byte Dark;
    if(T=="") return;
    Base=Plain(T,Dark);
    C.FontScaleX=1;
    C.FontScaleY=1;
    C.StrLen(Base,W,H);
    K=S*FMin(Size/FMax(H,1),MaxW/FMax(W,1));
    C.FontScaleX=K;
    C.FontScaleY=K;
    X=OX+S*X-W*K*Align*0.5;
    Y=OY+S*Y-H*K*0.5;
    C.SetPos(X+S,Y+2*S);
    C.SetDrawColor(0,4,12,215);
    C.DrawTextClipped(Base);
    if(Dark!=0)
    {
        D=FMax(1,0.95*S);
        C.SetDrawColor(216,225,236,195);
        C.SetPos(X-D,Y); C.DrawTextClipped(Base);
        C.SetPos(X+D,Y); C.DrawTextClipped(Base);
        C.SetPos(X,Y-D); C.DrawTextClipped(Base);
        C.SetPos(X,Y+D); C.DrawTextClipped(Base);
    }
    C.SetPos(X,Y);
    C.DrawColor=Tint;
    C.DrawTextClipped(T);
}


function float Ease(float T)
{
    T=FClamp(T,0,1);
    return T*T*(3-2*T);
}

function Tile(Material M,float X,float Y,float W,float H,color Tint,float U,float T,float UL,float VL)
{
    if(M==None || W<=0 || H<=0) return;
    C.DrawColor=Tint;
    C.SetPos(OX+X*S,OY+Y*S);
    C.DrawTile(M,W*S,H*S,U,T,UL,VL);
}

function Sprite(Material M,float X,float Y,float W,float H,color Tint)
{
    if(M!=None) Tile(M,X-W/2,Y-H/2,W,H,Tint,0,0,M.MaterialUSize(),M.MaterialVSize());
}

function Shine(float X,float Y,float L)
{
    if(L<1) return;
    Sprite(Texture'VictoryFlare',X,Y,L*2.6,L,Gold);
    Sprite(Texture'VictoryFlare',X,Y,L*0.68,L,White);
}

// Draw only the bevel. Corners stay the same size on all panels.
function Border(float X,float Y,float W,float H,color Tint,optional float K)
{
    local Texture M;
    local int i,j;
    local float A,B;
    M=Texture'VictoryTrim';
    if(K==0) K=18;
    K=FMin(K,FMin(W,H)/2);
    for(i=0;i<2;i++)
    {
        A=X+i*(W-K);
        B=Y+i*(H-K);
        Tile(M,X+K,B,W-2*K,K,Tint,24,104*i,80,24);
        Tile(M,A,Y+K,K,H-2*K,Tint,104*i,24,24,80);
        for(j=0;j<2;j++) Tile(M,A,Y+j*(H-K),K,K,Tint,104*i,104*j,24,24);
    }
}

function Panel(float X,float Y,float W,float H,color Edge,optional bool Bright)
{
    Box(X+3,Y+3,W-6,H-6,Ink,222);
    if(Bright) Box(X+4,Y+3,W-8,H-6,Edge,68);
    Box(X+4,Y+4,W-8,H*0.40,Edge,21);
    Border(X,Y,W,H,Edge,16);
}

function Heading(int Line,float W,float H,color Tint)
{
    local int i;
    local float X,Y,P;
    X=640-W/2;
    Y=53-28*(1-Ease(Age/0.4));
    P=Ease((Age-0.5)/0.85);
    for(i=0;i<3;i++)
    {
        Box(X-143+i*30,Y+H*0.28+i*H*0.18,137-i*30,4,Gold);
        Box(X+W+6,Y+H*0.28+i*H*0.18,137-i*30,4,Gold);
    }
    Tile(Texture'VictoryTitles',X+2,Y+5,W,H,Ink,0,Line*64,512,64);
    Tile(Texture'VictoryTitles',X,Y,W,H,Tint,0,Line*64,512,64);
    Shine(X+W*(0.08+0.86*P),Y+H*(0.88-0.78*P),42+9*Sin(Age*4));
}

function Portrait(int i,float X,float Y,float W,float H)
{
    local float U,T,VW,VH;
    if(Photo[i]==None || W<1) return;
    VW=Photo[i].MaterialUSize();
    VH=Photo[i].MaterialVSize();
    if(VW/VH<W/H) T=(VH-VW*H/W)*0.17;
    else U=(VW-VH*W/H)*0.5;
    Tile(Photo[i],X-W/2,Y-H/2,W,H,White,U,T,VW-2*U,FMin(VH,VW*H/W));
}

// Resolve stock commands and species aliases against the actual winner's rig.
function bool Request(name Sequence,bool RandomChoice)
{
    local int i,j,k,n;
    local name Anim;
    if(V==None || PC==None || PC.Level.bLevelChange || PC.bDeleteMe || V.bDeleteMe) return false;
    i=V.Slot(PC.PlayerReplicationInfo);
    if(i<0 || Figure[i]==None) return false;
    k=-1;
    for(j=0;j<16;j++)
    {
        Anim=Species[i].default.TauntAnims[j];
        if(Anim=='' || !Figure[i].HasAnim(Anim)) continue;
        if(!RandomChoice && Anim==Sequence) { k=j; break; }
        if(RandomChoice && j>=4 && Rand(++n)==0) k=j;
    }
    if(k<0 && !RandomChoice) k=class'SpeciesType'.static.GetOffsetForSequence(Sequence);
    if(k>=0 && k<16 && Species[i].default.TauntAnims[k]!='' && Figure[i].HasAnim(Species[i].default.TauntAnims[k]))
    {
        Pending[i]=k+1;
        Outgoing=k+1;
        FlushPose();
    }
    return true;
}

function FlushPose()
{
    if(Outgoing==0 || PC.Level.TimeSeconds<SendAfter) return;
    PC.ServerVictoryPose(V,Outgoing-1);
    SendAfter=PC.Level.TimeSeconds+0.09;
    Outgoing=0;
}

function Model(int i,float X,float Y,float W,float H,float P)
{
    local vector Cam,F,R,U;
    local rotator Rot;
    local float D,Depth,Drop;
    local name Action;
    local UTComp_SpinnyWeap A;
    A=Figure[i];
    if(A==None || P<=0) return;
    if(LastCue[i]!=V.Cue[i])
    {
        LastCue[i]=V.Cue[i];
        if(V.Slot(PC.PlayerReplicationInfo)!=i) Pending[i]=(LastCue[i] & 15)+1;
    }
    if(Pending[i]>0 && P>=0.95)
    {
        Action=Species[i].default.TauntAnims[Pending[i]-1];
        Pending[i]=0;
        if(Action!='' && A.HasAnim(Action))
        {
            A.PlayAnim(Action,1.0,0.045);
            A.SetAnimFrame(0);
            Posed[i]=1;
        }
    }
    if(Posed[i]==0 && Age>=1.96+0.12*i)
    {
        Action='gesture_cheer';
        // Several male rigs fold completely below the nameplate on Taunt02.
        if(i==1 || V.Mode==1 || V.Mode==3)
        {
            if(InStr(Caps(string(A.Mesh)),"FEMALE")>=0) Action='Gesture_Taunt02';
            else if(A.HasAnim('gesture_point')) Action='gesture_point';
        }
        if(!A.HasAnim(Action)) Action='Gesture_Taunt01';
        if(A.HasAnim(Action)) A.PlayAnim(Action,0.81,0.18);
        Posed[i]=1;
        Log("Reveal"@V.Cards[i].Model@Action@A.HasAnim(Action),'Victory');
    }
    else if(!A.IsAnimating() && A.HasAnim('Idle_Rest')) A.LoopAnim('Idle_Rest',1,0.25);
    C.GetCameraLocation(Cam,Rot);
    GetAxes(Rot,F,R,U);
    D=0.21+1.32*(1-P);
    if(i==1) D=-D;
    A.SetRotation(OrthoRotation(-Cos(D)*F-Sin(D)*R,Sin(D)*F-Cos(D)*R,U));
    Depth=218;
    Drop=13;
    if(V.Mode==2) { Depth=346; Drop=19; }
    A.SetLocation(Cam+(Depth+75*(1-P))*F-Drop*U);
    C.OrgX=OX+(X-W/2)*S;
    C.OrgY=OY+(Y-H/2)*S;
    C.ClipX=W*S; C.ClipY=H*S;
    C.DrawActorClipped(A,false,C.OrgX,C.OrgY,C.ClipX,C.ClipY,true,15);
    C.OrgX=0; C.OrgY=0; C.ClipX=C.SizeX; C.ClipY=C.SizeY;
}

function Hero(int i,float X,float Top,float W,float H,color Edge)
{
    local float P,T,A,L,Y,B,Pop,Flash,Shift;
    local int J;
    local Color Glow;
    T=Age-0.12*i;
    if(T<0.58) return;
    if(V.Mode==0) H-=55*Ease((T-1.39)/0.32);
    Y=Top+H/2;
    Pop=Ease((T-0.58)/0.3);
    Shift=45*(1-Pop);
    Y+=Shift;
    P=Ease((T-1.48)/0.50);
    if(Figure[i]==None) P=0;
    else if(Photo[i]==None) P=1;
    A=Ease((T-1.39)/0.24);
    if(Figure[i]==None) A=0;
    B=(H*0.50+8)*(1-A);
    L=FMin(H*1.27,W+30)*(0.64+0.36*P);
    if(P>0)
    {

        Glow=Edge;
        Glow.A=200*P;
        // Sampling a padded disc keeps adjacent copies outside the rotating quad.
        Tile(Rays,X-L/2,Y-L/2,L,L,Glow,14,14,100,100);
        Glow=Gold; Glow.A=255*P;
        Sprite(Texture'VictoryCrest',X,Y,L,L,Glow);
        for(J=0;J<12;J++)
            Shine(X+W*0.43*Sin(4.76*J),Y+H*(0.44-((J*0.31+Age*0.135)%0.88)),(9+6*Sin(J*7+Age*4))*P);

        Model(i,X,Y-13,W-9,H+26,P);
    }
    if(B>3)
    {
        if(Photo[i]!=None) Portrait(i,X,Y,B-3,H-6);
        else if(Figure[i]==None)
        {
            Box(X-B/2,Y-H/2,B,H,Ink,195);
            Sprite(Texture'VictoryCrest',X,Y,B,B,Gold);
            Label("WINNER",X,Y,20,B*0.6,Gold,1);
        }
        Border(X-B/2,Y-H/2,B,H,Edge,20);
        Shine(X+B*(Ease((T-0.9)/0.50)-0.5),Y-H/2+3,37);
    }
    Flash=FMax(0,1-Abs(T-1.59)/0.19);
    if(Figure[i]!=None) Shine(X,Y,H*0.73*Flash);

}

function string RecordLine(int i)
{
    return "KILLS"@V.Cards[i].Frags@"   /   DEATHS"@V.Cards[i].Losses;
}

function WeaponLine(int i,float X,float Y,float W,color Tint)
{
    local Texture Icon;
    local string T;
    local float Gap;
    if(V.Cards[i].Best=="")
    {
        if(V.Cards[i].Given>0) Label("DAMAGE"@V.Cards[i].Given,X,Y,19,W,Silver,1);
        else Label("SCORE"@V.Cards[i].Points,X,Y,19,W,Silver,1);
        return;
    }
    if(PC.Overlay!=None) Icon=PC.Overlay.GetWeaponIcon(V.Cards[i].Icon);
    if(Icon!=None) Sprite(Icon,X-W*0.37,Y,82,41,White);
    Gap=0.53;
    if(V.Cards[i].Accuracy<=100)
    {
        Gap=0.37;
        T=V.Cards[i].Accuracy$"%";
        Label(T,X+W*0.35,Y-7,28,W*0.27,Tint,1);
        Label("ACCURACY",X+W*0.35,Y+13,13,W*0.28,White,1);
    }
    Label(V.Cards[i].Best,X-W*0.21+Gap*W*0.5,Y,22,Gap*W,White,1);
}

function Medal(float X,float Y,float Size)
{
    local float P;
    P=Ease((Age-2.95)/0.32);
    Sprite(Texture'VictoryMedal',X,Y-20*(1-P),Size*P,Size*P,White);
    Shine(X+10,Y+5,32*Sin(3.14159*P));
}


function Runner(int i,float X,string Rank,color Edge)
{
    local float P;
    if(V.Cards[i].Nick=="" || Age<0.30) return;
    P=Ease((Age-0.30)/0.44);
    X+=(2*i-3)*380*(1-P);
    Portrait(i,X,355,145,290);
    Border(X-77,206,154,298,Edge,18);
    Panel(X-96,186,192,42,Edge,true);
    Label(Rank,X,207,20,174,White,1);
    Panel(X-106,484,212,48,Edge,true);
    Label(DisplayName[i],X,507,25,190,White,1);
    Panel(X-102,530,204,63,Edge);
    Label(RecordLine(i),X,550,15,184,White,1);
    Label(V.Cards[i].Points@"PTS",X,574,17,184,Edge,1);
    Shine(X+82*Sin(1.7*Age+i),188,30);
}

function Podium()
{
    Heading(0,414,72,Gold);
    Runner(1,252,"2nd   /   SILVER",Silver);
    Runner(2,1028,"3rd   /   BRONZE",Bronze);
    Hero(0,640,127,462,420,Gold);
    if(Age<0.6) return;
    Panel(416,478+60*(1-Ease((Age-1.39)/0.36)),448,55,Gold,true);
    Label(DisplayName[0],640,505+60*(1-Ease((Age-1.39)/0.36)),38,398,Gold,1);
    if(Age<2.35) return;
    Panel(424,531,432,119,Gold);
    Label("SCORE"@V.FirstScore@"   /  "@RecordLine(0),640,553,18,399,White,1);
    if(V.Cards[0].Best!="")
    {
        Panel(542,569,196,28,Gold,true);
        Label("BEST WEAPON",640,583,15,165,White,1);
        WeaponLine(0,640,620,390,Gold);
    }
    else Label("FIRST PLACE",640,604,25,375,Gold,1);
    if(V.Cards[0].Losses==0 && V.FirstScore>=5 && Age>=3)
    {
        Medal(455,503,55);
        Label("UNTOUCHABLE",640,462,18,210,Gold,1);
    }
}

function Row(int Index,string Title,coerce string Value,color Shade)
{
    local float Y;
    Y=324+Index*45;
    Box(633,Y-22,531,1,Slate);
    Label(Title,642,Y,21,243,Silver);
    Label(Value,1154,Y,24,254,Shade,2);
}

function Duel()
{
    local string Award,Desc;
    local Texture M;
    Heading(0,382,69,Gold);
    Hero(0,339,143,430,381,Gold);
    if(Age<0.60) return;
    Panel(112,509,454,58,Gold,true);
    Label(DisplayName[0],339,536,38,416,White,1);
    Panel(594,143,609,492,Silver);
    if(V.Mode==1) Tile(Texture'VictoryTitles',697,166,403,55,Gold,0,192,512,64);
    else Label("DUEL",898,193,46,390,Gold,1);
    Label("C H A M P I O N",898,232,22,422,White,1);
    Label(V.FirstScore@" - "@V.SecondScore,898,273,56,441,White,1);
    if(Age<2.35) return;
    Row(0,"Damage dealt",V.Cards[0].Given,White);
    Row(1,"Damage received",V.Cards[0].Taken,White);
    Row(2,"100 Shield",V.Cards[0].Big,White);
    Row(3,"50 Shield",V.Cards[0].Small,White);
    Box(633,486,531,1,Slate);
    if(V.Cards[0].Best!="")
    {
        Label("Best weapon",642,516,20,151,Silver);
        WeaponLine(0,985,516,345,Gold);
    }
    else Label(RecordLine(0),898,516,22,480,White,1);
    Panel(624,548,550,63,Gold,true);
    if(V.Finisher!="")
    {
        Label("Winning shot",644,579,21,177,Gold);
        if(PC.Overlay!=None)
        {
            if(V.Finisher~="Shock Rifle") M=PC.Overlay.GetWeaponIcon(4);
            else if(V.Finisher~="Lightning Gun") M=PC.Overlay.GetWeaponIcon(9);
            else if(V.Finisher~=V.Cards[0].Best) M=PC.Overlay.GetWeaponIcon(V.Cards[0].Icon);
        }
        Sprite(M,867,579,79,40,White);
        Label(V.Finisher,1151,579,24,231,Gold,2);
    }
    else if(V.Cards[1].Nick!="") Label("VS  "@DisplayName[1],898,579,23,495,White,1);
    else Label("DUEL WON",898,579,23,495,White,1);
    if(Age<2.95) return;
    Award="DUEL WINNER"; Desc=RecordLine(0);
    if(V.Deficit>=3) { Award="COMEBACK KING"; Desc="Won from"@V.Deficit@"frags behind"; }
    else if(V.Cards[0].Losses==0 && V.FirstScore>=5) { Award="UNTOUCHABLE"; Desc="Won without dying"; }
    else if(V.Mode==1 && V.Finisher!="") Award="GOLDEN FINISH";
    Panel(124,565,430,70,Gold);
    Medal(165,596,56);
    Label(Award,367,587,23,312,Gold,1);
    Label(Desc,367,613,17,311,White,1);
}

function Roster(float X,color Edge,bool Won)
{
    local int N,I,J;
    local string T;
    if(Won) N=Winners.Length;
    else N=Others.Length;
    Panel(X-249,556,498,96,Edge);
    if(Won) T="WINNERS";
    else T="OPPONENTS";
    if(N>4) T=T@"   "$(RosterPage%((N+3)/4)+1)$"/"$((N+3)/4);
    Label(T@"   /   SCORE",X,574,17,424,Edge,1);
    for(I=0;I<4 && N>0;I++)
    {
        J=(RosterPage%((N+3)/4))*4+I;
        if(J>=N) break;
        if(Won) T=Winners[J];
        else T=Others[J];
        Label(T,X-118+(I%2)*236,604+(I/2)*24,17,219,White,1);
    }
}

function Teams()
{
    local int i,X;
    local color Win,Other;
    Win=Red; Other=Blue;
    if(V.Side==1) { Win=Blue; Other=Red; }
    Heading(1+V.Side,574,61,Win);
    Label(V.FirstScore@"  -  "@V.SecondScore,640,134,45,320,White,1);
    RosterPage=Max(0,int((Age-2.35)/3));
    for(i=0;i<2;i++)
    {
        X=375+530*i;
        if(V.Cards[i].Nick!="")
        {
            if(V.Cards[1].Nick=="") X=640;
            Hero(i,X,166,476,263,Win);
            if(Age>0.61)
            {
                Panel(X-247,424,494,46,Win,true);
                Label(DisplayName[i],X,446,31,412,White,1);
            }
            if(Age>=2.35)
            {
                Panel(X-239,468,478,82,Win);
                if(!V.Arena && V.Cards[i].Best!="") Label(RecordLine(i)@"  /  "@V.Honors[i],X,486,17,447,White,1);
                else Label(RecordLine(i),X,486,17,446,White,1);
                if(!V.Arena && V.Cards[i].Best=="") Label(V.Honors[i],X,519,20,435,Gold,1);
                else WeaponLine(i,X,520,404,Gold);
                if(i==0 && Age>=2.95 && (V.Cards[0].Points>V.Cards[1].Points || V.Cards[0].Losses<V.Cards[1].Losses || V.Cards[0].Given>V.Cards[1].Given))
                {
                    Medal(X-190,204,67);
                    Label("MVP",X-190,248,20,77,Gold,1);
                }
            }
        }
        X=375+530*i;
        if(Age<2.35) continue;
        if(LargeTeams)
        {
            if(i==0) Roster(X,Win,true);
            else Roster(X,Other,false);
        }
        else if(V.Cards[i+2].Nick!="")
        {
            Panel(X-247,562,494,85,Other);
            Portrait(i+2,X-200,604,42,78);
            Label(DisplayName[i+2],X-155,588,25,362,Other);
            Label(RecordLine(i+2),X-155,620,18,362,White);
        }
    }
}

// The regular HUD is skipped on this screen, so draw its messages and typing
// line here with their usual font and colours. The normal position would cover
// the award panel, so they move down into the free lower left corner.
function Chat()
{
    local HUD H;
    local int i,N;
    local byte Dark;
    local float W,L,Widest,K,X,Y;
    H=PC.myHUD;
    C.FontScaleX=1;
    C.FontScaleY=1;
    C.Font=H.GetConsoleFont(C);
    C.StrLen("A",W,L);
    for(i=0;i<Min(H.ConsoleMessageCount,8);i++)
    {
        if(H.TextMessages[i].Text=="" || H.TextMessages[i].MessageLife<PC.Level.TimeSeconds) continue;
        C.StrLen(Plain(H.TextMessages[i].Text,Dark),W,L);
        Widest=FMax(Widest,W);
        N++;
    }
    if(N>0)
    {
        C.DrawColor=Slate;
        C.DrawColor.A=120;
        C.SetPos(4*S,C.SizeY-L*(N+1)-8*S);
        C.DrawTile(Texture'Engine.WhiteSquareTexture',FMin(C.SizeX-8*S,Widest+12*S),L*N+5*S,0,0,1,1);
    }
    // Undo the HUD's own safe-area scaling so both lines start at the same corner.
    X=H.ConsoleMessagePosX;
    Y=H.ConsoleMessagePosY;
    K=FMax(0.1,H.HudCanvasScale);
    H.ConsoleMessagePosX=(10*S/C.SizeX-(1-K)*0.5)/K;
    H.ConsoleMessagePosY=(1-4*S/C.SizeY-(1-K)*0.5)/K;
    H.DisplayMessages(C);
    if(H.PlayerConsole!=None && H.PlayerConsole.bTyping)
        H.DrawTypingPrompt(C,H.PlayerConsole.TypedStr,H.PlayerConsole.TypedStrPos);
    H.ConsoleMessagePosX=X;
    H.ConsoleMessagePosY=Y;
}

function Render(Canvas Screen)
{
    local float FX,FY,CX,CY,AX,AY,PX,PY;
    local byte Style;
    local Font Old;
    local Color Prev,Shade;
    local string ModeName;
    if(PC==None || PC.bDeleteMe || PC.myHUD==None || PC.GameReplicationInfo==None ||
       V==None || V.bDeleteMe || PC.Level.bLevelChange || Screen==None || Screen.SizeX<=0 || Screen.SizeY<=0) return;
    Age=(PC.Level.TimeSeconds-Start)/FMax(0.01,PC.Level.TimeDilation)-0.70;
    if(Age<0) return;
    if(!Started) { Started=true; PC.myHUD.bShowScoreBoard=false; }
    if(PC.myHUD.bShowScoreBoard || PC.myHUD.bShowLocalStats) return;
    C=Screen;
    FlushPose();
    Old=C.Font; Prev=C.DrawColor; Style=C.Style;
    FX=C.FontScaleX; FY=C.FontScaleY; CX=C.ClipX; CY=C.ClipY;
    AX=C.OrgX; AY=C.OrgY; PX=C.CurX; PY=C.CurY;
    C.OrgX=0; C.OrgY=0; C.ClipX=C.SizeX; C.ClipY=C.SizeY;
    C.Style=5;
    if(Face!=None) C.Font=Face;
    S=FMin(C.SizeX/1280.0,C.SizeY/720.0);
    OX=(C.SizeX-1280*S)/2; OY=(C.SizeY-720*S)/2;
    Box(-OX/S,-OY/S,C.SizeX/S,C.SizeY/S,Ink,1+Ease(Age/0.42)*112);
    Shade=Ink; Shade.A=130*Ease(Age/0.37);
    Tile(Texture'VictoryMist',-OX/S,-OY/S,C.SizeX/S,C.SizeY/S,Shade,0,0,64,64);
    Box(-OX/S,0,C.SizeX/S,43,Ink,237);
    Box(-OX/S,669,C.SizeX/S,51,Ink,237);
    Box(0,43,1280,1,Silver); Box(0,668,1280,1,Silver);
    Label("UTComp  1.9za",31,21,22,265,Gold);
    Label(PC.Level.Title,1248,21,20,348,White,2);
    ModeName=PC.GameReplicationInfo.GameName;
    if(V.Mode==1) ModeName="GOLDEN FRAG DUEL";
    if(V.Mode==3) ModeName="1v1 DUEL";
    Label(Caps(ModeName),640,21,21,480,White,1);
    if(V.Mode==1 || V.Mode==3) Duel();
    else if(V.Mode==2) Teams();
    else Podium();
    // Chat owns the lower left corner. The key hints make room while typing.
    if(PC.myHUD.PlayerConsole==None || !PC.myHUD.PlayerConsole.bTyping)
    {
        Label("SCOREBOARD",862,694,16,170,White);
        Label("MATCH LOBBY",1105,694,16,170,White);
        Panel(794,677,60,34,Silver); Panel(1037,677,60,34,Silver);
        Label(ScoreKey,824,694,18,44,Gold,1); Label(LobbyKey,1067,694,18,44,Gold,1);
    }
    Chat();
    C.Font=Old; C.DrawColor=Prev; C.Style=Style;
    C.FontScaleX=FX; C.FontScaleY=FY; C.ClipX=CX; C.ClipY=CY;
    C.OrgX=AX; C.OrgY=AY; C.SetPos(PX,PY);
    C=None;
}

defaultproperties
{
    Gold=(R=255,G=200,B=67,A=255)
    White=(R=255,G=249,B=229,A=255)
    Silver=(R=191,G=218,B=248,A=255)
    Bronze=(R=251,G=156,B=106,A=255)
    Ink=(R=3,G=12,B=25,A=255)
    Slate=(R=68,G=100,B=136,A=255)
    Red=(R=255,G=78,B=65,A=255)
    Blue=(R=97,G=175,B=255,A=255)
}

