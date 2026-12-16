//=============================================================================
// XmasDomMutator - Replaces Domination ControlPoints with festive trees,
// sheds old-team baubles on capture, and plays team-specific capture bells.
//=============================================================================
class XmasDomMutator extends Mutator;

var Texture BodyTex;
var Texture NeutralBodyTex;
var Texture BaubleL[5];
var Sound CapSounds[6];
var byte TeamHue[4];

var ControlPoint TrackedCP[32];
var vector InitialLoc[32]; // : FIx the tree jumping about 'cos of haxx0r in DOM code...  :: 
var float InitialScale[32];
var int LastTeam[32];
var int NumCPs;
var bool bInitialized;


function PostBeginPlay()
{
	local int i;

	Super.PostBeginPlay();

	if ( !bInitialized )
	{
		bInitialized = True;
		for ( i = 0; i < 32; i++ )
			LastTeam[i] = -1;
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

function int GetCPSlot(ControlPoint CP)
{
	local int i;

	for ( i = 0; i < NumCPs; i++ )
		if ( TrackedCP[i] == CP )
			return i;

	if ( NumCPs < 32 )
	{
		TrackedCP[NumCPs] = CP;
		LastTeam[NumCPs] = -1;
		InitialLoc[NumCPs] = CP.Location;
		InitialScale[NumCPs]= CP.DrawScale;
		NumCPs++;
		return NumCPs - 1;
	}
	return -1;
}

function int GetControlPointTeam(ControlPoint CP)
{
	local int T;

	if ( CP.ControllingTeam == None )
		return -1;

	T = CP.ControllingTeam.TeamIndex;
	if ( T < 0 || T > 3 )
		return -1;

	return T;
}

function SpawnCaptureBaubles(ControlPoint CP, int OldTeamIdx)
{
	local int Count, i;
	local xmas_bauble_dom B;
	local rotator R;
	local vector Loc, Vel;

	Count = 3 + Rand(6);

	for ( i = 0; i < Count; i++ )
	{
		R.Yaw = Rand(65536);
		Loc = CP.Location + vect(0.0, 0.0, 48.0) + vector(R) * 14.0;
		Vel = vector(R) * (100.0 + FRand() * 160.0);
		Vel.Z = 140.0 + FRand() * 140.0;

		B = Spawn(class'xmas_bauble_dom', CP.Controller,, Loc, R);
		if ( B != None )
			B.Setup(OldTeamIdx, CP.Controller, Vel);
	}
}

function PlayTeamCaptureSound(ControlPoint CP, int NewTeamIdx)
{
	local Pawn P;
	local Sound S;
	local float Pitch;

	if ( NewTeamIdx < 0 || NewTeamIdx > 3 )
		return;

	S = CapSounds[4];
	if ( S == None )
		return;

	switch ( NewTeamIdx )
	{
		case 0: Pitch = 1.0;      break; // Root
		case 1: Pitch = 1.122462; break; // Major 2nd (+2 semitones)
		case 2: Pitch = 1.259921; break; // Major 3rd (+4 semitones)
		case 3: Pitch = 1.498307; break; // Perfect 5th (+7 semitones)
	}

	for ( P = Level.PawnList; P != None; P = P.NextPawn )
	{
		if ( P.IsA('PlayerPawn') )
			P.PlaySound(S, SLOT_None, 5.0, True, 1900.0, Pitch);
	}
}

function Timer()
{
	local ControlPoint CP;
	local int Slot, CurTeam, OldTeam, SkinIdx;

	foreach AllActors(class'ControlPoint', CP)
	{
		Slot = GetCPSlot(CP);
		CurTeam = GetControlPointTeam(CP);

		// Detect team ownership change
		if ( Slot != -1 && CurTeam != LastTeam[Slot] )
		{
			
			CP.SetLocation(InitialLoc[Slot]);
			CP.DrawScale=InitialScale[Slot];
			OldTeam = LastTeam[Slot];
			LastTeam[Slot] = CurTeam;

			if ( OldTeam >= 0 && OldTeam <= 3 )
				SpawnCaptureBaubles(CP, OldTeam);

		// :caP
		if ( CurTeam >= 0 && CurTeam <= 3 )
			{
				PlayTeamCaptureSound(CP, CurTeam);
				SpawnTreeSpiralFx(CP, CurTeam);
			}
		}

		if ( CP.Mesh != Mesh'LoooongTreee' )
		{
			CP.DrawType = DT_Mesh;
			CP.Mesh = Mesh'LoooongTreee';

			if ( CP.AnimSequence != 'Wind' )
				CP.LoopAnim('Wind', 0.2);

		}

		CP.Style = STY_Normal;
		CP.Skin = None;

		// Swap body texture & bauble texture depending on whether a team owns the point
		if ( CurTeam >= 0 && CurTeam <= 3 )
		{
			SkinIdx = CurTeam;
			CP.MultiSkins[0] = BodyTex;
			CP.LightHue = TeamHue[SkinIdx];
			CP.Style = STY_Normal;
		}
		else
		{
			
			SkinIdx = 4;
			CP.MultiSkins[0] = NeutralBodyTex;
			CP.LightSaturation = 255;
			CP.Style =STY_Translucent;
		}

		CP.MultiSkins[1] = BaubleL[SkinIdx];
		CP.DrawScale = 1.0;
		CP.LODBias = 3.0;
		CP.bUnlit = False;
		CP.bMeshEnviroMap = False;
		CP.PrePivot = vect(0.0, 0.0, 0.0);

		// :: STAR FX :: 
		MaybeSpawnProximityStars(CP, SkinIdx);

	}
}

function SpawnTreeSpiralFx(Actor TreeActor, int SkinIdx)
{
	local TreeSpiralFx Fx;

	if ( TreeActor == None )
		return;

	Fx = Spawn(class'TreeSpiralFx',,, TreeActor.Location + vect(0.0, 0.0, 16.0));
	if ( Fx != None )
		Fx.Setup(TreeActor, SkinIdx);
}

function MaybeSpawnProximityStars(Actor TreeActor, int SkinIdx)
{
	local Pawn P;
	local SmallStarFx Star;
	local rotator R;
	local vector SpawnLoc;
	local bool bPlayerNear;

	if ( TreeActor == None || TreeActor.bHidden )
		return;

	// Check if any living player is within 180 UU of this tree
	foreach TreeActor.RadiusActors(class'Pawn', P, 180.0)
	{
		if ( P.bIsPlayer && P.Health > 0 && !P.bHidden )
		{
			bPlayerNear = True;
			break;
		}
	}

	// ~25% chance per 0.1s Timer tick (~2.5 stars/sec while a player stands nearby)
	if ( bPlayerNear && FRand() < 0.25 )
	{
		R.Yaw = Rand(65536);
		SpawnLoc = TreeActor.Location + vector(R) * (16.0 + FRand() * 34.0);
		SpawnLoc.Z += -20.0 + FRand() * 90.0;

		Star = Spawn(class'SmallStarFx',,, SpawnLoc, R);
		if ( Star != None )
			Star.Setup(TreeActor, SkinIdx);
	}
}

defaultproperties
{
	BodyTex=Texture'jrmxmasctf.Skins.supernewtree'
	NeutralBodyTex=Texture'jrmxmasctf.Skins.supernewtreegrey'
	TeamHue(0)=0
	TeamHue(1)=170
	TeamHue(2)=85
	TeamHue(3)=35
	BaubleL(0)=Texture'jrmxmasctf.Skins.borball00'
	BaubleL(1)=Texture'jrmxmasctf.Skins.borball01'
	BaubleL(2)=Texture'jrmxmasctf.Skins.borball02'
	BaubleL(3)=Texture'jrmxmasctf.Skins.borball03'
	BaubleL(4)=Texture'jrmxmasctf.Skins.borball04'
	CapSounds(0)=Sound'jrmxmasctf.DOM.ctrlpnt00'
	CapSounds(1)=Sound'jrmxmasctf.DOM.ctrlpnt01'
	CapSounds(2)=Sound'jrmxmasctf.DOM.ctrlpnt02'
	CapSounds(3)=Sound'jrmxmasctf.DOM.ctrlpnt03'
	CapSounds(4)=Sound'jrmxmasctf.DOM.ctrlpnt04'
	CapSounds(5)=Sound'jrmxmasctf.DOM.ctrlpnt05'
}