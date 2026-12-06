//=============================================================================
// XmasMutator - Christmas CTF / Domination / health pickups.
//  * CTF: flags become trees via XmasFlagCatcher (SpawnNotify).
//  * DOM: ControlPoints get the tree mesh + team skins.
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

// ---- Meshes (loaded at runtime in LoadAssets) ----
var Mesh TreeMesh, VialMesh, MedBoxMesh, HealthPackMesh;
var float TreeScale, VialScale, MedBoxScale, HealthPackScale;

// ---- Tree skins for DOM control points: 0=red 1=blue 2=green 3=gold ----
var Texture TreeSkins[4];
var Texture TreeNeutralSkin;
var Texture TreeBodyTex;      // slot 0 (tree + star)

// ---- Sounds ----
var Sound CaptureSoundRed, CaptureSoundBlue, AlarmSound, ReturnSound, TreeCaptureSound;
var Sound VialSound, MedBoxSound, HealthPackSound;

// ---- CTFMessage switch numbers (VERIFY against Botpack\Classes\CTFMessage.uc) ----
var int SwCapture, SwReturn, SwDrop, SwTaken;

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

	TreeBodyTex     = LoadTex("jrmxmasctf.Skins.Lospec500");
	TreeNeutralSkin = LoadTex("jrmxmasctf.Skins.benvmap00");
	TreeSkins[0]    = LoadTex("jrmxmasctf.Skins.benvmap00");   // -> TreeRed 
	TreeSkins[1]    = LoadTex("jrmxmasctf.Skins.benvmap01");   // -> TreeBlue 
	TreeSkins[2]    = LoadTex("jrmxmasctf.Skins.benvmap02");   // -> TreeGreen 
	TreeSkins[3]    = LoadTex("jrmxmasctf.Skins.benvmap03");   // -> Yellow 

	CaptureSoundRed  = LoadSnd("jrmxmasctf.CTF.CapSoundBells01");
	CaptureSoundBlue = LoadSnd("jrmxmasctf.CTF.CapSoundBells02");
	TreeCaptureSound = LoadSnd("jrmxmasctf.DOM.jrmctrltake01");
	VialSound        = LoadSnd("jrmxmasctf.Health.HealthGrab01");
	MedBoxSound      = LoadSnd("jrmxmasctf.Health.HealthGrab02");
	HealthPackSound  = LoadSnd("jrmxmasctf.Health.HealthGrab03");
}
function PostBeginPlay()
{
	local XmasFlagCatcher FC;
	local CTFGame CG;

	Super.PostBeginPlay();
	Level.Game.RegisterMessageMutator(Self);
	LoadAssets();

	if ( Level.Game.IsA('CTFGame') )
{
	CG = CTFGame(Level.Game);
	if ( CaptureSoundRed  != None ) CG.CaptureSound[0] = CaptureSoundRed;
	if ( CaptureSoundBlue != None ) CG.CaptureSound[1] = CaptureSoundBlue;
	if ( ReturnSound      != None ) CG.ReturnSound     = ReturnSound;
	FC = Spawn(class'XmasFlagCatcher');
	if ( FC == None )
		Log("XmasMutator: could not spawn XmasFlagCatcher");
}


	Log("XmasMutator active. TreeMesh="$TreeMesh$" CaneMesh="$VialMesh);

	SetTimer(0.5, True);
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
	if ( Other.IsA('ControlPoint') )
		Restyle(Other, TreeMesh, TreeScale);
	else if ( Other.IsA('HealthVial') )
		RestylePickup(Pickup(Other), VialMesh, VialScale, VialSound);
	else if ( Other.IsA('MedBox') )
		RestylePickup(Pickup(Other), MedBoxMesh, MedBoxScale, MedBoxSound);
	else if ( Other.IsA('HealthPack') )
		RestylePickup(Pickup(Other), HealthPackMesh, HealthPackScale, HealthPackSound);

	return true;
}

function Restyle(Actor A, Mesh M, float Scale)
{
	if ( M == None ) return;
	A.DrawType = DT_Mesh;
	A.Mesh = M;
	//if ( Scale > 0 ) A.DrawScale = Scale;
}

function RestylePickup(Pickup P, Mesh M, float Scale, Sound S)
{
	if ( P == None ) return;
	if ( M != None )
	{
		P.Mesh = M;
		P.PickupViewMesh = M;
		if ( Scale > 0 ) P.DrawScale = Scale;
	}
	if ( S != None )
		P.PickupSound = S;
}

// Team-skin the DOM trees whenever ownership changes.
function Timer()
{
	local ControlPoint CP;
	local int T;

	if ( TreeMesh == None ) return;

	foreach AllActors(class'ControlPoint', CP)
	{
		T = 255;
		// VERIFY: check ControlPoint.uc for the exact "who owns me" variable.
		if ( CP.Controller != None && CP.Controller.PlayerReplicationInfo != None )
			T = CP.Controller.PlayerReplicationInfo.Team;

		// Skin would override the whole mesh - keep it empty, force slot 0, team-colour slot 1
		CP.Skin = None;
		CP.MultiSkins[0] = TreeBodyTex;
		if ( T < 4 && TreeSkins[T] != None )
			CP.MultiSkins[1] = TreeSkins[T];
		else
			CP.MultiSkins[1] = TreeNeutralSkin;

		if ( CP.AnimSequence != 'Wind' )
			CP.LoopAnim('Wind', 1.0);
	}
}

defaultproperties
{
	CaptureSoundRed=Sound'jrmxmasctf.CTF.CapSoundBells01'
	CaptureSoundBlue=Sound'jrmxmasctf.CTF.CapSoundBells02'
	TreeCaptureSound=Sound'jrmxmasctf.DOM.jrmctrltake01'
	VialSound=Sound'jrmxmasctf.Health.HealthGrab01'
	MedBoxSound=Sound'jrmxmasctf.Health.HealthGrab02'
	HealthPackSound=Sound'jrmxmasctf.Health.HealthGrab03'

	TreeScale=1.0
	VialScale=1.0
	MedBoxScale=1.0
	HealthPackScale=1.0
	SwCapture=0
	SwReturn=1
	SwDrop=2
	SwTaken=4
}
