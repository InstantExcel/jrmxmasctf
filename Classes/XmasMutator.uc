//=============================================================================
// XmasMutator - Make flags into trees that drop exploding baubles and give a headshot if the star is shot.
//=============================================================================
class XmasMutator extends Mutator config(UnrealTournament);

// :: CTF Sounds 
#exec AUDIO IMPORT FILE=Sounds\CapSoundBells01.wav NAME=CapSoundBells01 GROUP=CTF
#exec AUDIO IMPORT FILE=Sounds\CapSoundBells02.wav NAME=CapSoundBells02 GROUP=CTF

// :: DOM sounds

#exec AUDIO IMPORT FILE=Sounds\ctrlpnt00.wav NAME=ctrlpnt00 GROUP=DOM
#exec AUDIO IMPORT FILE=Sounds\ctrlpnt01.wav NAME=ctrlpnt01 GROUP=DOM
#exec AUDIO IMPORT FILE=Sounds\ctrlpnt02.wav NAME=ctrlpnt02 GROUP=DOM
#exec AUDIO IMPORT FILE=Sounds\ctrlpnt03.wav NAME=ctrlpnt03 GROUP=DOM
#exec AUDIO IMPORT FILE=Sounds\ctrlpnt04.wav NAME=ctrlpnt04 GROUP=DOM
#exec AUDIO IMPORT FILE=Sounds\ctrlpnt05.wav NAME=ctrlpnt05 GROUP=DOM


//  :: ICONS ::

#exec TEXTURE IMPORT NAME=jrm_ui_tree_icon FILE=Textures\jrm_ui_tree_icon.bmp GROUP=Icons FLAGS=2 MIPS=OFF
// :: SKINS ::::

// #exec TEXTURE IMPORT NAME=newtree FILE=Textures\newtree.bmp GROUP=Skins FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=supernewtree FILE=Textures\supernewtree.bmp GROUP=Skins FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=supernewtreegrey FILE=Textures\supernewtreegrey.bmp GROUP=Skins FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=borball00 FILE=Textures\borball00.bmp GROUP=Skins FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=borball01 FILE=Textures\borball01.bmp GROUP=Skins FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=borball02 FILE=Textures\borball02.bmp GROUP=Skins FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=borball03 FILE=Textures\borball03.bmp GROUP=Skins FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=borball04 FILE=Textures\borball04.bmp GROUP=Skins FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=xmas_pot FILE=Textures\xmas_pot.bmp GROUP=Skins FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=ringbg00 FILE=Textures\ringbg00.bmp GROUP=Skins FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=ringbg01 FILE=Textures\ringbg01.bmp GROUP=Skins FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=StrPtl00 FILE=Textures\StrPtl00.bmp GROUP=FX FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=StrPtl01 FILE=Textures\StrPtl01.bmp GROUP=FX FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=StrPtl02 FILE=Textures\StrPtl02.bmp GROUP=FX FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=StrPtl03 FILE=Textures\StrPtl03.bmp GROUP=FX FLAGS=0 LODSET=2
#exec TEXTURE IMPORT NAME=StrPtl04 FILE=Textures\StrPtl04.bmp GROUP=FX FLAGS=0 LODSET=2

// :: Star FX 
#exec TEXTURE IMPORT NAME=jrmstarEnvMap FILE=Textures\jrmstarEnvMap.bmp GROUP=Skins FLAGS=0 LODSET=2


// :: Embedd... 
#exec OBJ LOAD FILE=Textures\temp_st.utx PACKAGE=jrmxmasctf


// :: New tree

#exec MESH IMPORT MESH=MyNewTree ANIVFILE=Models\anim_tree_painted_a.3d DATAFILE=Models\anim_tree_painted_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=MyNewTree X=0 Y=0 Z=-192 YAW=-64 PITCH=0 ROLL=0

// NUMFRAMES must match the frame count in anim_tree_painted_a.3d (90 assumed - same as the old tree)
#exec MESH SEQUENCE MESH=MyNewTree SEQ=ALL   STARTFRAME=0 NUMFRAMES=90 RATE=24
#exec MESH SEQUENCE MESH=MyNewTree SEQ=Still STARTFRAME=0 NUMFRAMES=2  RATE=24
#exec MESH SEQUENCE MESH=MyNewTree SEQ=Wind  STARTFRAME=2 NUMFRAMES=88 RATE=24

