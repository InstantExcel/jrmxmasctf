//=============================================================================
// XmasCarriedVisual - locks an upright Christmas tree directly above a flag
// carrier and turns the star at the top into an instant-gib weakspot (2000 dmg).
//=============================================================================
class XmasCarriedVisual extends Actor;

var CTFFlag TrackedFlag;
var Pawn Carrier;
var float StarHeightOffset;
var int TeamSkinIdx;
var int AppliedSkinIdx;
var bool bStarTriggered;

replication
{
	reliable if ( Role == ROLE_Authority )
		TrackedFlag, Carrier, TeamSkinIdx;
}

function Setup(CTFFlag F, Pawn P, int SkinIdx)
{
	TrackedFlag = F;
	Carrier = P;
	TeamSkinIdx = SkinIdx;
	SetOwner(P);

	ApplySkin(SkinIdx);
	LoopAnim('Wind', 2.0);
	UpdatePosition();
}

simulated function ApplySkin(int SkinIdx)
{
	AppliedSkinIdx = SkinIdx;
	Mesh = Mesh'TreeNew';
	Skin = None;
	MultiSkins[0] = class'XmasMutator'.default.BodyTex;
	MultiSkins[1] = None;
	Texture = class'XmasMutator'.default.BaubleL[SkinIdx];
	MultiSkins[2] = class'XmasMutator'.default.BaubleD[SkinIdx];
}

simulated function UpdatePosition()
{
	local rotator UprightRot;

	if ( Carrier == None )
		return;

	SetLocation(Carrier.Location + vect(0.0, 0.0, 1.0) * StarHeightOffset);

	UprightRot.Yaw = Carrier.Rotation.Yaw;
	UprightRot.Pitch = 0;
	UprightRot.Roll = 0;
	SetRotation(UprightRot);
}

simulated event Tick(float DeltaTime)
{
	if ( AppliedSkinIdx != TeamSkinIdx )
	{
		ApplySkin(TeamSkinIdx);
		if ( AnimSequence != 'Wind' )
			LoopAnim('Wind', 2.0);
	}

	if ( Role == ROLE_Authority )
	{
		if ( TrackedFlag == None || TrackedFlag.bDeleteMe || !TrackedFlag.bHeld
			|| Carrier == None || Carrier.bDeleteMe || Carrier.Health <= 0 )
		{
			if ( TrackedFlag != None && !TrackedFlag.bDeleteMe )
				TrackedFlag.DrawScale = 1.0; // Restore dropped flag immediately with zero gap
			Destroy();
			return;
		}
	}

	UpdatePosition();
}


// Triggered ONLY on a direct hit to the 16x16 star cylinder (ignores all splash damage)
event TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, name DamageType)
{
	local int i;
	local float HitDist;
	local SparkBit SB;

	if ( Role < ROLE_Authority || bStarTriggered )
		return;

	if ( Carrier == None || Carrier.bDeleteMe || Carrier.Health <= 0 )
		return;

	// Ignore self-damage
	if ( EventInstigator != None && EventInstigator == Carrier )
		return;

	// 1. Reject UT99 HurtRadius() splash calls:
	//    - HurtRadius passes HitLocation == Location (HitDist == 0)
	//    - Distant explosions pass HitLocation outside the 16x16 cylinder
	HitDist = VSize(HitLocation - Location);
	if ( HitDist < 1.0 || HitDist > CollisionRadius + 8.0 )
		return;

	// 2. Reject explosive splash damage types (even if a rocket detonates right next to the star)
	if ( DamageType == 'RocketDeath' || DamageType == 'GrenadeDeath'
		|| DamageType == 'RedeemerDeath' || DamageType == 'exploded' )
		return;

	bStarTriggered = True;

	// Spawn a burst of sparks at the star's location
	Spawn(class'UT_Sparks',,, Location, rot(16384, 0, 0));
	for ( i = 0; i < 8; i++ )
	{
		SB = Spawn(class'SparkBit',,, Location, RotRand());
		if ( SB != None )
			SB.Velocity = VRand() * (250.0 + FRand() * 250.0);
	}

	// Restore real flag scale immediately before Carrier drops it so it never vanishes
	if ( TrackedFlag != None && !TrackedFlag.bDeleteMe )
		TrackedFlag.DrawScale = 1.0;

	// Instant gib + carcass + kill credit
	Carrier.TakeDamage(2000, EventInstigator, Carrier.Location, Momentum * 3.0, 'gibbed');
}

defaultproperties
{
	DrawType=DT_Mesh
	Mesh=Mesh'TreeNew'
	DrawScale=0.95
	LODBias=6.0
	StarHeightOffset=128.0
	PrePivot=(X=0.0,Y=0.0,Z=-80.0)
	CollisionRadius=16.0
	CollisionHeight=16.0
	AppliedSkinIdx=-1
	RemoteRole=ROLE_DumbProxy
	bAlwaysRelevant=True
	bStatic=False
	Physics=PHYS_None
	bCollideActors=True
	bProjTarget=True
	bCollideWorld=False
	bBlockActors=False
	bBlockPlayers=False
	bOwnerNoSee=True
	bUnlit=False
}