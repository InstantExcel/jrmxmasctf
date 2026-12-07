//=============================================================================
// XmasMutator - Christmas CTF / Domination / health pickups.
//  * CTF: flags become trees via XmasFlagCatcher (SpawnNotify).
//  * DOM: XmasDomWatcher keeps ControlPoints as team-skinned trees.
//  * Health pickups get present / candy cane meshes and new pickup sounds.
//  * Team capture sounds (Red = Bells01, Blue = Bells02).
// Meshes/textures are imported in XmasTree.uc; sounds are imported here.
//=============================================================================
class XmasMutator extends Mutator;

#exec AUDIO IMPORT FILE=Sounds\CapSoundBells01.wav NAME=CapSoundBells01 GROUP=CTF
#exec AUDIO IMPORT FILE=Sounds\CapSoundBells02.wav NAME=CapSoundBells02 GROUP=CTF
#exec AUDIO IMPORT FILE=Sounds\jrmctrltake01.wav   NAME=jrmctrltake01   GROUP=DOM
#exec AUDIO IMPORT FILE=Sounds\HealthGrab01.wav    NAME=HealthGrab01    GROUP=Health
#exec AUDIO IMPORT FILE=Sounds\HealthGrab02.wav    NAME=HealthGrab02    GROUP=Health
#exec AUDIO IMPORT FILE=Sounds\HealthGrab03.wav    NAME=HealthGrab03    GROUP=Health
#exec AUDIO IMPORT FILE=Sounds\HealthGrab04.wav    NAME=HealthGrab04    GROUP=Health
#exec AUDIO IMPORT FILE=Sounds\HealthGrab05.wav    NAME=HealthGrab05    GROUP=Health

// ---- Meshes (loaded at runtime in LoadAssets) ----
var Mesh TreeMesh, VialMesh, MedBoxMesh, HealthPackMesh;
var float VialScale, MedBoxScale, HealthPackScale;   // DrawScale of the health replacements

// ---- Sounds ----
var Sound CaptureSoundRed, CaptureSoundBlue, AlarmSound, ReturnSound, TreeCaptureSound;
var Sound VialSound, MedBoxSound, HealthPackSound;

// ---- CTFMessage switch numbers (VERIFY against Botpack\Classes\CTFMessage.uc) ----
var int SwCapture, SwReturn, SwDrop, SwTaken;


var bool bIsCTF, bIsDOM;

function Mesh LoadMesh(string N)
{
	local Mesh M;
	M = Mesh(DynamicLoadObject(N, class'Mesh', true));   // true = no error if missing
	if ( M == None ) Log("XmasMutator: FAILED to load mesh "$N);
	return M;
}

function Texture LoadTex(string N)
{
	local Texture T;
	T = Texture(DynamicLoadObject(N, class'Texture', true));
	if ( T == None ) Log("XmasMutator: FAILED to load texture "$N);
	return T;
}

function Sound LoadSnd(string N)
{
	local Sound S;
	S = Sound(DynamicLoadObject(N, class'Sound', true));
	if ( S == None ) Log("XmasMutator: FAILED to load sound "$N);
	return S;
}

function LoadAssets()
{
	TreeMesh        = LoadMesh("jrmxmasctf.TreeNew");
	VialMesh        = LoadMesh("jrmxmasctf.Cane");
	MedBoxMesh      = LoadMesh("jrmxmasctf.PresentSmall");
	HealthPackMesh  = LoadMesh("jrmxmasctf.PresentBig");

	CaptureSoundRed  = LoadSnd("jrmxmasctf.CTF.CapSoundBells01");
	CaptureSoundBlue = LoadSnd("jrmxmasctf.CTF.CapSoundBells02");
	TreeCaptureSound = LoadSnd("jrmxmasctf.DOM.jrmctrltake01");
	VialSound        = LoadSnd("jrmxmasctf.Health.HealthGrab01");
	MedBoxSound      = LoadSnd("jrmxmasctf.Health.HealthGrab02");
	HealthPackSound  = LoadSnd("jrmxmasctf.Health.HealthGrab03");
}

function PreBeginPlay()
{
	Super.PreBeginPlay();
	LoadAssets();
}