#exec MESHMAP NEW MESHMAP=MyNewTree MESH=MyNewTree
#exec MESHMAP SCALE MESHMAP=MyNewTree X=0.1 Y=0.1 Z=0.2


#exec MESHMAP SETTEXTURE MESHMAP=MyNewTree NUM=0 TEXTURE=supernewtree
#exec MESHMAP SETTEXTURE MESHMAP=MyNewTree NUM=1 TEXTURE=borball00

// :: LOOOOOOOOOOOOONNG TREE for Flag Base :: 


#exec MESH IMPORT MESH=LoooongTreee ANIVFILE=Models\xmas_no_twist_a.3d DATAFILE=Models\xmas_no_twist_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=LoooongTreee X=0 Y=0 Z=-96 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=LoooongTreee SEQ=ALL   STARTFRAME=0 NUMFRAMES=90 RATE=24
#exec MESH SEQUENCE MESH=LoooongTreee SEQ=Still STARTFRAME=0 NUMFRAMES=2  RATE=24
#exec MESH SEQUENCE MESH=LoooongTreee SEQ=Wind  STARTFRAME=2 NUMFRAMES=88 RATE=24

#exec MESHMAP NEW MESHMAP=LoooongTreee MESH=LoooongTreee
#exec MESHMAP SCALE MESHMAP=LoooongTreee X=0.1 Y=0.1 Z=0.2


#exec MESHMAP SETTEXTURE MESHMAP=LoooongTreee NUM=0 TEXTURE=supernewtree
#exec MESHMAP SETTEXTURE MESHMAP=LoooongTreee NUM=1 TEXTURE=borball00

// :: Star-less tree ::


#exec MESH IMPORT MESH=StarLessTree ANIVFILE=Models\StarLessTree_a.3d DATAFILE=Models\StarLessTree_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=StarLessTree X=0 Y=0 Z=-192 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=StarLessTree SEQ=ALL   STARTFRAME=0 NUMFRAMES=1 RATE=24
#exec MESH SEQUENCE MESH=StarLessTree SEQ=Still STARTFRAME=0 NUMFRAMES=2  RATE=24
#exec MESH SEQUENCE MESH=StarLessTree SEQ=Wind  STARTFRAME=1 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=StarLessTree MESH=StarLessTree
#exec MESHMAP SCALE MESHMAP=StarLessTree X=0.1 Y=0.1 Z=0.2

#exec MESHMAP SETTEXTURE MESHMAP=StarLessTree NUM=0 TEXTURE=supernewtree 
#exec MESHMAP SETTEXTURE MESHMAP=StarLessTree NUM=1 TEXTURE=borball04

// :: Win PAWN treeeeee :: 

#exec MESH IMPORT MESH=StarLessFlagBase ANIVFILE=Models\xmas_tree_win_a.3d DATAFILE=Models\xmas_tree_win_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=StarLessFlagBase X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=StarLessFlagBase SEQ=ALL   STARTFRAME=0 NUMFRAMES=90 RATE=24
#exec MESH SEQUENCE MESH=StarLessFlagBase SEQ=Still STARTFRAME=0 NUMFRAMES=2  RATE=24
#exec MESH SEQUENCE MESH=StarLessFlagBase SEQ=Wind  STARTFRAME=2 NUMFRAMES=88 RATE=24

#exec MESHMAP NEW MESHMAP=StarLessFlagBase MESH=StarLessFlagBase
#exec MESHMAP SCALE MESHMAP=StarLessFlagBase X=0.1 Y=0.1 Z=0.2

#exec MESHMAP SETTEXTURE MESHMAP=StarLessFlagBase NUM=0 TEXTURE=supernewtree
#exec MESHMAP SETTEXTURE MESHMAP=StarLessFlagBase NUM=1 TEXTURE=borball04



// :: Tree Star  ::


#exec MESH IMPORT MESH=TreeStar ANIVFILE=Models\tree_star_fx_a.3d DATAFILE=Models\tree_star_fx_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=TreeStar X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=TreeStar SEQ=ALL    STARTFRAME=0 NUMFRAMES=2 RATE=24
#exec MESH SEQUENCE MESH=TreeStar SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=TreeStar MESH=TreeStar
#exec MESHMAP SCALE MESHMAP=TreeStar X=0.1 Y=0.1 Z=0.2

