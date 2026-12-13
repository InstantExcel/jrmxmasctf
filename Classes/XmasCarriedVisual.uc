//=============================================================================
// XmasCarriedVisual - the upright tree drawn above a flag carrier. The star on
// top is an instant-gib weakspot (2000 dmg). While carried it sheds baubles.
//
// RULE: this actor may only be visible while the flag is REALLY held by Carrier.
// IsCarrying() is the single place that decides; both server and clients run it
// every tick. The server destroys the visual the moment it fails; a client
// hides it the moment it fails (so a late/lagging destroy can never leave a
// tree floating on someone who isn't carrying).
//=============================================================================
class XmasCarriedVisual extends Actor;

var CTFFlag TrackedFlag;
var Pawn    Carrier;
var float   StarHeightOffset;
var int     TeamSkinIdx;
var int     AppliedSkinIdx;
var bool    bStarTriggered;

// ---- bauble drops (server only) ----
var float BaubleInterval;      // average seconds between drops
var int   MaxLiveBaubles;      // cap on baubles in the level at once
var float BaubleDropHeight;    // uu above the carrier's centre where they come off
var float NextBaubleTime;

replication
{
	reliable if ( Role == ROLE_Authority )
		TrackedFlag, Carrier, TeamSkinIdx;
}

// The server-side truth: F is held, P is its Holder, and the PRI agrees.
static function bool ServerQualifies(CTFFlag F, Pawn P)
{
	if ( F == None || F.bDeleteMe || !F.bHeld )
		return false;
	if ( P == None || P.bDeleteMe || P.Health <= 0 )
		return false;
	if ( F.Holder != P )
		return false;
	if ( P.PlayerReplicationInfo == None || P.PlayerReplicationInfo.HasFlag != F )
		return false;
	return true;
}

simulated function bool IsCarrying()
{
	local PlayerReplicationInfo PRI;

	if ( Role == ROLE_Authority )
		return ServerQualifies(TrackedFlag, Carrier);

	// Client: only things that are replicated to us.
	if ( TrackedFlag == None || TrackedFlag.bDeleteMe || !TrackedFlag.bHeld )
		return false;
	if ( Carrier == None || Carrier.bDeleteMe )
		return false;
	PRI = Carrier.PlayerReplicationInfo;
	if ( PRI != None && PRI.HasFlag != None && PRI.HasFlag != TrackedFlag )
		return false;                       // he is carrying a different flag
	return true;
}

simulated function float GetCarrierSpeedMult()
{
	local float CurSpeed, BaseGroundSpeed, Mult;

	if ( Carrier == None )
		return 1.0;

	CurSpeed = VSize(Carrier.Velocity);
	BaseGroundSpeed = Carrier.GroundSpeed;
	if ( BaseGroundSpeed <= 0.0 )
		BaseGroundSpeed = 400.0; // Fallback to default UT99 player GroundSpeed

	// Normal speed on ground
	if ( CurSpeed <= BaseGroundSpeed + 10.0 && Carrier.Physics != PHYS_Falling )
		return 1.0;

	// Airborne or moving faster than normal GroundSpeed (dodging, hammer-jumping, translocating, slopes)
	Mult = CurSpeed / BaseGroundSpeed;

	// Ensure even a vertical jump/fall gives a noticeable gust boost
	if ( Carrier.Physics == PHYS_Falling && Mult < 1.6 )
		Mult = 1.6;

	return FClamp(Mult, 1.0, 3.5);
}

function Setup(CTFFlag F, Pawn P, int SkinIdx)
{
	TrackedFlag = F;
	Carrier = P;
	TeamSkinIdx = SkinIdx;
	SetOwner(P);
	NextBaubleTime = Level.TimeSeconds + 1.0;

	ApplySkin(SkinIdx);
	LoopAnim('Wind', 1.0);
	UpdatePosition();
}


// Server: end this visual. Never un-hides the engine's trailing flag copy while
// somebody still holds the flag (that would flash a second tree).
function Kill()
{
	if ( TrackedFlag != None && !TrackedFlag.bDeleteMe && !TrackedFlag.bHeld )
		TrackedFlag.DrawScale = 1.0;
	Destroy();
}