function PostBeginPlay()
{
	local CTFGame CG;

	Super.PostBeginPlay();

	if ( Level.Game.IsA('CTFGame') )
	{
		bIsCTF = True;
		CG = CTFGame(Level.Game);
		if ( CaptureSoundRed  != None ) CG.CaptureSound[0] = CaptureSoundRed;
		if ( CaptureSoundBlue != None ) CG.CaptureSound[1] = CaptureSoundBlue;
		if ( ReturnSound      != None ) CG.ReturnSound     = ReturnSound;
	}
	if ( Level.Game.IsA('Domination') )
		bIsDOM = True;

	EnsureHelpers();
	SetTimer(1.0, True);

	// One line per map: if this is missing from the log, the mutator was not loaded for that map.
	Log("XmasMutator active on "$Level.Title$" ("$Level.Game$") CTF="$bIsCTF$" DOM="$bIsDOM$" TreeMesh="$TreeMesh$" CaneMesh="$VialMesh);
}

// Make sure the flag catcher / DOM watcher exist (respawn them if something removed them).
function EnsureHelpers()
{
	local XmasFlagCatcher FC;
	local XmasDomWatcher DW;
	local bool bHave;

	if ( bIsCTF )
	{
		foreach AllActors(class'XmasFlagCatcher', FC)
		{
			bHave = True;
			break;
		}
		if ( !bHave )
		{
			Log("XmasMutator: (re)spawning XmasFlagCatcher");
			if ( Spawn(class'XmasFlagCatcher') == None )
				Log("XmasMutator: could not spawn XmasFlagCatcher");
		}
	}

	bHave = False;
	if ( bIsDOM )
	{
		foreach AllActors(class'XmasDomWatcher', DW)
		{
			bHave = True;
			break;
		}
		if ( !bHave )
		{
			Log("XmasMutator: (re)spawning XmasDomWatcher");
			if ( Spawn(class'XmasDomWatcher') == None )
				Log("XmasMutator: could not spawn XmasDomWatcher");
		}
	}
}

// Stock code resets pickup scale (e.g. when an item respawns), so keep enforcing ours.
function Timer()
{
	local Pickup P;

	EnsureHelpers();

	foreach AllActors(class'Pickup', P)
	{
		if ( P.IsA('HealthVial') )
			FixScale(P, VialScale);
		else if ( P.IsA('MedBox') )
			FixScale(P, MedBoxScale);
		else if ( P.IsA('HealthPack') )
			FixScale(P, HealthPackScale);
	}
}

function FixScale(Pickup P, float S)
{
	if ( S <= 0 )
		return;
	if ( P.DrawScale != S )
		P.DrawScale = S;
	if ( P.PickupViewScale != S )
		P.PickupViewScale = S;
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
	if ( Other.IsA('HealthVial') )
		RestylePickup(Pickup(Other), VialMesh, VialScale, VialSound);
	else if ( Other.IsA('MedBox') )
		RestylePickup(Pickup(Other), MedBoxMesh, MedBoxScale, MedBoxSound);
	else if ( Other.IsA('HealthPack') )
		RestylePickup(Pickup(Other), HealthPackMesh, HealthPackScale, HealthPackSound);

	return true;
}

function RestylePickup(Pickup P, Mesh M, float Scale, Sound S)
{
	if ( P == None ) return;
	if ( M != None )
	{
		P.Mesh = M;
		P.PickupViewMesh = M;
		if ( Scale > 0 )
		{
			P.DrawScale = Scale;
			P.PickupViewScale = Scale;
		}
	}
	if ( S != None )
		P.PickupSound = S;
}

defaultproperties
{
	CaptureSoundRed=Sound'jrmxmasctf.CTF.CapSoundBells01'
	CaptureSoundBlue=Sound'jrmxmasctf.CTF.CapSoundBells02'
	TreeCaptureSound=Sound'jrmxmasctf.DOM.jrmctrltake01'
	VialSound=Sound'jrmxmasctf.Health.HealthGrab04'
	MedBoxSound=Sound'jrmxmasctf.Health.HealthGrab05'
	HealthPackSound=Sound'jrmxmasctf.DOM.jrmctrltake01'

	VialScale=0.5
	MedBoxScale=0.2
	HealthPackScale=0.2
	SwCapture=0
	SwReturn=1
	SwDrop=2
	SwTaken=4
}
