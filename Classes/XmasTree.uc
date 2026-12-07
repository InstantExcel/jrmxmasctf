//=============================================================================
// XmasTree - a CTFFlag that looks like a Christmas tree (CTF flag replacement).
// ALL mesh + texture imports for the package live in this file, because the
// other classes depend on it and so it is always compiled first.
//=============================================================================
class XmasTree expands CTFFlag;

// Re-scaled Tree 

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

// ---- Health pack (multi present) ----
#exec MESH IMPORT MESH=PresentSmall ANIVFILE=Models\xmaspressiesmall_a.3d DATAFILE=Models\xmaspressiesmall_d.3d X=0 Y=0 Z=0 
#exec MESH ORIGIN MESH=PresentSmall X=0 Y=0 Z=-384 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=PresentSmall SEQ=All   STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=PresentSmall SEQ=Still STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW   MESHMAP=PresentSmall MESH=PresentSmall
#exec MESHMAP SCALE MESHMAP=PresentSmall X=0.1 Y=0.1 Z=0.2

// ---- Medbox (single present) ----
#exec MESH IMPORT MESH=PresentBig ANIVFILE=Models\xmaspressiebig_a.3d DATAFILE=Models\xmaspressiebig_d.3d X=0 Y=0 Z=0 
#exec MESH ORIGIN MESH=PresentBig X=0 Y=0 Z=-256 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=PresentBig SEQ=All   STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=PresentBig SEQ=Still STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW   MESHMAP=PresentBig MESH=PresentBig
#exec MESHMAP SCALE MESHMAP=PresentBig X=0.1 Y=0.1 Z=0.2

// ---- Health vial (candy cane) ----
#exec MESH IMPORT MESH=Cane ANIVFILE=Models\candycane_a.3d DATAFILE=Models\candycane_d.3d X=0 Y=0 Z=0 
#exec MESH ORIGIN MESH=Cane X=0 Y=0 Z=-512 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=Cane SEQ=All   STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Cane SEQ=Still STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW   MESHMAP=Cane MESH=Cane
#exec MESHMAP SCALE MESHMAP=Cane X=0.1 Y=0.1 Z=0.2

// ---- Textures (8-bit paletted .pcx) ----
#exec TEXTURE IMPORT NAME=GenericTree FILE=Textures\GenericTree.pcx GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=PresentSmall   NUM=0 TEXTURE=GenericTree
#exec MESHMAP SETTEXTURE MESHMAP=PresentBig NUM=0 TEXTURE=GenericTree
#exec MESHMAP SETTEXTURE MESHMAP=Cane         NUM=0 TEXTURE=GenericTree


var Texture BaubleL[5];      // slot 1 = env-mapped baubles: goes in the actor's TEXTURE property, NOT MultiSkins[1]
                             // bbl00..bbl04 (index = team, 4 = no team)
var Texture BaubleD[5];      // MultiSkins[2]: bbd00..bbd04
var byte    TeamHue[4];      // light colour per team (UT hue: 0=red 85=green 170=blue)
var byte    AppliedTeam;     // last team we styled for (255 = not yet)
var Texture BodyTex;         // MultiSkins[0]: LoSpec500 (tree + star)
var FlagBase MyBase;         // this team's flag base (cached)

// ---- carried tree (CTF) ----
var XmasCarriedTree Carried; // our own tree that follows the carrier
var float  HeldRealScale;    // the engine-drawn carried flag is shrunk to this (invisible)
var float  CarriedScale;     // size of the tree we draw on the carrier
var vector CarriedOffset;    // from the carrier's hitbox centre to the tree's pivot

// 0..3 = team, anything else = no team (04 textures)
static function int SkinIdx(int T)
{
	if ( T < 0 || T > 3 )
		return 4;
	return T;
}

// One place that dresses ANY actor (flag, flag base, control point) as a tree.
static function StyleActor(Actor A, int Idx)
{
	A.Skin = None;                         // Skin would override every slot
	A.MultiSkins[0] = default.BodyTex;
	A.MultiSkins[1] = None;                // env-mapped polys ignore this slot...
	A.Texture = default.BaubleL[Idx];      // ...and take the actor's Texture instead
	A.MultiSkins[2] = default.BaubleD[Idx];
	A.LODBias = default.LODBias;
	A.bUnlit = False;                      // stock flag/CP are unlit: use per-polygon flags instead
	A.bMeshEnviroMap = False;              // stock CP env-maps the WHOLE mesh
}

function PostBeginPlay()
{
	Super(Actor).PostBeginPlay();

	// Safety net: if the compile-time default failed to resolve, load it now.
	if ( Mesh == None )
		Mesh = Mesh(DynamicLoadObject("jrmxmasctf.TreeNew", class'Mesh', true));
	if ( Mesh == None )
		Log("XmasTree: TreeNew mesh is missing from the package!");
}