simulated function ApplySkin(int SkinIdx)
{
	AppliedSkinIdx = SkinIdx;
	Mesh = Mesh'MyNewTree';
	Skin = None;
	MultiSkins[0] = class'XmasMutator'.default.BodyTex;
	MultiSkins[1] = class'XmasMutator'.default.BaubleL[Clamp(SkinIdx, 0, 4)];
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
	local float SpeedMult, ScaledInterval;

	if ( !IsCarrying() )
	{
		bHidden = True;                     // never draw a tree on a non-carrier
		if ( Role == ROLE_Authority )
			Kill();
		return;
	}

	bHidden = False;

	if ( AppliedSkinIdx != TeamSkinIdx )
		ApplySkin(TeamSkinIdx);

	SpeedMult = GetCarrierSpeedMult();

	// Loop Wind continuously; adjust AnimRate directly so frames never restart/stutter
	if ( AnimSequence != 'Wind' )
		LoopAnim('Wind', SpeedMult);
	else
		AnimRate = SpeedMult;

	UpdatePosition();

	if ( Role == ROLE_Authority )
	{
		ScaledInterval = BaubleInterval / SpeedMult;

		// If the player just accelerated, pull NextBaubleTime closer so extra baubles shed immediately
		if ( NextBaubleTime > Level.TimeSeconds + ScaledInterval * 1.4 )
			NextBaubleTime = Level.TimeSeconds + ScaledInterval * (0.6 + 0.8 * FRand());

		if ( Level.TimeSeconds >= NextBaubleTime )
		{
			NextBaubleTime = Level.TimeSeconds + ScaledInterval * (0.6 + 0.8 * FRand());
			DropBauble();
		}
	}
}

// Shake a bauble off the tree. It inherits THIS tree's team skin.
function DropBauble()
{
	local xmas_bauble B, Other;
	local int n;
	local rotator R;
	local vector Loc, Vel;

	foreach AllActors(class'xmas_bauble', Other)
		n++;
	if ( n >= MaxLiveBaubles )
		return;

	R.Yaw = Rand(65536);
	Loc = Carrier.Location + vect(0.0, 0.0, 1.0) * BaubleDropHeight + vector(R) * 12.0;
	Vel = vector(R) * (80.0 + FRand() * 120.0);
	Vel.Z = 120.0 + FRand() * 100.0;
	Vel += Carrier.Velocity * 0.5;

	B = Spawn(class'xmas_bauble', Carrier,, Loc, R);
	if ( B != None )
		B.Setup(TeamSkinIdx, Carrier, Vel);
}

// Triggered ONLY on a direct hit to the 16x16 star cylinder (ignores all splash damage)
event TakeDamage(int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, name DamageType)
{
	local int i;
	local float HitDist;
	local SparkBit SB;
	local XmasMutator XM;

	if ( Role < ROLE_Authority || bStarTriggered || !IsCarrying() )
		return;

	// Ignore self-damage
	if ( EventInstigator != None && EventInstigator == Carrier )
		return;

	// 1. Reject UT99 HurtRadius() splash calls (HitLocation == Location, or far outside the cylinder)
	HitDist = VSize(HitLocation - Location);
	if ( HitDist < 1.0 || HitDist > CollisionRadius + 8.0 )
		return;

	// 2. Reject explosive splash damage types
	if ( DamageType == 'RocketDeath' || DamageType == 'GrenadeDeath'
		|| DamageType == 'RedeemerDeath' || DamageType == 'exploded' )
		return;

	bStarTriggered = True;
	
	Mesh = Mesh'StarLessTree';

	foreach AllActors(class'XmasMutator', XM)
	{
		if ( TrackedFlag != None )
			XM.NotifyStarPopped(TrackedFlag.Team);
		break;
	}

	//Spawn(class'UT_Sparks',,, Location, rot(16384, 0, 0));
	for ( i = 0; i < 8; i++ )
	{
		SB = Spawn(class'SparkBit',,, Location, RotRand());
		SB.DrawScale = 1.5+FRand()*5;
		if ( SB != None )
			SB.Velocity = VRand() * (250.0 + FRand() * 250.0);
	}
	
	Spawn(class'xmas_tree_star_fx',,, Location, rot(16384, 0, 0));
	

	// Instant gib + carcass + kill credit. The flag drops via the normal death path;
	// the mutator restores the flag's scale once it is no longer held.
	Carrier.TakeDamage(2000, EventInstigator, Carrier.Location, Momentum * 3.0, 'jolted');
}

defaultproperties
{
	DrawType=DT_Mesh
	Style=STY_Normal
	Mesh=Mesh'MyNewTree'
	DrawScale=0.95
	LODBias=6.0
	StarHeightOffset=128.0
	PrePivot=(X=0.0,Y=0.0,Z=-80.0)
	CollisionRadius=16.0
	CollisionHeight=16.0
	AppliedSkinIdx=-1
	TeamSkinIdx=4
	RemoteRole=ROLE_SimulatedProxy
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
	bHidden=True
	BaubleInterval=1.200000
	MaxLiveBaubles=24
	BaubleDropHeight=56.000000
}

