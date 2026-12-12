//=============================================================================
// xmas_bauble - a bauble shaken off a carried tree. A UT_Grenade that pops
// after a short fuse. Team skin works like XmasCarriedVisual: the dropper sets
// TeamSkinIdx (= the team of the TREE that dropped it) and every machine applies it.
// Only enemies of the carrier are hurt, and never the carrier.
//=============================================================================
class xmas_bauble extends UT_Grenade;

#exec MESH IMPORT MESH=BaubleDrop ANIVFILE=Models\bauble_drop_a.3d DATAFILE=Models\bauble_drop_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0
#exec MESH ORIGIN MESH=BaubleDrop X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=BaubleDrop SEQ=ALL   STARTFRAME=0 NUMFRAMES=2 RATE=24
#exec MESH SEQUENCE MESH=BaubleDrop SEQ=Still STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=BaubleDrop MESH=BaubleDrop
#exec MESHMAP SCALE MESHMAP=BaubleDrop X=0.1 Y=0.1 Z=0.2
// (no SETTEXTURE here: the skin is applied at run time from XmasMutator's textures)

var int   TeamSkinIdx;      // team of the tree that dropped us (4 = no team)
var int   AppliedSkinIdx;
var float FuseTime;         // seconds until it pops
var float BlastRadius;      // uu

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

defaultproperties
{
	Mesh=Mesh'BaubleDrop'
	AnimSequence=Still
	DrawScale=1.000000
	bUnlit=False
	AmbientGlow=32
	LODBias=3.000000
	Damage=25.000000
	MomentumTransfer=15000
	FuseTime=2.000000
	BlastRadius=160.000000
	TeamSkinIdx=4
	AppliedSkinIdx=-1
}