#exec MESHMAP SETTEXTURE MESHMAP=TreeStar NUM=0 TEXTURE=supernewtree

// :: Tree Bauble ::: 


#exec MESH IMPORT MESH=BaubleDrop ANIVFILE=Models\bauble_drop_a.3d DATAFILE=Models\bauble_drop_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0
#exec MESH ORIGIN MESH=BaubleDrop X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=BaubleDrop SEQ=ALL   STARTFRAME=0 NUMFRAMES=2 RATE=24
#exec MESH SEQUENCE MESH=BaubleDrop SEQ=Still STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=BaubleDrop MESH=BaubleDrop
#exec MESHMAP SCALE MESHMAP=BaubleDrop X=0.1 Y=0.1 Z=0.2

#exec MESHMAP SETTEXTURE MESHMAP=BaubleDrop NUM=0 TEXTURE=borball00

// :: Tree Pot ::::


#exec MESH IMPORT MESH=TreePot ANIVFILE=Models\tree_pot_a.3d DATAFILE=Models\tree_pot_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=TreePot X=0 Y=0 Z=-64 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=TreePot SEQ=ALL    STARTFRAME=0 NUMFRAMES=90 RATE=24
#exec MESH SEQUENCE MESH=TreePot SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=TreePot MESH=TreePot
#exec MESHMAP SCALE MESHMAP=TreePot X=0.1 Y=0.1 Z=0.2

#exec MESHMAP SETTEXTURE MESHMAP=TreePot NUM=0 TEXTURE=xmas_pot

// :: Winner Wreath ::

#exec MESH IMPORT MESH=WinWreath ANIVFILE=Models\ring_name_a.3d DATAFILE=Models\ring_name_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=WinWreath  X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=WinWreath  SEQ=ALL    STARTFRAME=0 NUMFRAMES=2 RATE=24
#exec MESH SEQUENCE MESH=WinWreath  SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=WinWreath  MESH=WinWreath 
#exec MESHMAP SCALE MESHMAP=WinWreath  X=0.1 Y=0.1 Z=0.2

//#exec MESHMAP SETTEXTURE MESHMAP=WinWreath NUM=0 TEXTURE=ringbg01   // :: OLD PLACEHOLDER,,, 
#exec MESHMAP SETTEXTURE MESHMAP=WinWreath NUM=0 TEXTURE=WinRingTex
#exec MESHMAP SETTEXTURE MESHMAP=WinWreath NUM=1 TEXTURE=RingTex00
#exec MESHMAP SETTEXTURE MESHMAP=WinWreath NUM=2 TEXTURE=RingTex01

// ::  Star FX Mesh 

#exec MESH IMPORT MESH=StarFx ANIVFILE=Models\StarFx_a.3d DATAFILE=Models\StarFx_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=StarFx X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=StarFx SEQ=ALL    STARTFRAME=0 NUMFRAMES=10 RATE=24
#exec MESH SEQUENCE MESH=StarFx SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=StarFx MESH=StarFx
#exec MESHMAP SCALE MESHMAP=StarFx X=0.1 Y=0.1 Z=0.2

#exec MESHMAP SETTEXTURE MESHMAP=StarFx NUM=0 TEXTURE=borball04

// :: Tree Star Particle Mesh  Spiral .. 

#exec MESH IMPORT MESH=Spiral ANIVFILE=Models\TreeSpiralPart_a.3d DATAFILE=Models\TreeSpiralPart_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=Spiral X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=Spiral SEQ=ALL    STARTFRAME=0 NUMFRAMES=20 RATE=24
#exec MESH SEQUENCE MESH=Spiral SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24
#exec MESH SEQUENCE MESH=Spiral SEQ=SpinMeee    STARTFRAME=0 NUMFRAMES=20 RATE=24

#exec MESHMAP NEW MESHMAP=Spiral MESH=Spiral
#exec MESHMAP SCALE MESHMAP=Spiral X=0.8 Y=0.8 Z=1.6

#exec MESHMAP SETTEXTURE MESHMAP=Spiral NUM=0 TEXTURE=StrPtl04


// :: Show Pots or not... ::
var config bool bEnableTreePots;
var config bool EndPizazz;

var Sound CaptureSoundRed, CaptureSoundBlue;
var Texture BodyTex;
var Texture BaubleL[5];

