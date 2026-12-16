//=============================================================================
// StarFx - Randomly spawned around a tree when a player is nearby.
// Inherits team texture set and LightHue from the tree.
//=============================================================================
class SmallStarFx extends Actor;

var int TeamSkinIdx;
var int AppliedSkinIdx;
var byte TeamHue[5];

replication
{
	reliable if ( Role == ROLE_Authority )
		TeamSkinIdx;
}

function Setup(Actor TreeActor, int SkinIdx)
{
	TeamSkinIdx = Clamp(SkinIdx, 0, 4);
	ApplyAppearance(TreeActor, TeamSkinIdx);
}

simulated function ApplyAppearance(Actor TreeActor, int SkinIdx)
{
	local Texture T;

	AppliedSkinIdx = SkinIdx;
	T = class'XmasMutator'.default.BaubleL[Clamp(SkinIdx, 0, 4)];

	if ( TreeActor != None )
	{
		MultiSkins[0] = TreeActor.MultiSkins[0];
		MultiSkins[1] = TreeActor.MultiSkins[1];
	}
	else
	{
		MultiSkins[0] = class'XmasMutator'.default.BodyTex;
		MultiSkins[1] = T;
	}

	Skin = T;
	LightHue = TeamHue[Clamp(SkinIdx, 0, 4)];
	LightSaturation = 0;
	LightBrightness = 220;
	LightRadius = 4;
	LightType = LT_Steady;
}

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	Velocity.X = (FRand() - 0.5) * 60.0;
	Velocity.Y = (FRand() - 0.5) * 60.0;
	Velocity.Z = 35.0 + FRand() * 45.0;
}

simulated event Tick(float DeltaTime)
{
	local rotator NewRot;

	if ( AppliedSkinIdx != TeamSkinIdx )
		ApplyAppearance(None, TeamSkinIdx);

	NewRot = Rotation;
	NewRot.Yaw += int(24576.0 * DeltaTime);
	SetRotation(NewRot);
}

defaultproperties
{
	DrawType=DT_Mesh
	Mesh=Mesh'TreeStar'
	Style=STY_Translucent
	bUnlit=True
	AmbientGlow=254
	DrawScale=0.45
	LODBias=3.0
	LifeSpan=1.4
	TeamSkinIdx=4
	AppliedSkinIdx=-1
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
	Physics=PHYS_Projectile
	bCollideActors=False
	bCollideWorld=False
	TeamHue(0)=0
	TeamHue(1)=170
	TeamHue(2)=85
	TeamHue(3)=35
	TeamHue(4)=214
}