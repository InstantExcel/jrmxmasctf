//=============================================================================
// xmas_bauble - a bauble shaken off a carried tree. A UT_Grenade that pops
// after a short fuse. Team skin works like XmasCarriedVisual: the dropper sets
// TeamSkinIdx (= the team of the TREE that dropped it) and every machine applies it.
// Only enemies of the carrier are hurt, and never the carrier.
//=============================================================================
class xmas_bauble extends UT_Grenade;


var int   TeamSkinIdx;      // team of the tree that dropped us (4 = no team)
var int   AppliedSkinIdx;
var float FuseTime;         // seconds until it pops
var float BlastRadius;      // uu

var byte TeamHue[5];   // :: Team Colour Glow... :: 
replication
{
	reliable if ( Role == ROLE_Authority )
		TeamSkinIdx;
}

// Server: called right after Spawn.
function Setup(int SkinIdx, Pawn Dropper, vector Vel)
{
	TeamSkinIdx = SkinIdx;
	Instigator = Dropper;
	Velocity = Vel;
	ApplySkin(SkinIdx);
	SetHolderLighting();
	LightHue = TeamHue[Min(SkinIdx, 3)];
}

simulated function ApplySkin(int SkinIdx)
{
	local Texture T;

	AppliedSkinIdx = SkinIdx;
	T = class'XmasMutator'.default.BaubleL[Clamp(SkinIdx, 0, 4)];
	Skin = T;                 // a ball: one texture for every slot
	MultiSkins[0] = T;
	MultiSkins[1] = T;
}

// NOT UT_Grenade's version: that one needs a firing Instigator and sets a thrown velocity.
simulated function PostBeginPlay()
{
	Super(Actor).PostBeginPlay();
	SetTimer(FuseTime, false);          // UT_Grenade.Timer() -> Explosion()
	RandSpin(40000);
	if ( Role == ROLE_Authority )
		LifeSpan = FuseTime + 3.0;      // failsafe
}

// No smoke trail; just keep the team skin right (clients get TeamSkinIdx after spawn).
simulated function Tick(float DeltaTime)
{
	if ( AppliedSkinIdx != TeamSkinIdx )
		ApplySkin(TeamSkinIdx);
}

// Timed only: never pops on contact.
simulated function ProcessTouch(Actor Other, vector HitLocation)
{
}

function bool SameTeam(Pawn P)
{
	if ( Level.Game == None || !Level.Game.bTeamGame )
		return false;
	if ( Instigator == None || Instigator.PlayerReplicationInfo == None || P.PlayerReplicationInfo == None )
		return false;
	return ( Instigator.PlayerReplicationInfo.Team == P.PlayerReplicationInfo.Team );
}

// Server only. Enemies of the dropper, in line of sight, with falloff.
function BlowUp(vector HitLocation)
{
	local Pawn P;
	local vector Dir;
	local float Dist, Scale;

	foreach VisibleCollidingActors(class'Pawn', P, BlastRadius, HitLocation)
	{
		if ( P == Instigator || P.Health <= 0 || SameTeam(P) )
			continue;

		Dir = P.Location - HitLocation;
		Dist = FMax(1.0, VSize(Dir));
		Dir = Dir / Dist;
		Scale = FClamp(1.0 - Dist / BlastRadius, 0.25, 1.0);
		P.TakeDamage( int(Damage * Scale), Instigator,
			P.Location - 0.5 * (P.CollisionHeight + P.CollisionRadius) * Dir,
			Dir * MomentumTransfer * Scale, MyDamageType );
	}
	MakeNoise(1.0);
}

// Small pop instead of a full grenade blast.
simulated function Explosion(vector HitLocation)
{
	local UT_SpriteBallExplosion S;

	BlowUp(HitLocation);
	if ( Level.NetMode != NM_DedicatedServer )
	{
		S = Spawn(class'UT_SpriteBallExplosion',,, HitLocation);
		if ( S != None )
		{
			S.RemoteRole = ROLE_None;
			S.DrawScale = 0.5;
		}
	}
	Destroy();
}


function SetHolderLighting()
{
	AmbientGlow = 254;
	LightEffect=LE_NonIncidence;
	LightBrightness=255;
	LightHue=LightHue;
	LightRadius=6;
	LightSaturation=LightSaturation;
	LightType=LT_Steady;
}


defaultproperties
{
	Mesh=Mesh'BaubleDrop'
	AnimSequence=Still
	DrawScale=1.200000
	bUnlit=True
	AmbientGlow=32
	LODBias=3.000000
	Damage=25.000000
	MomentumTransfer=15000
	FuseTime=2.000000
	BlastRadius=160.000000
	TeamSkinIdx=4
	AppliedSkinIdx=-1
	Style=STY_Normal
	TeamHue(0)=0
	TeamHue(1)=170
	TeamHue(2)=85
	TeamHue(3)=35
	TeamHue(4)=214
}