var byte TeamHue[4];
var bool bInitialized;
var byte bTeamHasFlag[4];     // per-team bookkeeping for the one-tree-per-flag rule (1 = yes). UnrealScript has no bool arrays.
var byte bTeamHome[4];
var byte bStarPopped[4];
var CTFFlag KeptFlag[4];      // flags that already have a carried visual this pass
var int NumKept;
var bool bEndSceneStarted;  // Override for the 'win' camera :: 
var int WinningTeamIdx;
var Pawn LastCarrier[4];
// :: Player STATSS!!! : ::: : : :
var byte PrevFlagHeld[2];
var Pawn PrevFlagHolder[2];
var float PrevTeamScore[2];
var Pawn WinningScorer;

simulated function PostBeginPlay()
{
	local CTFGame CG;

	Super.PostBeginPlay();
	RegisterHUDMutator();

	if ( Role == ROLE_Authority && !bInitialized )
	{
		bInitialized = True;
		if ( Level.Game != None && Level.Game.IsA('CTFGame') )
		{
			CG = CTFGame(Level.Game);
			if ( CaptureSoundRed  != None ) CG.CaptureSound[0] = CaptureSoundRed;
			if ( CaptureSoundBlue != None ) CG.CaptureSound[1] = CaptureSoundBlue;
			CG.ScoreBoardType = class'XmasCTFScoreBoard';
		}
		Spawn(class'XmasMessagePatcher');
		if ( bEnableTreePots )
			SpawnPotsForFloatingTrees();
		SetTimer(0.1, True);
	}
}


function NotifyStarPopped(int TeamIdx)
{
	if ( TeamIdx >= 0 && TeamIdx < 4 )
		bStarPopped[TeamIdx] = 1;
}

function AddMutator(Mutator M)
{
	if ( M == Self )
		return;
	if ( NextMutator == None )
		NextMutator = M;
	else
		NextMutator.AddMutator(M);
}

function int SkinIdx(int T)
{
	if ( T < 0 || T > 3 )
		return 4;
	return T;
}
function bool FlagAlreadyKept(CTFFlag F)
{
	local int i;

	for ( i = 0; i < NumKept; i++ )
		if ( KeptFlag[i] == F )
			return True;
	return False;
}

// ONE carried visual per held flag (so never more than 2 in total), and only on
// the pawn that really holds it. Anything else is destroyed.
function EnforceVisuals()
{
	local CTFFlag F;
	local XmasCarriedVisual V;
	local Pawn H;

	NumKept = 0;

	// 1. Remove visuals that don't qualify, and duplicates for the same flag.
	foreach AllActors(class'XmasCarriedVisual', V)
	{
		if ( V.bDeleteMe )
			continue;
		if ( !V.IsCarrying() || NumKept >= 4 || FlagAlreadyKept(V.TrackedFlag) )
		{
			V.Kill();
			continue;
		}
		KeptFlag[NumKept++] = V.TrackedFlag;
	}

	// 2. Every genuinely held flag gets exactly one.
	foreach AllActors(class'CTFFlag', F)
	{
		if ( !F.bHeld || NumKept >= 4 || FlagAlreadyKept(F) )
			continue;

		H = F.Holder;
		if ( !class'XmasCarriedVisual'.static.ServerQualifies(F, H) )
			continue;

		V = Spawn(class'XmasCarriedVisual', H,, H.Location);
		if ( V != None )
		{
			V.Setup(F, H, SkinIdx(F.Team));
			KeptFlag[NumKept++] = F;
		}
	}
}

