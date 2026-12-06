//=============================================================================
// XmasMutator.uc - Christmas re-skin for CTF / Domination / health pickups.
// Rather than REPLACING actors (which can break CTFGame's flag logic), it
// swaps Mesh / Skin / Sounds on the existing actors as they appear.
// Any property left as None is simply not touched.
//=============================================================================
class XmasMutator extends Mutator;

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
	//FlagMesh=LodMesh'jrmxmasctf.XmasFlag'
	//FlagBaseMesh=LodMesh'jrmxmasctf.XmasFlagBase'
	//TreeMesh=LodMesh'jrmxmasctf.XmasTree'
	//VialMesh=LodMesh'jrmxmasctf.XmasVial'
	//MedBoxMesh=LodMesh'jrmxmasctf.XmasMedBox'
	//HealthPackMesh=LodMesh'jrmxmasctf.XmasHealthPack'
	//TreeNeutralSkin=Texture'jrmxmasctf.Skins.TreeNeutral'
	//TreeSkins(0)=Texture'jrmxmasctf.Skins.TreeRed'
	//TreeSkins(1)=Texture'jrmxmasctf.Skins.TreeBlue'
	//TreeSkins(2)=Texture'jrmxmasctf.Skins.TreeGreen'
	//TreeSkins(3)=Texture'jrmxmasctf.Skins.TreeGold'
	//CaptureSound=Sound'jrmxmasctf.CTF.FlagCapture'
	//AlarmSound=Sound'jrmxmasctf.CTF.FlagAlarm'
	//ReturnSound=Sound'jrmxmasctf.CTF.FlagReturn'
	//TreeCaptureSound=Sound'jrmxmasctf.Dom.TreeCapture'
	//VialSound=Sound'jrmxmasctf.Health.VialPickup'
	//MedBoxSound=Sound'jrmxmasctf.Health.MedBoxPickup'
	//HealthPackSound=Sound'jrmxmasctf.Health.HealthPackPickup'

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
