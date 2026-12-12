//=============================================================================
// XmasMutator - Christmas CTF (cosmetic only).
//   * new capture sounds   (Red = Bells01, Blue = Bells02)
//   * starts XmasCTF, which paints the flags and bases as trees
// It replaces nothing and overrides no gameplay, so it sits alongside other mods.
//=============================================================================
class XmasMutator extends Mutator;

#exec AUDIO IMPORT FILE=Sounds\CapSoundBells01.wav NAME=CapSoundBells01 GROUP=CTF
#exec AUDIO IMPORT FILE=Sounds\CapSoundBells02.wav NAME=CapSoundBells02 GROUP=CTF

// :: New tree

#exec MESH IMPORT MESH=MyNewTree ANIVFILE=Models\anim_tree_painted_a.3d DATAFILE=Models\anim_tree_painted_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=MyNewTree X=0 Y=0 Z=-192 YAW=-64 PITCH=0 ROLL=0

// NUMFRAMES must match the frame count in anim_tree_painted_a.3d (90 assumed - same as the old tree)
#exec MESH SEQUENCE MESH=MyNewTree SEQ=ALL   STARTFRAME=0 NUMFRAMES=90 RATE=24
#exec MESH SEQUENCE MESH=MyNewTree SEQ=Still STARTFRAME=0 NUMFRAMES=2  RATE=24
#exec MESH SEQUENCE MESH=MyNewTree SEQ=Wind  STARTFRAME=2 NUMFRAMES=88 RATE=24

#exec MESHMAP NEW MESHMAP=MyNewTree MESH=MyNewTree
#exec MESHMAP SCALE MESHMAP=MyNewTree X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=newtree FILE=Textures\newtree.bmp GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=MyNewTree NUM=0 TEXTURE=newtree


#exec TEXTURE IMPORT NAME=borball00 FILE=Textures\borball00.bmp GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=borball01 FILE=Textures\borball01.bmp GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=borball02 FILE=Textures\borball02.bmp GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=borball03 FILE=Textures\borball03.bmp GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=borball04 FILE=Textures\borball04.bmp GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=MyNewTree NUM=1 TEXTURE=borball04

// :: old tree for reference

#exec MESH IMPORT MESH=TreeNew ANIVFILE=Models\XmasTreeNewScaled_a.3d DATAFILE=Models\XmasTreeNewScaled_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=TreeNew X=0 Y=0 Z=-192 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=TreeNew SEQ=ALL   STARTFRAME=0 NUMFRAMES=90 RATE=24
#exec MESH SEQUENCE MESH=TreeNew SEQ=Still STARTFRAME=0 NUMFRAMES=2  RATE=24
#exec MESH SEQUENCE MESH=TreeNew SEQ=Wind  STARTFRAME=2 NUMFRAMES=88 RATE=24

#exec MESHMAP NEW MESHMAP=TreeNew MESH=TreeNew
#exec MESHMAP SCALE MESHMAP=TreeNew X=0.1 Y=0.1 Z=0.2
#exec MESH SEQUENCE MESH=TreeNew SEQ=pflag STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec TEXTURE IMPORT NAME=Lospec500 FILE=Textures\LoSpec500.bmp GROUP=Skins


#exec TEXTURE IMPORT NAME=bbd00 FILE=Textures\bbd00.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbd01 FILE=Textures\bbd01.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbd02 FILE=Textures\bbd02.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbd03 FILE=Textures\bbd03.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbd04 FILE=Textures\bbd04.bmp GROUP=Skins

#exec TEXTURE IMPORT NAME=bbl00 FILE=Textures\bbl00.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbl01 FILE=Textures\bbl01.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbl02 FILE=Textures\bbl02.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbl03 FILE=Textures\bbl03.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbl04 FILE=Textures\bbl04.bmp GROUP=Skins


// Slot 0 = tree + star (LoSpec500). Slot 1 = bbl0N, slot 2 = bbd0N (N = team, 04 = no team).
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=0 TEXTURE=Lospec500
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=1 TEXTURE=bbl04
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=2 TEXTURE=bbd04