function StyleAsTree(Actor A, int Idx, bool bCarried, float Rate, optional bool bStarless)
{
	local Mesh TargetMesh;

	if ( A.IsA('FlagBase') )
	{
		if ( bEndSceneStarted && FlagBase(A).Team == WinningTeamIdx )
			TargetMesh = Mesh'StarLessFlagBase';
		else
			TargetMesh = Mesh'LoooongTreee';
	}
	else if ( bStarless )
	{
		TargetMesh = Mesh'StarLessTree';
	}
	else
	{
		TargetMesh = Mesh'MyNewTree';
	}

	if ( A.Mesh != TargetMesh )
	{
		A.DrawType = DT_Mesh;
		A.Mesh = TargetMesh;
	}
	A.Skin = None;
	A.MultiSkins[0] = BodyTex;
	A.MultiSkins[1] = BaubleL[Idx];
	A.LODBias = 3.0;
	A.bUnlit = False;
	A.bMeshEnviroMap = False;
	A.PrePivot = vect(0.0, 0.0, 0.0);
	A.Style = STY_Normal;

	if ( bCarried )
	{
		A.DrawScale = 0.01; // Hide the stock trailing flag while carried
	}
	else
	{
		A.DrawScale = 1.0;

		if ( A.IsA('FlagBase') )
		{
			if ( A.AnimSequence != 'Wind' )
				A.LoopAnim('Wind', Rate);
			else
				A.AnimRate = Rate;
		}
		else
		{
			// Freeze dropped trees on the Still pose
			if ( A.AnimSequence != 'Still' || A.bAnimLoop )
				A.PlayAnim('Still', 1.0);
		}
	}
}

function Timer()
{
	local CTFFlag F;
	local FlagBase FB;
	local TeamGamePlus TGP;
	local XmasPlayerStats CapStats;
	local int Idx, i, CapTeam;
	local float Rate;

	if ( bEndSceneStarted && WinningScorer != None )
		WinningScorer.bHidden = True;

	for ( i = 0; i < 4; i++ )
	{
		bTeamHasFlag[i] = 0;
		bTeamHome[i] = 0;
	}

	foreach AllActors(class'CTFFlag', F)
	{
		Idx = SkinIdx(F.Team);
		F.LightHue = TeamHue[Min(F.Team, 3)];

		if ( F.Team < 2 )
		{
			TGP = TeamGamePlus(Level.Game);
			CapTeam = 1 - F.Team; // Red (0) captures Blue's tree (1), Blue (1) captures Red's tree (0)

			// Detect capture: flag was held on previous tick, is now Home, and capturing team scored
			if ( PrevFlagHeld[F.Team] == 1 && F.bHome && !F.bHeld && PrevFlagHolder[F.Team] != None )
			{
				if ( TGP != None && TGP.Teams[CapTeam] != None && TGP.Teams[CapTeam].Score > PrevTeamScore[CapTeam] )
				{
					CapStats = GetOrCreateStats(PrevFlagHolder[F.Team].PlayerReplicationInfo);
					if ( CapStats != None )
						CapStats.TreeCaps++;
				}
			}

			PrevFlagHeld[F.Team] = byte(F.bHeld);
			if ( F.bHeld )
				PrevFlagHolder[F.Team] = F.Holder;
			else
				PrevFlagHolder[F.Team] = None;

			if ( TGP != None && TGP.Teams[CapTeam] != None )
				PrevTeamScore[CapTeam] = TGP.Teams[CapTeam].Score;
		}

		if ( F.bHeld )
		{
			if ( F.Team < 4 )
			{
				bStarPopped[F.Team] = 0; // Reset when picked up again
				if ( F.Holder != None )
					LastCarrier[F.Team] = F.Holder;
			}
			StyleAsTree(F, Idx, True, 2.0, False);
		}
		else
		{
			if ( F.bHome && F.Team < 4 )
				bStarPopped[F.Team] = 0; // Reset when returned to base

			if ( F.Physics == PHYS_Falling )
				Rate = 4.0;
			else
				Rate = 0.4;

			StyleAsTree(F, Idx, False, Rate, (F.Team < 4 && bStarPopped[F.Team] == 1));
		}

		// The flag actor itself is only ever drawn while it lies dropped.
		F.bHidden = ( F.bHome || F.bHeld );

		if ( F.Team < 4 )
		{
			bTeamHasFlag[F.Team] = 1;
			if ( F.bHome )
				bTeamHome[F.Team] = 1;
		}

		// :: End Scene camera handling..  
		CheckGameEndScene();
	}

	UpdateTeamMVPs();

foreach AllActors(class'FlagBase', FB)
	{
		if ( bEndSceneStarted )
		{
			FB.bHidden = False;
			StyleAsTree(FB, SkinIdx(FB.Team), False, 0.4);
		}
		else
		{
			StyleAsTree(FB, SkinIdx(FB.Team), False, 0.8);
		}

		// Keep the winning base visible at game over; otherwise show only while flag is home
		if ( bEndSceneStarted && FB.Team == WinningTeamIdx )
			FB.bHidden = False;
		else if ( FB.Team < 4 && bTeamHasFlag[FB.Team] == 1 )
			FB.bHidden = ( bTeamHome[FB.Team] == 0 );

		if ( !FB.bHidden )
			MaybeSpawnProximityStars(FB, SkinIdx(FB.Team));
	}

	EnforceVisuals();
}



