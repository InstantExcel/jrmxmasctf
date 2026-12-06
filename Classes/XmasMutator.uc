//=============================================================================
// XmasMutator.uc - Christmas re-skin for CTF / Domination / health pickups.
// Rather than REPLACING actors (which can break CTFGame's flag logic), it
// swaps Mesh / Skin / Sounds on the existing actors as they appear.
// Any property left as None is simply not touched.
//=============================================================================
class XmasMutator extends Mutator;

// =============================================================================
// ASSET IMPORTS (moved here from XmasAssets.uc so they always run before the
// defaultproperties below reference them). DELETE XmasAssets.uc.
// Each mesh needs BOTH Models\<name>_a.3d and Models\<name>_d.3d.
// =============================================================================

// ---- Christmas tree (DOM control point + placeholder flag/flagbase) ----
#exec MESH IMPORT MESH=Tree ANIVFILE=Models\xmastree_a.3d DATAFILE=Models\xmastree_d.3d X=0 Y=0 Z=0 MLOD=0
#exec MESH ORIGIN MESH=Tree X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=Tree SEQ=ALL   STARTFRAME=0 NUMFRAMES=1 RATE=24
#exec MESH SEQUENCE MESH=Tree SEQ=Still STARTFRAME=0 NUMFRAMES=1 RATE=24
#exec MESHMAP NEW   MESHMAP=Tree MESH=Tree
#exec MESHMAP SCALE MESHMAP=Tree X=0.1 Y=0.1 Z=0.2

// ---- Health pack (multi present) ----
#exec MESH IMPORT MESH=PresentBig ANIVFILE=Models\xmaspressiesmall_a.3d DATAFILE=Models\xmaspressiesmall_d.3d X=0 Y=0 Z=0 MLOD=0
#exec MESH ORIGIN MESH=PresentBig X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=PresentBig SEQ=ALL   STARTFRAME=0 NUMFRAMES=1 RATE=24
#exec MESH SEQUENCE MESH=PresentBig SEQ=Still STARTFRAME=0 NUMFRAMES=1 RATE=24
#exec MESHMAP NEW   MESHMAP=PresentBig MESH=PresentBig
#exec MESHMAP SCALE MESHMAP=PresentBig X=0.1 Y=0.1 Z=0.2

// ---- Medbox (single present) ----
#exec MESH IMPORT MESH=PresentSmall ANIVFILE=Models\xmaspressiebig_a.3d DATAFILE=Models\xmaspressiebig_d.3d X=0 Y=0 Z=0 MLOD=0
#exec MESH ORIGIN MESH=PresentSmall X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=PresentSmall SEQ=ALL   STARTFRAME=0 NUMFRAMES=1 RATE=24
#exec MESH SEQUENCE MESH=PresentSmall SEQ=Still STARTFRAME=0 NUMFRAMES=1 RATE=24
#exec MESHMAP NEW   MESHMAP=PresentSmall MESH=PresentSmall
#exec MESHMAP SCALE MESHMAP=PresentSmall X=0.1 Y=0.1 Z=0.2

// ---- Health vial (candy cane) ----
#exec MESH IMPORT MESH=Cane ANIVFILE=Models\candycane_a.3d DATAFILE=Models\candycane_d.3d X=0 Y=0 Z=0 MLOD=0
#exec MESH ORIGIN MESH=Cane X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0
#exec MESH SEQUENCE MESH=Cane SEQ=ALL   STARTFRAME=0 NUMFRAMES=1 RATE=24
#exec MESH SEQUENCE MESH=Cane SEQ=Still STARTFRAME=0 NUMFRAMES=1 RATE=24
#exec MESHMAP NEW   MESHMAP=Cane MESH=Cane
#exec MESHMAP SCALE MESHMAP=Cane X=0.1 Y=0.1 Z=0.2

// ---- Texture: must be 8-bit paletted (.pcx) ----
#exec TEXTURE IMPORT NAME=GenericTree FILE=Textures\GenericTree.pcx GROUP=Skins
#exec MESHMAP SETTEXTURE MESHMAP=Tree         NUM=0 TEXTURE=GenericTree
#exec MESHMAP SETTEXTURE MESHMAP=Cane         NUM=0 TEXTURE=GenericTree
#exec MESHMAP SETTEXTURE MESHMAP=PresentBig   NUM=0 TEXTURE=GenericTree
#exec MESHMAP SETTEXTURE MESHMAP=PresentSmall NUM=0 TEXTURE=GenericTree

// ---- Sounds ----
#exec AUDIO IMPORT FILE=Sounds\CapSoundBells01.wav NAME=CapSoundBells01 GROUP=CTF
#exec AUDIO IMPORT FILE=Sounds\CapSoundBells02.wav NAME=CapSoundBells02 GROUP=CTF
#exec AUDIO IMPORT FILE=Sounds\jrmctrltake01.wav   NAME=jrmctrltake01   GROUP=DOM
#exec AUDIO IMPORT FILE=Sounds\HealthGrab01.wav    NAME=HealthGrab01    GROUP=Health
#exec AUDIO IMPORT FILE=Sounds\HealthGrab02.wav    NAME=HealthGrab02    GROUP=Health
#exec AUDIO IMPORT FILE=Sounds\HealthGrab03.wav    NAME=HealthGrab03    GROUP=Health


// ---- Meshes ----
var Mesh FlagMesh, FlagBaseMesh, TreeMesh, VialMesh, MedBoxMesh, HealthPackMesh;
var float FlagScale, FlagBaseScale, TreeScale, VialScale, MedBoxScale, HealthPackScale;

// ---- Tree team skins: 0=red 1=blue 2=green 3=gold 255/none=neutral ----
var Texture TreeSkins[4];
var Texture TreeNeutralSkin;

