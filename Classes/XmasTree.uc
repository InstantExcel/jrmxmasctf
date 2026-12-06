//=============================================================================
// XmasTree - a CTFFlag that looks like a Christmas tree (CTF flag replacement).
// ALL mesh + texture imports for the package live in this file, because the
// other classes depend on it and so it is always compiled first.
//=============================================================================
class XmasTree expands CTFFlag;

// ---- Christmas tree (flag, flag base, DOM control point) ----
#exec MESH IMPORT MESH=XmasTreeM ANIVFILE=Models\xmastree_a.3d DATAFILE=Models\xmastree_d.3d X=0 Y=0 Z=0 MLOD=0
#exec MESH ORIGIN MESH=XmasTreeM X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=XmasTreeM SEQ=All   STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=XmasTreeM SEQ=Still STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=XmasTreeM SEQ=pflag STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW   MESHMAP=XmasTreeM MESH=XmasTreeM
#exec MESHMAP SCALE MESHMAP=XmasTreeM X=0.1 Y=0.1 Z=0.2

// ---- Health pack (multi present) ----
#exec MESH IMPORT MESH=PresentBig ANIVFILE=Models\xmaspressiesmall_a.3d DATAFILE=Models\xmaspressiesmall_d.3d X=0 Y=0 Z=0 MLOD=0
#exec MESH ORIGIN MESH=PresentBig X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=PresentBig SEQ=All   STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=PresentBig SEQ=Still STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW   MESHMAP=PresentBig MESH=PresentBig
#exec MESHMAP SCALE MESHMAP=PresentBig X=0.1 Y=0.1 Z=0.2

// ---- Medbox (single present) ----
#exec MESH IMPORT MESH=PresentSmall ANIVFILE=Models\xmaspressiebig_a.3d DATAFILE=Models\xmaspressiebig_d.3d X=0 Y=0 Z=0 MLOD=0
#exec MESH ORIGIN MESH=PresentSmall X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=PresentSmall SEQ=All   STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=PresentSmall SEQ=Still STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW   MESHMAP=PresentSmall MESH=PresentSmall
#exec MESHMAP SCALE MESHMAP=PresentSmall X=0.1 Y=0.1 Z=0.2

// ---- Health vial (candy cane) ----
#exec MESH IMPORT MESH=Cane ANIVFILE=Models\candycane_a.3d DATAFILE=Models\candycane_d.3d X=0 Y=0 Z=0 MLOD=0
#exec MESH ORIGIN MESH=Cane X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0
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

function PostBeginPlay()
{
	Super(Decoration).PostBeginPlay();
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
	Mesh=LodMesh'XmasTreeM'
	CollisionHeight=48.000000
}