// FlagBase sets Team AFTER the flag spawns, and Team replicates to clients later
// still, so we watch for it. Runs on server AND clients (simulated).
simulated event Tick(float DeltaTime)
{
	Super.Tick(DeltaTime);

	if ( Team != AppliedTeam )
		ApplyTeam();

	if ( Skin != None )
		Skin = None;
	if ( AnimSequence != 'Wind' )
		LoopAnim('Wind', 1.0);

	if ( MyBase != None )
	{
		if ( MyBase.Skin != None )
			MyBase.Skin = None;
		if ( MyBase.AnimSequence != 'Wind' )
			MyBase.LoopAnim('Wind', 1.0);
	}

	if ( bHeld )
	{
		// The engine draws the carried flag itself, trailing behind the player, using
		// this actor's mesh. Shrink that copy and draw our own tree on the carrier.
		if ( DrawScale != HeldRealScale )
			DrawScale = HeldRealScale;
		if ( Carried == None || Carried.bDeleteMe )
			SpawnCarried();
	}
	else
	{
		if ( DrawScale != Default.DrawScale )
			DrawScale = Default.DrawScale;
		if ( Carried != None )
		{
			Carried.Destroy();
			Carried = None;
		}
	}
}

simulated function ApplyTeam()
{
	local FlagBase FB;
	local int T;

	AppliedTeam = Team;
	T = SkinIdx(Team);
	Log("XmasTree "$Self$": team "$Team$" skin index "$T);

	StyleActor(Self, T);
	LightHue = TeamHue[Min(Team, 3)];      // team light (also the carrier's glow)

	// Give this team's flag base the same tree
	MyBase = None;
	if ( Mesh != None )
	{
		foreach AllActors(class'FlagBase', FB)
			if ( FB.Team == Team )
			{
				MyBase = FB;
				FB.DrawType = DT_Mesh;
				FB.Mesh = Mesh;
				FB.DrawScale = Default.DrawScale;
				StyleActor(FB, T);
				FB.LoopAnim('Wind', 1.0);
			}
	}
}

simulated function SpawnCarried()
{
	local Pawn H;
	local PlayerReplicationInfo PRI;

	if ( Level.NetMode == NM_DedicatedServer )
		return;

	// Holder is not replicated, but PRI.HasFlag is.
	if ( Role == ROLE_Authority )
		H = Holder;
	else
	{
		foreach AllActors(class'PlayerReplicationInfo', PRI)
			if ( PRI.HasFlag == Self )
			{
				H = Pawn(PRI.Owner);
				break;
			}
	}
	if ( H == None )
		return;

	Carried = Spawn(class'XmasCarriedTree', H,, H.Location);
	if ( Carried != None )
		Carried.Setup(Self, H);
}

state Held
{
	event FellOutOfWorld()
	{
	}

	function Timer()
	{
		if ( Holder == None )
			SendHome();
	}

	function BeginState()
	{
		bHeld = true;
		bCollideWorld = false;
		bKnownLocation = false;
		HomeBase.PlayAlarm();
		SetPhysics(PHYS_None);
		SetCollision(false, false, false);
		SetTimer(10.0, true);
		DrawScale = HeldRealScale;
	}

	function EndState()
	{
		bHeld = false;
		DrawScale = Default.DrawScale;
	}
}

defaultproperties
{
	Mesh=LodMesh'TreeNew'
	CollisionHeight=48.000000
	DrawScale=1.000000
	PrePivot=(X=0.000000,Y=0.000000,Z=0.000000)
	Skin=None
	bUnlit=False
	LODBias=3.000000
	Texture=Texture'jrmxmasctf.Skins.bbl04'
	BodyTex=Texture'jrmxmasctf.Skins.Lospec500'
	AppliedTeam=255

	TeamHue(0)=0
	TeamHue(1)=170
	TeamHue(2)=85
	TeamHue(3)=35

	BaubleL(0)=Texture'jrmxmasctf.Skins.bbl00'
	BaubleL(1)=Texture'jrmxmasctf.Skins.bbl01'
	BaubleL(2)=Texture'jrmxmasctf.Skins.bbl02'
	BaubleL(3)=Texture'jrmxmasctf.Skins.bbl03'
	BaubleL(4)=Texture'jrmxmasctf.Skins.bbl04'
	BaubleD(0)=Texture'jrmxmasctf.Skins.bbd00'
	BaubleD(1)=Texture'jrmxmasctf.Skins.bbd01'
	BaubleD(2)=Texture'jrmxmasctf.Skins.bbd02'
	BaubleD(3)=Texture'jrmxmasctf.Skins.bbd03'
	BaubleD(4)=Texture'jrmxmasctf.Skins.bbd04'

	HeldRealScale=0.010000
	CarriedScale=0.900000
	CarriedOffset=(X=0.000000,Y=0.000000,Z=48.000000)
}
