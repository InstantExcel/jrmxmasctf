//=============================================================================
// XmasTree - a CTFFlag that looks like a Christmas tree (CTF flag replacement).
// ALL mesh + texture imports for the package live in this file, because the
// other classes depend on it and so it is always compiled first.
//=============================================================================
class XmasTree expands CTFFlag;

// Re-scaled Tree 

#exec MESH IMPORT MESH=TreeNew ANIVFILE=Models\XmasTreeNewScaled_a.3d DATAFILE=Models\XmasTreeNewScaled_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=TreeNew X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=TreeNew SEQ=ALL   STARTFRAME=0 NUMFRAMES=90 RATE=24
#exec MESH SEQUENCE MESH=TreeNew SEQ=Still STARTFRAME=0 NUMFRAMES=2  RATE=24
#exec MESH SEQUENCE MESH=TreeNew SEQ=Wind  STARTFRAME=2 NUMFRAMES=88 RATE=24

#exec MESHMAP NEW MESHMAP=TreeNew MESH=TreeNew
#exec MESHMAP SCALE MESHMAP=TreeNew X=0.1 Y=0.1 Z=0.2
#exec MESH SEQUENCE MESH=TreeNew SEQ=pflag STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec TEXTURE IMPORT NAME=Lospec500 FILE=Textures\LoSpec500.bmp GROUP=Skins

#exec TEXTURE IMPORT NAME=benvmap00 FILE=Textures\benvmap00.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=benvmap01 FILE=Textures\benvmap01.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=benvmap02 FILE=Textures\benvmap02.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=benvmap03 FILE=Textures\benvmap03.bmp GROUP=Skins

// Slot 0 = tree + star (LoSpec500, never changes). Slot 1 = baubles (env map, team colour).
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=0 TEXTURE=Lospec500
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=1 TEXTURE=benvmap00



// ---- Health pack (multi present) ----
#exec MESH IMPORT MESH=PresentBig ANIVFILE=Models\xmaspressiesmall_a.3d DATAFILE=Models\xmaspressiesmall_d.3d X=0 Y=0 Z=0 
#exec MESH ORIGIN MESH=PresentBig X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=PresentBig SEQ=All   STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=PresentBig SEQ=Still STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW   MESHMAP=PresentBig MESH=PresentBig
#exec MESHMAP SCALE MESHMAP=PresentBig X=0.1 Y=0.1 Z=0.2

// ---- Medbox (single present) ----
#exec MESH IMPORT MESH=PresentSmall ANIVFILE=Models\xmaspressiebig_a.3d DATAFILE=Models\xmaspressiebig_d.3d X=0 Y=0 Z=0 
#exec MESH ORIGIN MESH=PresentSmall X=0 Y=0 Z=-0.5 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=PresentSmall SEQ=All   STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=PresentSmall SEQ=Still STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW   MESHMAP=PresentSmall MESH=PresentSmall
#exec MESHMAP SCALE MESHMAP=PresentSmall X=0.1 Y=0.1 Z=0.2

// ---- Health vial (candy cane) ----
#exec MESH IMPORT MESH=Cane ANIVFILE=Models\candycane_a.3d DATAFILE=Models\candycane_d.3d X=0 Y=0 Z=0 
#exec MESH ORIGIN MESH=Cane X=0 Y=0 Z=-1 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=Cane SEQ=All   STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Cane SEQ=Still STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW   MESHMAP=Cane MESH=Cane
#exec MESHMAP SCALE MESHMAP=Cane X=0.1 Y=0.1 Z=0.2

// ---- Textures (8-bit paletted .pcx) ----
#exec TEXTURE IMPORT NAME=GenericTree FILE=Textures\GenericTree.pcx GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=PresentBig   NUM=0 TEXTURE=GenericTree
#exec MESHMAP SETTEXTURE MESHMAP=PresentSmall NUM=0 TEXTURE=GenericTree
#exec MESHMAP SETTEXTURE MESHMAP=Cane         NUM=0 TEXTURE=GenericTree


var Texture TeamBauble[4];   // MultiSkins[1] per team: 0=red 1=blue 2=green 3=gold
var byte    TeamHue[4];      // light colour per team (UT hue: 0=red 85=green 170=blue)
var byte    AppliedTeam;     // last team we styled for (255 = not yet)
var Texture BodyTex;         // slot 0 (tree + star) - forced so no stock team Skin can override it
var FlagBase MyBase;         // this team's flag base (cached)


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

	// Skin overrides EVERY slot that has no MultiSkin, so a stock team Skin turns the
	// whole tree red/blue. Keep it empty, and keep the wind animation running.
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
}

simulated function ApplyTeam()
{
	local FlagBase FB;
	local int T;

	AppliedTeam = Team;
	T = Min(Team, 3);
	Log("XmasTree "$Self$": team "$Team$" bauble "$TeamBauble[T]);

	Skin = None;
	MultiSkins[0] = BodyTex;                 // tree + star: never changes
	if ( TeamBauble[T] != None )
		MultiSkins[1] = TeamBauble[T];       // baubles: team colour

	// Team light (this is also what the flag carrier glows with)
	LightHue = TeamHue[T];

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
				FB.bUnlit = False;
				FB.Skin = None;
				FB.MultiSkins[0] = BodyTex;
				if ( TeamBauble[T] != None )
					FB.MultiSkins[1] = TeamBauble[T];
				FB.LoopAnim('Wind', 1.0);
			}
	}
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
		DrawScale = Default.DrawScale * 0.66;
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
	DrawScale=1.2
	bUnlit=False
	BodyTex=Texture'jrmxmasctf.Skins.Lospec500'
	AppliedTeam=255
	TeamHue(0)=0
	TeamHue(1)=170
	TeamHue(2)=85
	TeamHue(3)=40
	
	TeamBauble(0)=Texture'jrmxmasctf.Skins.benvmap00'
	TeamBauble(1)=Texture'jrmxmasctf.Skins.benvmap01'
	TeamBauble(2)=Texture'jrmxmasctf.Skins.benvmap02'
	TeamBauble(3)=Texture'jrmxmasctf.Skins.benvmap03'
}