// ---- Sounds ----
var Sound CaptureSound, AlarmSound, ReturnSound, TreeCaptureSound;
var Sound VialSound, MedBoxSound, HealthPackSound;

// ---- CTFMessage switch numbers (VERIFY against Botpack\Classes\CTFMessage.uc) ----
var int SwCapture, SwReturn, SwDrop, SwTaken;

function PostBeginPlay()
{
	Super.PostBeginPlay();
	Level.Game.RegisterMessageMutator(Self);
	SetTimer(0.5, True);
	Log("XmasMutator active. TreeMesh="$TreeMesh$" CaneMesh="$VialMesh$" TreeSkin="$TreeNeutralSkin);
}

// Called for every actor spawned/loaded. We modify in place and keep it.
function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
	if (Other.IsA('CTFFlag'))
		Restyle(Other, FlagMesh, FlagScale);
	else if (Other.IsA('FlagBase'))
		Restyle(Other, FlagBaseMesh, FlagBaseScale);
	else if (Other.IsA('ControlPoint'))
		Restyle(Other, TreeMesh, TreeScale);
	else if (Other.IsA('HealthVial'))
		RestylePickup(Pickup(Other), VialMesh, VialScale, VialSound);
	else if (Other.IsA('MedBox'))
		RestylePickup(Pickup(Other), MedBoxMesh, MedBoxScale, MedBoxSound);
	else if (Other.IsA('HealthPack'))
		RestylePickup(Pickup(Other), HealthPackMesh, HealthPackScale, HealthPackSound);

	return true;
}

function Restyle(Actor A, Mesh M, float Scale)
{
	if (M == None) return;
	Log("XmasMutator: restyling "$A);
	A.DrawType = DT_Mesh;
	A.Mesh = M;
	if (Scale > 0) A.DrawScale = Scale;
}

function RestylePickup(Pickup P, Mesh M, float Scale, Sound S)
{
	if (P == None) return;
	if (M != None)
	{
		P.Mesh = M;
		P.PickupViewMesh = M;
		if (Scale > 0) P.DrawScale = Scale;
	}
	if (S != None)
		P.PickupSound = S;
}

// Team-skin the trees whenever ownership changes.
function Timer()
{
	local ControlPoint CP;
	local int T;

	if (TreeMesh == None) return;

	foreach AllActors(class'ControlPoint', CP)
	{
		T = 255;
		// VERIFY: check ControlPoint.uc for the exact "who owns me" variable.
		if (CP.Controller != None && CP.Controller.PlayerReplicationInfo != None)
			T = CP.Controller.PlayerReplicationInfo.Team;

		if (T < 4 && TreeSkins[T] != None)
			CP.Skin = TreeSkins[T];
		else if (TreeNeutralSkin != None)
			CP.Skin = TreeNeutralSkin;
	}
}

// Play custom sounds when CTF / Domination messages go out (per receiver).
function bool MutatorBroadcastLocalizedMessage(Actor Sender, Pawn Receiver,
	out class<LocalMessage> Message, out optional int Switch,
	out optional PlayerReplicationInfo RelatedPRI_1,
	out optional PlayerReplicationInfo RelatedPRI_2,
	out optional Object OptionalObject)
{
	local PlayerPawn PP;

	PP = PlayerPawn(Receiver);
	if (PP != None && ClassIsChildOf(Message, class'CTFMessage'))
	{
		if (Switch == SwCapture && CaptureSound != None)
			PP.ClientPlaySound(CaptureSound, True);
		else if (Switch == SwReturn && ReturnSound != None)
			PP.ClientPlaySound(ReturnSound, True);
		else if ((Switch == SwDrop || Switch == SwTaken) && AlarmSound != None)
			PP.ClientPlaySound(AlarmSound, True);
	}

	if (NextMessageMutator != None)
		return NextMessageMutator.MutatorBroadcastLocalizedMessage(Sender, Receiver, Message, Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);
	return True;
}

defaultproperties
{
	// Uncomment once the assets exist (and the #exec lines in XmasAssets.uc):
	FlagMesh=LodMesh'jrmxmasctf.Tree'
	FlagBaseMesh=LodMesh'jrmxmasctf.Tree'
	TreeMesh=LodMesh'jrmxmasctf.Tree'
	VialMesh=LodMesh'jrmxmasctf.Cane'
	MedBoxMesh=LodMesh'jrmxmasctf.PresentSmall'
	HealthPackMesh=LodMesh'jrmxmasctf.PresentBig'
	TreeNeutralSkin=Texture'jrmxmasctf.Skins.GenericTree'
	TreeSkins(0)=Texture'jrmxmasctf.Skins.GenericTree'
	TreeSkins(1)=Texture'jrmxmasctf.Skins.GenericTree'
	TreeSkins(2)=Texture'jrmxmasctf.Skins.GenericTree'
	TreeSkins(3)=Texture'jrmxmasctf.Skins.GenericTree'
	CaptureSound=Sound'jrmxmasctf.CTF.CapSoundBells01'
	ReturnSound=Sound'jrmxmasctf.CTF.CapSoundBells02'
	//AlarmSound=Sound'jrmxmasctf.CTF.FlagAlarm'
	TreeCaptureSound=Sound'jrmxmasctf.DOM.jrmctrltake01'
	VialSound=Sound'jrmxmasctf.Health.HealthGrab01'
	MedBoxSound=Sound'jrmxmasctf.Health.HealthGrab02'
	HealthPackSound=Sound'jrmxmasctf.Health.HealthGrab03'

	FlagScale=1.0
	FlagBaseScale=1.0
	TreeScale=1.0
	VialScale=1.0
	MedBoxScale=1.0
	HealthPackScale=1.0
	SwCapture=0
	SwReturn=1
	SwDrop=2
	SwTaken=4
}