var Sound CaptureSoundRed, CaptureSoundBlue;
var Texture BodyTex;
var Texture BaubleL[5];
var Texture BaubleD[5];
var byte TeamHue[4];
var bool bInitialized;
var byte bTeamHasFlag[4];     // per-team bookkeeping for the one-tree-per-flag rule (1 = yes). UnrealScript has no bool arrays.
var byte bTeamHome[4];
var CTFFlag KeptFlag[4];      // flags that already have a carried visual this pass
var int NumKept;

function PostBeginPlay()
{
	local CTFGame CG;

	Super.PostBeginPlay();

	if ( !bInitialized )
	{
		bInitialized = True;
		if ( Level.Game != None && Level.Game.IsA('CTFGame') )
		{
			CG = CTFGame(Level.Game);
			if ( CaptureSoundRed  != None ) CG.CaptureSound[0] = CaptureSoundRed;
			if ( CaptureSoundBlue != None ) CG.CaptureSound[1] = CaptureSoundBlue;
		}
		SetTimer(0.1, True);
	}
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

function StyleAsTree(Actor A, int Idx, bool bCarried, float Rate)
{
	if ( A.Mesh != Mesh'MyNewTree' )
	{
		A.DrawType = DT_Mesh;
		A.Mesh = Mesh'MyNewTree';
	}
	A.Skin = None;
	A.MultiSkins[0] = BodyTex;
	A.MultiSkins[1] = BaubleL[Idx];
	//A.Texture = BaubleL[Idx];
	//A.MultiSkins[2] = BaubleD[Idx];
	A.LODBias = 3.0;
	A.bUnlit = False;
	A.bMeshEnviroMap = False;
	A.PrePivot = vect(0.0, 0.0, 0.0);

	if ( bCarried )
	{
		A.DrawScale = 0.01; // Hide the stock trailing flag while carried
	}
	else
	{
		A.DrawScale = 1.0;
		if ( A.AnimSequence != 'Wind' || A.AnimRate != Rate )
			A.LoopAnim('Wind', Rate);
	}
}

function Timer()
{
	local CTFFlag F;
	local FlagBase FB;
	local int Idx, i;
	local float Rate;

	for ( i = 0; i < 4; i++ )
	{
		bTeamHasFlag[i] = 0;
		bTeamHome[i] = 0;
	}

	foreach AllActors(class'CTFFlag', F)
	{
		Idx = SkinIdx(F.Team);
		F.LightHue = TeamHue[Min(F.Team, 3)];

		if ( F.bHeld )
			StyleAsTree(F, Idx, True, 2.0);      // shrinks the engine's trailing copy
		else
		{
			if ( F.Physics == PHYS_Falling )
				Rate = 4.0;
			else
				Rate = 0.4;
			StyleAsTree(F, Idx, False, Rate);
		}

		// The flag actor itself is only ever drawn while it lies dropped.
		F.bHidden = ( F.bHome || F.bHeld );

		if ( F.Team < 4 )
		{
			bTeamHasFlag[F.Team] = 1;
			if ( F.bHome )
				bTeamHome[F.Team] = 1;
		}
	}

	foreach AllActors(class'FlagBase', FB)
	{
		StyleAsTree(FB, SkinIdx(FB.Team), False, 0.4);

		// The base shows its tree only while its flag is home.
		if ( FB.Team < 4 && bTeamHasFlag[FB.Team] == 1 )
			FB.bHidden = ( bTeamHome[FB.Team] == 0 );
	}

	EnforceVisuals();
}

defaultproperties
{
	CaptureSoundRed=Sound'jrmxmasctf.CTF.CapSoundBells01'
	CaptureSoundBlue=Sound'jrmxmasctf.CTF.CapSoundBells02'
	BodyTex=Texture'jrmxmasctf.Skins.newtree'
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
	BaubleD(0)=Texture'jrmxmasctf.Skins.bbd00'
	BaubleD(1)=Texture'jrmxmasctf.Skins.bbd01'
	BaubleD(2)=Texture'jrmxmasctf.Skins.bbd02'
	BaubleD(3)=Texture'jrmxmasctf.Skins.bbd03'
	BaubleD(4)=Texture'jrmxmasctf.Skins.bbd04'
}