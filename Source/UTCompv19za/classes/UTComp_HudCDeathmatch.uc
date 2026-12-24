
class UTComp_HudCDeathmatch extends ZA_WideHudCDeathmatch;

#exec texture Import File=textures\GoldenCup.tga Name=GoldenCup Mips=Off Alpha=1

var UTComp_HUDSettings HUDSettings;


simulated event PostBeginPlay() {
    Super.PostBeginPlay();

    foreach AllObjects(class'UTComp_HUDSettings', HUDSettings)
        break;
    if (HUDSettings == none)
        Warn(self@"HUDSettings object not found!");
}

simulated function DrawSpectatingHud (Canvas C)
{
	Super.DrawSpectatingHud(c);
	DrawTimer(C);
}


simulated function UpdatePrecacheMaterials()
{
	local int i;

    for (i=0; i<HUDSettings.CrosshairLayers.Length && HUDSettings.bEnableUTCompCrosshairs; i++ )
		if(HUDSettings.GetCrosshairTexture(i)!=None)
		    Level.AddPrecacheMaterial(HUDSettings.GetCrosshairTexture(i));

    super.UpdatePrecacheMaterials();
}

exec function NextStats()
{
    if (ScoreBoard == none || bShowScoreBoard == false)
        Super.NextStats();
    else
        ScoreBoard.NextStats();
}

function DisplayEnemyName(Canvas C, PlayerReplicationInfo PRI)
{
	PlayerOwner.ReceiveLocalizedMessage(class'UTComp_PlayerNameMessage',0,PRI);
}

simulated function DrawUTCompCrosshair (Canvas C)
{
    local int i;
    local float OldScale,OldW;
	local array<SpriteWidget> CHtexture;

	if ( PawnOwner.bSpecialCrosshair )
	{
		PawnOwner.SpecialDrawCrosshair( C );
		return;
	}

	if (!bCrosshairShow)
        return;

    for(i=0; i<HUDSettings.CrosshairLayers.Length; i++)
    {
        CHTexture.Length=i+1;
        CHTexture[i].WidgetTexture=HUDSettings.GetCrosshairTexture(i);
        CHTexture[i].RenderStyle=STY_Alpha;
        CHTexture[i].TextureCoords.X2=64;
        CHTexture[i].TextureCoords.Y2=64;
        CHTexture[i].TextureScale=HUDSettings.CrosshairLayers[i].CrossScale*0.50;
        CHTexture[i].DrawPivot=DP_MiddleMiddle;
        CHTexture[i].PosX=HUDSettings.CrosshairLayers[i].OffsetX;
        CHTexture[i].PosY=HUDSettings.CrosshairLayers[i].OffsetY;
        CHTexture[i].ScaleMode = SM_None;
        CHTexture[i].Scale=1.00;
        CHTexture[i].Tints[0]=HUDSettings.CrosshairLayers[i].CrossColor;
        CHTexture[i].Tints[1]=HUDSettings.CrosshairLayers[i].CrossColor;
    }

    if ( HUDSettings.bEnableCrosshairSizing && LastPickupTime > Level.TimeSeconds - 0.4 )
	{
		if ( LastPickupTime > Level.TimeSeconds - 0.2 )
			for(i=0; i<CHTexture.Length; i++)
                CHTexture[i].TextureScale *= (1 + 5 * (Level.TimeSeconds - LastPickupTime));
		else
			for(i=0; i<CHTexture.Length; i++)
                CHTexture[i].TextureScale *= (1 + 5 * (LastPickupTime + 0.4 - Level.TimeSeconds));
	}
    OldScale = HudScale;
    HudScale=1;
    OldW = C.ColorModulate.W;
    C.ColorModulate.W = 1;
    for(i=0; i<CHTexture.Length; i++)
        if(CHTexture[i].WidgetTexture!=None)
            DrawSpriteTileWidget (C, CHTexture[i]);
    C.ColorModulate.W = OldW;
	HudScale=OldScale;

	DrawEnemyName(C);
}