function SpawnPotsForFloatingTrees()
{
	local FlagBase FB;
	local Actor HitActor;
	local vector HitLocation, HitNormal, TraceStart, TraceEnd;
	local float FloatGap, TrunkBottomZ;

	// Adjust this offset if your tree's trunk bottom sits above or below FB.Location.Z
	// With MESH ORIGIN Z=-160 and SCALE Z=0.2, check where the trunk bottom actually is relative to FB.Location
	local float TrunkOffsetZ;
	TrunkOffsetZ = 0.0; 

	foreach AllActors(class'FlagBase', FB)
	{
		TrunkBottomZ = FB.Location.Z + TrunkOffsetZ;
		TraceStart = FB.Location;
		TraceEnd = FB.Location - vect(0, 0, 512);

		// Trace straight down against world geometry only (bTraceActors = False)
		HitActor = FB.Trace(HitLocation, HitNormal, TraceEnd, TraceStart, False);

		if ( HitActor != None )
		{
			FloatGap = TrunkBottomZ - HitLocation.Z;

			// If the tree is floating more than 8 Unreal Units above the floor, spawn a pot on the floor
			if ( FloatGap > 8.0 )
			{
				Spawn(class'tree_pot', FB,, HitLocation, rot(0, 0, 0));
			}
		}
	}
}
function CheckGameEndScene()
{
	local Pawn WinnerPawn, P;
	local FlagBase FB, WinBase;
	local XmasEndStarPawn Statue;
	//local XmasEndCamDirector CamDir;
	local XmasNameRing NameRing;
	local TeamGamePlus TGP;
	local vector StarTopLoc;
	local int i, BestTeam;
	local float BestTeamScore, BestPlayerScore;

	if ( !EndPizazz || bEndSceneStarted || Level.Game == None || !Level.Game.bGameEnded )
		return;

	if ( !Level.Game.IsA('TeamGamePlus') )
		return;

	// 1. Determine the actual winning team from TeamGamePlus.Teams[]
	TGP = TeamGamePlus(Level.Game);
	BestTeamScore = -999999.0;
	BestTeam = 0;

	for ( i = 0; i < 4; i++ )
	{
		if ( TGP.Teams[i] != None && TGP.Teams[i].Score > BestTeamScore )
		{
			BestTeamScore = TGP.Teams[i].Score;
			BestTeam = i;
		}
	}

	WinningTeamIdx = BestTeam;

	// 2. Primary pick: the winning team's #1 MVP (most tree captures, then highest score)
	WinnerPawn = GetTeamMVP(WinningTeamIdx);

	// 3. Fallback 1: the player who was carrying the enemy flag when the winning capture happened
	if ( WinnerPawn == None )
	{
		if ( BestTeam == 0 && LastCarrier[1] != None && !LastCarrier[1].bDeleteMe )
			WinnerPawn = LastCarrier[1];
		else if ( BestTeam == 1 && LastCarrier[0] != None && !LastCarrier[0].bDeleteMe )
			WinnerPawn = LastCarrier[0];
	}

	// 4. Fallback 2: highest-scoring player on the winning team
	if ( WinnerPawn == None )
	{
		BestPlayerScore = -999999.0;
		for ( P = Level.PawnList; P != None; P = P.NextPawn )
		{
			if ( P.PlayerReplicationInfo != None && P.PlayerReplicationInfo.Team == BestTeam )
			{
				if ( P.PlayerReplicationInfo.Score > BestPlayerScore )
				{
					BestPlayerScore = P.PlayerReplicationInfo.Score;
					WinnerPawn = P;
				}
			}
		}
	}

	if ( WinnerPawn == None || WinnerPawn.PlayerReplicationInfo == None )
		return;

	bEndSceneStarted = True;
	WinningScorer = WinnerPawn;

	// Find the winning team's FlagBase
	foreach AllActors(class'FlagBase', FB)
	{
		if ( FB.Team == WinningTeamIdx )
		{
			WinBase = FB;
			break;
		}
	}

	if ( WinBase == None )
		return;

	// A. Hide the real scoring player
	WinnerPawn.bHidden = True;

	// B. Spawn the scaled clone atop the starless tree
	StarTopLoc = WinBase.Location + vect(0.0, 0.0, 96.0);
	Statue = Spawn(class'XmasEndStarPawn',,, StarTopLoc, WinnerPawn.Rotation);
	if ( Statue != None )
		Statue.SourcePawn = WinnerPawn;

	// C. Spawn the rotating name ring around the statue
	NameRing = Spawn(class'XmasNameRing',,, StarTopLoc + vect(0.0, 0.0, -40.0));
	if ( NameRing != None )
	{
		NameRing.WinnerName = WinnerPawn.PlayerReplicationInfo.PlayerName;
		NameRing.TeamIdx = WinningTeamIdx;
	}


}

