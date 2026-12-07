//=============================================================================
// XmasCTF - cosmetic Christmas dressing for CTF. Nothing is replaced: the stock
// flags and flag bases are only repainted, so other mods keep working.
//   * Tree mesh + team textures on both flags and both bases
//   * Team colour glow on the flags
//   * (the new capture sounds are set up by XmasMutator)
// This is a ReplicationInfo, so its Tick also runs on every client.
// ALL mesh + texture imports for the package live in this file.
//=============================================================================
class XmasCTF extends ReplicationInfo;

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

var Texture BodyTex;          // MultiSkins[0] : LoSpec500 (tree + star)
var Texture BaubleL[4];       // the actor's Texture : env-mapped baubles, per team
var Texture BaubleD[4];       // MultiSkins[2]      : dark baubles, per team
var byte    TeamHue[4];       // glow colour per team (UT hue: 0 red, 85 green, 170 blue)

var float   HeldRealScale;    // the engine draws the carried flag itself, trailing behind the
                              // player; shrink that copy to this (practically invisible)
var float   CarriedScale;     // size of the tree we draw on the carrier instead
var vector  CarriedOffset;    // carrier's hitbox centre -> tree pivot

var Mesh    TreeMesh;
var CTFFlag Flags[4];
var FlagBase Bases[4];
var XmasCarriedTree Carried[4];
var float   ScanTimer;
var int     LastF, LastB;
var bool    bMeshWarned;

simulated event Tick(float DeltaTime)
{
	local int i;

	if ( TreeMesh == None )
	{
		TreeMesh = Mesh(DynamicLoadObject("jrmxmasctf.TreeNew", class'Mesh', true));
		if ( TreeMesh == None )
		{
			if ( !bMeshWarned )
			{
				bMeshWarned = true;
				Log("XmasCTF: tree mesh jrmxmasctf.TreeNew not found - not touching anything");
			}
			return;                          // never touch an actor without a mesh to give it
		}
	}

	ScanTimer -= DeltaTime;
	if ( ScanTimer <= 0 )
	{
		ScanTimer = 1.0;
		Scan();
	}

	for ( i = 0; i < 4; i++ )
	{
		if ( Flags[i] != None )
			DressFlag(Flags[i]);
		if ( Bases[i] != None )
			DressBase(Bases[i]);
	}
}

simulated function Scan()
{
	local CTFFlag F;
	local FlagBase B;
	local int nF, nB;

	for ( nF = 0; nF < 4; nF++ ) Flags[nF] = None;
	for ( nB = 0; nB < 4; nB++ ) Bases[nB] = None;
	nF = 0;
	nB = 0;

	foreach AllActors(class'CTFFlag', F)
		if ( nF < 4 )
			Flags[nF++] = F;
	foreach AllActors(class'FlagBase', B)
		if ( nB < 4 )
			Bases[nB++] = B;

	if ( nF != LastF || nB != LastB )
	{
		LastF = nF;
		LastB = nB;
		Log("XmasCTF: dressing "$nF$" flag(s) and "$nB$" base(s) (net mode "$Level.NetMode$")");
	}
}

// Textures / lighting common to flags and bases
simulated function Dress(Actor A, int T)
{
	A.Mesh = TreeMesh;
	A.DrawType = DT_Mesh;
	A.Skin = None;                       // a Skin would repaint every slot
	A.MultiSkins[0] = BodyTex;
	A.MultiSkins[1] = None;              // env-mapped polys use the actor's Texture instead
	A.Texture = BaubleL[T];
	A.MultiSkins[2] = BaubleD[T];
	A.bUnlit = False;
	A.bMeshEnviroMap = False;
	A.LODBias = 3.0;
	A.PrePivot = vect(0,0,0);
	if ( A.AnimSequence != 'Wind' )
		A.LoopAnim('Wind', 1.0);
}

simulated function DressBase(FlagBase B)
{
	Dress(B, Min(B.Team, 3));
	B.DrawScale = 1.0;
}

simulated function DressFlag(CTFFlag F)
{
	local int T;
	local rotator R;

	T = Min(F.Team, 3);
	Dress(F, T);
	F.LightHue = TeamHue[T];

	if ( F.bHeld )
	{
		F.DrawScale = HeldRealScale;
		KeepCarriedTree(F);
	}
	else
	{
		F.DrawScale = 1.0;
		if ( !F.bHome )                   // dropped: stay upright, no tumbling
		{
			F.RotationRate = rot(0, 0, 0);
			R = F.Rotation;
			R.Pitch = 0;
			R.Roll = 0;
			F.SetRotation(R);
		}
	}
}

// One local-only tree following whoever carries this flag.
simulated function KeepCarriedTree(CTFFlag F)
{
	local int i, Free;
	local Pawn H;
	local PlayerReplicationInfo PRI;

	if ( Level.NetMode == NM_DedicatedServer )
		return;

	Free = -1;
	for ( i = 0; i < 4; i++ )
	{
		if ( Carried[i] != None && Carried[i].bDeleteMe )
			Carried[i] = None;
		if ( Carried[i] != None && Carried[i].Flag == F )
			return;                        // already has one
		if ( Carried[i] == None && Free < 0 )
			Free = i;
	}
	if ( Free < 0 )
		return;

	// The holder isn't replicated, but PRI.HasFlag is.
	if ( Role == ROLE_Authority )
		H = F.Holder;
	else
	{
		foreach AllActors(class'PlayerReplicationInfo', PRI)
			if ( PRI.HasFlag == F )
			{
				H = Pawn(PRI.Owner);
				break;
			}
	}
	if ( H == None )
		return;

	Carried[Free] = Spawn(class'XmasCarriedTree', H,, H.Location);
	if ( Carried[Free] != None )
		Carried[Free].Setup(F, H, TreeMesh, CarriedScale, CarriedOffset);
}

defaultproperties
{
	BodyTex=Texture'jrmxmasctf.Skins.Lospec500'

	BaubleL(0)=Texture'jrmxmasctf.Skins.bbl00'
	BaubleL(1)=Texture'jrmxmasctf.Skins.bbl01'
	BaubleL(2)=Texture'jrmxmasctf.Skins.bbl02'
	BaubleL(3)=Texture'jrmxmasctf.Skins.bbl03'
	BaubleD(0)=Texture'jrmxmasctf.Skins.bbd00'
	BaubleD(1)=Texture'jrmxmasctf.Skins.bbd01'
	BaubleD(2)=Texture'jrmxmasctf.Skins.bbd02'
	BaubleD(3)=Texture'jrmxmasctf.Skins.bbd03'

	TeamHue(0)=0
	TeamHue(1)=170
	TeamHue(2)=85
	TeamHue(3)=35

	HeldRealScale=0.010000
	CarriedScale=0.900000
	CarriedOffset=(X=0.000000,Y=0.000000,Z=48.000000)
}