simulated function DrawCrosshair (Canvas C)
{
    if(HUDSettings!=None && HUDSettings.HasCrosshairTexture())
        DrawUTCompCrosshair(C);
    else
        OldDrawCrosshair(C);
}

simulated function OldDrawCrosshair(Canvas C)
{
    local float NormalScale;
    local int i, CurrentCrosshair;
    local float OldScale,OldW, CurrentCrosshairScale;
    local color CurrentCrosshairColor;
	local SpriteWidget CHtexture;

	if ( PawnOwner.bSpecialCrosshair )
	{
		PawnOwner.SpecialDrawCrosshair( C );
		return;
	}

	if (!bCrosshairShow)
        return;

	if ( bUseCustomWeaponCrosshairs && (PawnOwner != None) && (PawnOwner.Weapon != None) )
	{
		CurrentCrosshair = PawnOwner.Weapon.CustomCrosshair;
		if (CurrentCrosshair == -1 || CurrentCrosshair == Crosshairs.Length)
		{
			CurrentCrosshair = CrosshairStyle;
			CurrentCrosshairColor = CrosshairColor;
			CurrentCrosshairScale = CrosshairScale;
		}
		else
		{
			CurrentCrosshairColor = PawnOwner.Weapon.CustomCrosshairColor;
			CurrentCrosshairScale = PawnOwner.Weapon.CustomCrosshairScale;
			if ( PawnOwner.Weapon.CustomCrosshairTextureName != "" )
			{
				if ( PawnOwner.Weapon.CustomCrosshairTexture == None )
				{
					PawnOwner.Weapon.CustomCrosshairTexture = Texture(DynamicLoadObject(PawnOwner.Weapon.CustomCrosshairTextureName,class'Texture'));
					if ( PawnOwner.Weapon.CustomCrosshairTexture == None )
					{
						log(PawnOwner.Weapon$" custom crosshair texture not found!");
						PawnOwner.Weapon.CustomCrosshairTextureName = "";
					}
				}
				CHTexture = Crosshairs[0];
				CHTexture.WidgetTexture = PawnOwner.Weapon.CustomCrosshairTexture;
			}
		}
	}
	else
	{
		CurrentCrosshair = CrosshairStyle;
		CurrentCrosshairColor = CrosshairColor;
		CurrentCrosshairScale = CrosshairScale;
	}

	CurrentCrosshair = Clamp(CurrentCrosshair, 0, Crosshairs.Length - 1);

    NormalScale = Crosshairs[CurrentCrosshair].TextureScale;
	if ( CHTexture.WidgetTexture == None )
		CHTexture = Crosshairs[CurrentCrosshair];
    CHTexture.TextureScale *= 0.5 * CurrentCrosshairScale;

    for( i = 0; i < ArrayCount(CHTexture.Tints); i++ )
        CHTexture.Tints[i] = CurrentCrossHairColor;

	if (  HUDSettings.bEnableCrosshairSizing && LastPickupTime > Level.TimeSeconds - 0.4 )
	{
		if ( LastPickupTime > Level.TimeSeconds - 0.2 )
			CHTexture.TextureScale *= (1 + 5 * (Level.TimeSeconds - LastPickupTime));
		else
			CHTexture.TextureScale *= (1 + 5 * (LastPickupTime + 0.4 - Level.TimeSeconds));
	}
    OldScale = HudScale;
    HudScale=1;
    OldW = C.ColorModulate.W;
    C.ColorModulate.W = 1;
    DrawSpriteTileWidget (C, CHTexture);
    C.ColorModulate.W = OldW;
	HudScale=OldScale;
    CHTexture.TextureScale = NormalScale;

	DrawEnemyName(C);
}

