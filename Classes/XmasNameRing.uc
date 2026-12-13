//=============================================================================
// XmasNameRing - 3D ring mesh around the endgame statue displaying the
// winning player's name on a team-palette ScriptedTexture, yaw-locked to face
// the camera.
//=============================================================================
class XmasNameRing extends Actor;

var string WinnerName;
var int TeamIdx;
var ScriptedTexture TeamRingTex[2];
var ScriptedTexture ActiveRingTex;
var Font BigNameFont;
var int LastBoundTeam;

replication
{
	reliable if ( Role == ROLE_Authority )
		WinnerName, TeamIdx;
}

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	LastBoundTeam = -1;

	BigNameFont = Font(DynamicLoadObject("LadderFonts.UTLadder30", class'Font', True));
	if ( BigNameFont == None )
		BigNameFont = Font'Engine.LargeFont';

	// Load RingTex00 (Red, Team 0) and RingTex01 (Blue, Team 1) embedded in jrmxmasctf.u
	TeamRingTex[0] = LoadEmbeddedST("RingTex00");
	TeamRingTex[1] = LoadEmbeddedST("RingTex01");

	BindTeamTexture();
}

simulated function ScriptedTexture LoadEmbeddedST(string TexName)
{
	local ScriptedTexture ST;

	ST = ScriptedTexture(DynamicLoadObject("jrmxmasctf.Skins." $ TexName, class'ScriptedTexture', True));
	if ( ST == None )
		ST = ScriptedTexture(DynamicLoadObject("jrmxmasctf." $ TexName, class'ScriptedTexture', True));
	return ST;
}

simulated function BindTeamTexture()
{
	local int Idx;
	local ScriptedTexture NewST;

	Idx = Clamp(TeamIdx, 0, 1);
	if ( Idx == LastBoundTeam && ActiveRingTex != None )
		return;

	NewST = TeamRingTex[Idx];
	if ( NewST != None )
	{
		if ( ActiveRingTex != None && ActiveRingTex.NotifyActor == Self )
			ActiveRingTex.NotifyActor = None;

		ActiveRingTex = NewST;
		MultiSkins[0] = ActiveRingTex;
		ActiveRingTex.NotifyActor = Self;
		LastBoundTeam = Idx;
	}
}

simulated function Destroyed()
{
	if ( ActiveRingTex != None && ActiveRingTex.NotifyActor == Self )
		ActiveRingTex.NotifyActor = None;

	Super.Destroyed();
}

simulated event RenderTexture(ScriptedTexture Tex)
{
	local Font UseFont;
	local float XL, YL, XPos, YPos;

	if ( WinnerName == "" )
		return;

	UseFont = BigNameFont;
	if ( UseFont == None )
		UseFont = Font'Engine.LargeFont';

	// SourceTexture (ringbg00 or ringbg01) fills the background automatically;
	// DrawText renders crisp white text using each ScriptedTexture's native team palette.
	Tex.TextSize(WinnerName, XL, YL, UseFont);
	XPos = FMax(4.0, (Tex.USize - XL) * 0.5);
	YPos = FMax(0.0, (Tex.VSize - YL) * 0.5);

	Tex.DrawText(XPos, YPos, WinnerName, UseFont);
}

simulated event Tick(float DeltaTime)
{
	local PlayerPawn LocalPP;
	local vector CamLoc;
	local rotator CamRot, FaceRot;

	BindTeamTexture();

	// Rotate Yaw-only toward the local player's camera
	foreach AllActors(class'PlayerPawn', LocalPP)
	{
		if ( Viewport(LocalPP.Player) != None )
		{
			LocalPP.PlayerCalcView(LocalPP.ViewTarget, CamLoc, CamRot);
			FaceRot = rotator(CamLoc - Location);
			FaceRot.Pitch = 0;
			FaceRot.Roll  = 0;
			// If the name faces away from the camera, uncomment the next line:
			// FaceRot.Yaw += 32768;
			SetRotation(FaceRot);
			break;
		}
	}
}

defaultproperties
{
	DrawType=DT_Mesh
	Mesh=Mesh'jrmxmasctf.WinWreath'
	Style=STY_Normal
	bUnlit=True
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
	Physics=PHYS_None
	bCollideActors=False
	bCollideWorld=False
}