function XmasPlayerStats GetOrCreateStats(PlayerReplicationInfo PRI)
{
	local XmasPlayerStats S;

	if ( PRI == None )
		return None;

	foreach AllActors(class'XmasPlayerStats', S)
	{
		if ( !S.bDeleteMe && S.OwnerPRI == PRI )
			return S;
	}

	S = Spawn(class'XmasPlayerStats');
	if ( S != None )
		S.OwnerPRI = PRI;
	return S;
}

function UpdateTeamMVPs()
{
	local XmasPlayerStats S, BestStats[2];
	local Pawn P;
	local int T;

	// Ensure every active player has a stats actor
	for ( P = Level.PawnList; P != None; P = P.NextPawn )
	{
		if ( P.PlayerReplicationInfo != None && !P.PlayerReplicationInfo.bIsSpectator )
			GetOrCreateStats(P.PlayerReplicationInfo);
	}

	// Reset MVP flags and find #1 per team (TreeCaps first, then Score)
	foreach AllActors(class'XmasPlayerStats', S)
	{
		if ( S.bDeleteMe || S.OwnerPRI == None )
			continue;

		S.bIsTeamMVP = False;
		T = S.OwnerPRI.Team;
		if ( T == 0 || T == 1 )
		{
			if ( BestStats[T] == None
				|| S.TreeCaps > BestStats[T].TreeCaps
				|| (S.TreeCaps == BestStats[T].TreeCaps && S.OwnerPRI.Score > BestStats[T].OwnerPRI.Score) )
			{
				BestStats[T] = S;
			}
		}
	}

	if ( BestStats[0] != None ) BestStats[0].bIsTeamMVP = True;
	if ( BestStats[1] != None ) BestStats[1].bIsTeamMVP = True;
}

function Pawn GetTeamMVP(int TeamIdx)
{
	local XmasPlayerStats S;
	local Pawn P;

	foreach AllActors(class'XmasPlayerStats', S)
	{
		if ( !S.bDeleteMe && S.bIsTeamMVP && S.OwnerPRI != None && S.OwnerPRI.Team == TeamIdx )
		{
			for ( P = Level.PawnList; P != None; P = P.NextPawn )
			{
				if ( P.PlayerReplicationInfo == S.OwnerPRI )
					return P;
			}
		}
	}
	return None;
}