simulated function bool ShowOpponentWait()
{
    local BS_xPlayer P;
    P=BS_xPlayer(PlayerOwner);
    return P!=None && P.uWarmup!=None && P.uWarmup.bInWarmup && P.uWarmup.bWaitingForOpponent;
}

simulated function UpdateRankAndSpread(Canvas C)
{
    local ZA_GoldenInfo Golden;
    local float Shift,ScoreY,RankY,SpreadY,BackgroundY;
    foreach DynamicActors(class'ZA_GoldenInfo',Golden) break;
    if(C.ClipY<=0 || ((Golden==None || Golden.bWarmup) && !ShowOpponentWait()))
    {
        Super.UpdateRankAndSpread(C);
        return;
    }
    // The second timer uses the same row height as the stock timer.
    Shift=GoldenTimerRowHeight()/C.ClipY;
    ScoreY=MyScore.PosY; RankY=MyRank.PosY;
    SpreadY=MySpread.PosY; BackgroundY=MyScoreBackground.PosY;
    MyScore.PosY+=Shift; MyRank.PosY+=Shift;
    MySpread.PosY+=Shift; MyScoreBackground.PosY+=Shift;
    Super.UpdateRankAndSpread(C);
    MyScore.PosY=ScoreY; MyRank.PosY=RankY;
    MySpread.PosY=SpreadY; MyScoreBackground.PosY=BackgroundY;
}

simulated function DrawTimer(Canvas C)
{
	local GameReplicationInfo GRI;
	local int Minutes, Hours, Seconds;
    local UTComp_Warmup uWarmup;
    local ZA_GoldenInfo Golden;

    GRI = PlayerOwner.GameReplicationInfo;
    if(GRI==None) return;
    if(BS_xPlayer(PlayerOwner)!=None)
    {
        if(BS_xPlayer(PlayerOwner).uWarmup!=None)
           uWarmup=BS_xPlayer(PlayerOwner).uWarmup;
    }

    if(GRI.TimeLimit==0)
        Seconds=GRI.ElapsedTime;
    else if(GRI.RemainingTime>0 || GRI.ElapsedTime<60 || (uWarmup!=None && uWarmup.bInWarmup))
        Seconds=GRI.RemainingTime;
    else if(BS_xPlayer(PlayerOwner)==None || !BS_xPlayer(PlayerOwner).bInTimedOvertime)
        Seconds=GRI.ElapsedTime-GRI.TimeLimit*60-1;
    else
        Seconds=GRI.ElapsedTime-BS_xPlayer(PlayerOwner).OvertimeEndTime;

    foreach DynamicActors(class'ZA_GoldenInfo', Golden)
        break;
    if(Golden != None && !Golden.bWarmup)
    {
        Seconds = GoldenMatchClockSeconds(GRI.TimeLimit,Golden.SecondsElapsed);
    }
	TimerBackground.Tints[TeamIndex] = HudColorBlack;
    TimerBackground.Tints[TeamIndex].A = 150;


    DrawSpriteTileWidget( C, TimerBackground);
	DrawSpriteTileWidget( C, TimerBackgroundDisc);
	DrawSpriteTileWidget( C, TimerIcon);

	TimerMinutes.OffsetX = default.TimerMinutes.OffsetX - 80;
	TimerSeconds.OffsetX = default.TimerSeconds.OffsetX - 80;
	TimerDigitSpacer[0].OffsetX = Default.TimerDigitSpacer[0].OffsetX;
	TimerDigitSpacer[1].OffsetX = Default.TimerDigitSpacer[1].OffsetX;

	if( Seconds > 3600 )
    {
        Hours = Seconds / 3600;
        Seconds -= Hours * 3600;

		TimerHours.Value = Hours;
        DrawNumericTileWidget( C, TimerHours, DigitsBig);

		if(Hours>9)
		{
			TimerMinutes.OffsetX = default.TimerMinutes.OffsetX;
			TimerSeconds.OffsetX = default.TimerSeconds.OffsetX;
		}
		else
		{
			TimerMinutes.OffsetX = default.TimerMinutes.OffsetX -40;
			TimerSeconds.OffsetX = default.TimerSeconds.OffsetX -40;
			TimerDigitSpacer[0].OffsetX = Default.TimerDigitSpacer[0].OffsetX - 32;
			TimerDigitSpacer[1].OffsetX = Default.TimerDigitSpacer[1].OffsetX - 32;
		}
		DrawSpriteTileWidget( C, TimerDigitSpacer[0]);
	}
	DrawSpriteTileWidget( C, TimerDigitSpacer[1]);

	Minutes = Seconds / 60;
    Seconds -= Minutes * 60;

    TimerMinutes.Value = Min(Minutes, 60);
	TimerSeconds.Value = Min(Seconds, 60);

	DrawNumericTileWidget( C, TimerMinutes, DigitsBig);
	DrawNumericTileWidget( C, TimerSeconds, DigitsBig);
    if(ShowOpponentWait())
        DrawClockCaption(C,"WAITING FOR OPPONENT",GoldenTimerRowHeight());
    else if(Golden!=None && !Golden.bWarmup)
    {
        DrawGoldenTimer(C,Golden);
        DrawClockCaption(C,"ITEM CLOCK",0);
    }
}

