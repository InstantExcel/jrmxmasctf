//=============================================================================
// TreeSpiralFx - Spawned when a tree (CTF Flag or DOM ControlPoint) is captured.
// Inherits team texture set and LightHue from the captured tree.
//=============================================================================
class TreeSpiralFx extends Actor;

var int TeamSkinIdx;
var int AppliedSkinIdx;
var byte TeamHue[5];
var Texture TeamSkin[5];
var float OrbitRadius;
var float RiseSpeed;
var float SpinRate;
var vector BaseLoc;
var float Angle;

replication
{
	reliable if ( Role == ROLE_Authority )
		TeamSkinIdx, BaseLoc;
}

function Setup(Actor TreeActor, int SkinIdx)
{
	TeamSkinIdx = Clamp(SkinIdx, 0, 4);
	BaseLoc = TreeActor.Location;
	ApplyAppearance(TreeActor, TeamSkinIdx);
}

simulated function ApplyAppearance(Actor TreeActor, int SkinIdx)
{
	LightHue = TeamHue[Clamp(SkinIdx, 0, 4)];
	LightSaturation = 0;
	LightBrightness = 255;
	LightRadius = 6;
	LightType = LT_Steady;
	Texture = TeamSkin[SkinIdx];
}

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	BaseLoc = Location;
	PlayAnim('SpinMeee', 1.0);
}



simulated event Tick(float DeltaTime)
{

	if ( AppliedSkinIdx != TeamSkinIdx )
		ApplyAppearance(None, TeamSkinIdx);

	// 1. Wait for 'SpinMeee' to finish before starting the fade
	if ( !bFadingOut )
	{
		if ( !IsAnimating() || AnimSequence != 'SpinMeee' )
			bFadingOut = True;
	}
	else
	{
		// 2. Fade ScaleGlow smoothly to 0 (over ~0.8 seconds) and destroy
		ScaleGlow -= 1.25 * DeltaTime;
		if ( ScaleGlow <= 0.0 )
		{
			Destroy();
			return;
		}
	}


}

defaultproperties
{
	DrawType=DT_Mesh
	Mesh=Mesh'Spiral'
	Style=STY_Translucent
	bUnlit=True
	bParticles=True
	AmbientGlow=254
	DrawScale=0.25
	LODBias=3.0
	LifeSpan=2.0
	OrbitRadius=36.0
	RiseSpeed=95.0
	SpinRate=9.0
	TeamSkinIdx=4
	AppliedSkinIdx=-1
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
	Physics=PHYS_None
	bCollideActors=False
	bCollideWorld=False
	TeamHue(0)=0
	TeamHue(1)=170
	TeamHue(2)=85
	TeamHue(3)=35
	TeamHue(4)=214

	TeamSkin(0)=Texture'jrmxmasctf.FX.StrPtl00'
	TeamSkin(1)=Texture'jrmxmasctf.FX.StrPtl01'
	TeamSkin(2)=Texture'jrmxmasctf.FX.StrPtl02'
	TeamSkin(3)=Texture'jrmxmasctf.FX.StrPtl03'
	TeamSkin(4)=Texture'jrmxmasctf.FX.StrPtl04'
}