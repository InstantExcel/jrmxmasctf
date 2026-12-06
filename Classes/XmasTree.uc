//=============================================================================
// XmasTree - a CTFFlag that looks like a Christmas tree (CTF flag replacement).
// ALL mesh + texture imports for the package live in this file, because the
// other classes depend on it and so it is always compiled first.
//=============================================================================
class XmasTree expands CTFFlag;

// ---- Christmas tree (flag, flag base, DOM control point) ----
#exec MESH IMPORT MESH=XmasTreeM ANIVFILE=Models\xmastree_a.3d DATAFILE=Models\xmastree_d.3d X=0 Y=0 Z=0 
#exec MESH ORIGIN MESH=XmasTreeM X=0 Y=0 Z=-2 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=XmasTreeM SEQ=All   STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=XmasTreeM SEQ=Still STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=XmasTreeM SEQ=pflag STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW   MESHMAP=XmasTreeM MESH=XmasTreeM
#exec MESHMAP SCALE MESHMAP=XmasTreeM X=0.1 Y=0.1 Z=0.2

// Re-scaled Tree 

#exec MESH IMPORT MESH=TreeNew ANIVFILE=Models\XmasTreeNewScaled_a.3d DATAFILE=Models\XmasTreeNewScaled_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=TreeNew X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=TreeNew SEQ=ALL    STARTFRAME=0 NUMFRAMES=12 RATE=24
#exec MESH SEQUENCE MESH=TreeNew SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=TreeNew MESH=TreeNew
#exec MESHMAP SCALE MESHMAP=TreeNew X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Lospec500 FILE=Textures\LoSpec500.bmp GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=0 TEXTURE=Lospec500
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=1 TEXTURE=Lospec500

#exec TEXTURE IMPORT NAME=benvmap00 FILE=Textures\benvmap00.bmp GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=benvmap01 FILE=Textures\benvmap01.bmp GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=benvmap02 FILE=Textures\benvmap02.bmp GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=benvmap03 FILE=Textures\benvmap03.bmp GROUP=Skins FLAGS=2

#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=2 TEXTURE=benvmap00
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=3 TEXTURE=benvmap00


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
#exec MESHMAP SETTEXTURE MESHMAP=XmasTreeM    NUM=0 TEXTURE=GenericTree
#exec MESHMAP SETTEXTURE MESHMAP=PresentBig   NUM=0 TEXTURE=GenericTree
#exec MESHMAP SETTEXTURE MESHMAP=PresentSmall NUM=0 TEXTURE=GenericTree
#exec MESHMAP SETTEXTURE MESHMAP=Cane         NUM=0 TEXTURE=GenericTree


var Texture TeamBauble[4];   // MultiSkins[1] per team: 0=red 1=blue 2=green 3=gold
var byte    TeamHue[4];      // light colour per team (UT hue: 0=red 85=green 170=blue)
var byte    AppliedTeam;     // last team we styled for (255 = not yet)

function PostBeginPlay()
{
	Super(Actor).PostBeginPlay();

	// Safety net: if the compile-time default failed to resolve, load it now.
	if ( Mesh == None )
		Mesh = Mesh(DynamicLoadObject("jrmxmasctf.XmasTreeM", class'Mesh', true));
	if ( Mesh == None )
		Log("XmasTree: XmasTreeM mesh is missing from the package!");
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
		DrawScale = 0.4;
	}

	function EndState()
	{
		bHeld = false;
		DrawScale = 0.6;
	}
}

// FlagBase sets Team AFTER the flag spawns, and Team replicates to clients later
// still, so we watch for it. Runs on server AND clients (simulated).
simulated event Tick(float DeltaTime)
{
	Super.Tick(DeltaTime);
	if ( Team != AppliedTeam )
		ApplyTeam();
}

simulated function ApplyTeam()
{
	local FlagBase FB;
	local int T;

	AppliedTeam = Team;
	T = Min(Team, 3);

	// Team colour on the baubles
	if ( TeamBauble[T] != None )
		MultiSkins[1] = TeamBauble[T];

	// Team light (this is also what the flag carrier glows with)
	LightHue = TeamHue[T];

	// Give this team's flag base the same tree
	if ( Mesh != None )
	{
		foreach AllActors(class'FlagBase', FB)
			if ( FB.Team == Team )
			{
				FB.DrawType = DT_Mesh;
				FB.Mesh = Mesh;
				FB.bUnlit = False;
				if ( TeamBauble[T] != None )
					FB.MultiSkins[1] = TeamBauble[T];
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
		DrawScale = 0.4;
	}

	function EndState()
	{
		bHeld = false;
		DrawScale = 0.6;
	}
}

defaultproperties
{
	Mesh=LodMesh'TreeNew'
	CollisionHeight=48.000000
	DrawScale =1.2;
	bUnlit=False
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