// This display clock is independent of scores and never changes game rules.
simulated function int GoldenMatchClockSeconds(int BaseMinutes,int Elapsed)
{
    local int PastZero;
    if(Elapsed<=BaseMinutes*60) return Max(0,BaseMinutes*60-Elapsed);
    // Keep counting backwards: 00:01, 00:00, 59:59. Repeat every hour.
    PastZero=Elapsed-BaseMinutes*60;
    PastZero-=3600*(PastZero/3600);
    if(PastZero==0) return 0;
    return 3600-PastZero;
}

simulated function float GoldenTimerRowHeight()
{
    return (Abs(TimerBackgroundDisc.TextureCoords.Y2-TimerBackgroundDisc.TextureCoords.Y1)
        *TimerBackgroundDisc.TextureScale+5)*ResScaleY*HudScale;
}

simulated function DrawGoldenTimer(Canvas C,ZA_GoldenInfo Golden)
{
    local SpriteWidget Background,Disc,Icon,Spacer;
    local NumericWidget Minutes,Seconds;
    local Color Gold;
    local float Shift;
    local int Time;

    if(C.ClipY<=0) return;
    Shift=GoldenTimerRowHeight()/C.ClipY;
    // Copy the live widgets so native 3374 and the 3369 adapter retain their layout.
    Background=TimerBackground; Disc=TimerBackgroundDisc; Icon=TimerIcon;
    Spacer=default.TimerDigitSpacer[1];
    Minutes=TimerMinutes; Seconds=TimerSeconds;
    Minutes.OffsetX=default.TimerMinutes.OffsetX-80;
    Seconds.OffsetX=default.TimerSeconds.OffsetX-80;
    Background.PosY+=Shift; Disc.PosY+=Shift; Icon.PosY+=Shift;
    Spacer.PosY+=Shift; Minutes.PosY+=Shift; Seconds.PosY+=Shift;
    Gold=class'Canvas'.static.MakeColor(255,205,100,255);
    Disc.Tints[TeamIndex]=Gold;
    // Centre a low-resolution cup inside the stock timer disc.
    Icon.WidgetTexture=Texture'GoldenCup';
    Icon.OffsetX=(Icon.OffsetX+17)/0.7-32;
    Icon.OffsetY=(Icon.OffsetY+16.5)/0.7-32;
    Icon.TextureScale*=0.7;
    Icon.TextureCoords.X1=0; Icon.TextureCoords.Y1=0;
    Icon.TextureCoords.X2=64; Icon.TextureCoords.Y2=64;
    Icon.Tints[TeamIndex]=class'Canvas'.static.MakeColor(255,255,255,255);
    Spacer.Tints[TeamIndex]=Gold;
    Minutes.Tints[TeamIndex]=Gold; Seconds.Tints[TeamIndex]=Gold;
    DrawSpriteTileWidget(C,Background);
    DrawSpriteTileWidget(C,Disc);
    DrawSpriteTileWidget(C,Icon);
    if(Golden.bGolden)
    {
        Minutes.Value=Golden.FragTarget;
        Minutes.MinDigitCount=1; Minutes.bPadWithZeroes=0;
        DrawNumericTileWidget(C,Minutes,DigitsBig);
        DrawClockCaption(C,"TARGET",GoldenTimerRowHeight());
    }
    else
    {
        Time=Max(0,Golden.SecondsRemaining);
        Minutes.Value=Time/60; Seconds.Value=Time-Minutes.Value*60;
        DrawSpriteTileWidget(C,Spacer);
        DrawNumericTileWidget(C,Minutes,DigitsBig);
        DrawNumericTileWidget(C,Seconds,DigitsBig);
        DrawClockCaption(C,"GOLDEN FRAG",GoldenTimerRowHeight());
    }
}