simulated function PostRender(Canvas C)
{
	local XmasPlayerStats S, Ordered[16];
	local int Count, i, j, TeamPass;
	local float XPos, YPos, XL, YL;
	local string Line;
	local XmasPlayerStats Temp;

	if ( NextHUDMutator != None )
		NextHUDMutator.PostRender(C);

	if ( C == None || C.Viewport == None || C.Viewport.Actor == None )
		return;

	// Collect all replicated player stats
	Count = 0;
	foreach AllActors(class'XmasPlayerStats', S)
	{
		if ( !S.bDeleteMe && S.OwnerPRI != None && Count < 16 )
			Ordered[Count++] = S;
	}

	if ( Count == 0 )
		return;

	// Sort by Team, then TreeCaps descending, then Score descending
	for ( i = 0; i < Count - 1; i++ )
	{
		for ( j = i + 1; j < Count; j++ )
		{
			if ( Ordered[j].TreeCaps > Ordered[i].TreeCaps
				|| (Ordered[j].TreeCaps == Ordered[i].TreeCaps && Ordered[j].OwnerPRI.Score > Ordered[i].OwnerPRI.Score) )
			{
				Temp = Ordered[i];
				Ordered[i] = Ordered[j];
				Ordered[j] = Temp;
			}
		}
	}

	C.Font = C.SmallFont;
	C.Style = ERenderStyle.STY_Translucent;
	XPos = C.ClipX - 210.0;
	YPos = C.ClipY * 0.25;
	C.DrawColor.R = 255;
	C.DrawColor.G = 220;
	C.DrawColor.B = 64;
	C.SetPos(XPos, YPos);
	C.DrawText("TREE CAPTURES", False);
	C.StrLen("A", XL, YL);
	YPos += YL + 4.0;

	// Draw Red Team (0) then Blue Team (1)
	for ( TeamPass = 0; TeamPass < 2; TeamPass++ )
	{
		for ( i = 0; i < Count; i++ )
		{
			S = Ordered[i];
			if ( S.OwnerPRI.Team != TeamPass )
				continue;

			if ( S.bIsTeamMVP )
			{
				C.DrawColor.R = 255;
				C.DrawColor.G = 230;
				C.DrawColor.B = 80; // Gold highlight for team #1
				Line = "[#1] " $ S.OwnerPRI.PlayerName $ " : " $ S.TreeCaps $ " (" $ int(S.OwnerPRI.Score) $ ")";
			}
			else
			{
				if ( TeamPass == 0 )
				{
					C.DrawColor.R = 255;
					C.DrawColor.G = 90;
					C.DrawColor.B = 90;
				}
				else
				{
					C.DrawColor.R = 90;
					C.DrawColor.G = 170;
					C.DrawColor.B = 255;
				}
				Line = "     " $ S.OwnerPRI.PlayerName $ " : " $ S.TreeCaps $ " (" $ int(S.OwnerPRI.Score) $ ")";
			}

			C.SetPos(XPos, YPos);
			C.DrawText(Line, False);
			YPos += YL + 2.0;
		}
		YPos += 6.0;
	}
}

function SpawnTreeSpiralFx(Actor TreeActor, int SkinIdx)
{
	local TreeSpiralFx Fx;

	if ( TreeActor == None )
		return;

	Fx = Spawn(class'TreeSpiralFx',,, TreeActor.Location + vect(0.0, 0.0, 16.0));
	if ( Fx != None )
		Fx.Setup(TreeActor, SkinIdx);
}

function MaybeSpawnProximityStars(Actor TreeActor, int SkinIdx)
{
	local Pawn P;
	local SmallStarFx Star;
	local rotator R;
	local vector SpawnLoc;
	local bool bPlayerNear;

	if ( TreeActor == None || TreeActor.bHidden )
		return;

	// Check if any living player is within 180 UU of this tree
	foreach TreeActor.RadiusActors(class'Pawn', P, 180.0)
	{
		if ( P.bIsPlayer && P.Health > 0 && !P.bHidden )
		{
			bPlayerNear = True;
			break;
		}
	}

	// ~25% chance per 0.1s Timer tick (~2.5 stars/sec while a player stands nearby)
	if ( bPlayerNear && FRand() < 0.25 )
	{
		R.Yaw = Rand(65536);
		SpawnLoc = TreeActor.Location + vector(R) * (16.0 + FRand() * 34.0);
		SpawnLoc.Z += -20.0 + FRand() * 90.0;

		Star = Spawn(class'SmallStarFx',,, SpawnLoc, R);
		if ( Star != None )
			Star.Setup(TreeActor, SkinIdx);
	}
}

defaultproperties
{
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
	bEnableTreePots=False
	EndPizazz=False
	CaptureSoundRed=Sound'jrmxmasctf.CTF.CapSoundBells01'
	CaptureSoundBlue=Sound'jrmxmasctf.CTF.CapSoundBells02'
	BodyTex=Texture'jrmxmasctf.Skins.supernewtree'
	LODBias=7
	
	TeamHue(0)=0
	TeamHue(1)=170
	TeamHue(2)=85
	TeamHue(3)=35
	BaubleL(0)=Texture'jrmxmasctf.Skins.borball00'
	BaubleL(1)=Texture'jrmxmasctf.Skins.borball01'
	BaubleL(2)=Texture'jrmxmasctf.Skins.borball02'
	BaubleL(3)=Texture'jrmxmasctf.Skins.borball03'
	BaubleL(4)=Texture'jrmxmasctf.Skins.borball04'

}