simulated function string GoldenClockText(int Seconds)
{
    local int Minutes,Remainder;
    Minutes=Max(0,Seconds)/60;
    Remainder=Max(0,Seconds)-Minutes*60;
    return string(Minutes) $ ":" $ Right("0" $ string(Remainder),2);
}

simulated function DrawClockCaption(Canvas C,string Caption,float RowOffset)
{
    local Font SavedFont;
    local Color SavedColor;
    local byte SavedStyle;
    local float SavedScaleX,SavedScaleY,SavedX,SavedY;
    local float X,Y,W,H;

    SavedFont=C.Font; SavedColor=C.DrawColor; SavedStyle=C.Style;
    SavedScaleX=C.FontScaleX; SavedScaleY=C.FontScaleY;
    SavedX=C.CurX; SavedY=C.CurY;
    C.Font=GetFontSizeIndex(C,-2);
    C.FontScaleX=FMax(0.55,HudScale*0.75); C.FontScaleY=C.FontScaleX;
    C.StrLen(Caption,W,H);
    X=TimerBackground.PosX*C.ClipX+(TimerBackground.OffsetX+
        Abs(TimerBackground.TextureCoords.X2-TimerBackground.TextureCoords.X1))*
        TimerBackground.TextureScale*ResScaleY*HudScale+5*ResScaleY*HudScale;
    Y=TimerMinutes.PosY*C.ClipY+TimerMinutes.OffsetY*TimerMinutes.TextureScale*
        ResScaleY*HudScale+RowOffset-H*0.5;
    C.Style=ERenderStyle.STY_Alpha;
    if(Caption=="WAITING FOR OPPONENT")
    {
        X=FMax(6,C.ClipX*0.007);
        C.SetDrawColor(6,18,29,210);
        C.SetPos(X-4,Y-3);
        C.DrawTile(Texture'Engine.WhiteSquareTexture',W+8,H+6,0,0,1,1);
    }
    if(RowOffset==0) C.DrawColor=class'Canvas'.static.MakeColor(180,180,180,255);
    else C.DrawColor=class'Canvas'.static.MakeColor(255,205,100,255);
    C.SetPos(X,Y); C.DrawText(Caption,false);
    C.Font=SavedFont; C.DrawColor=SavedColor; C.Style=SavedStyle;
    C.FontScaleX=SavedScaleX; C.FontScaleY=SavedScaleY;
    C.SetPos(SavedX,SavedY);
}

simulated event PostRender(Canvas C)
{
    if(!bShowScoreBoard && !bShowLocalStats && class'ZA_VictoryView'.static.OnStage(PlayerOwner)) return;
    Super.PostRender(C);
}

defaultproperties
{
}
