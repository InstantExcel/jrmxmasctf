//=============================================================================
// xmas_tree_star_fx
//=============================================================================
class xmas_tree_star_fx extends Actor;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	// Force initial orientation to 0,0,0 regardless of spawner's rotation
	SetRotation(rot(0, 0, 0));

	// Start with gentle upward velocity and upward acceleration (UU/s^2)
	Velocity = vect(0, 0, 40);
	Acceleration = vect(0, 0, 800);
}

simulated function Tick(float DeltaTime)
{
	local float LifePct;
	local SparkBit SB;


	Velocity.X = 0;
	Velocity.Y = 0;
	if ( Level.NetMode != NM_DedicatedServer )
	{
		// 1.0 at spawn -> 0.0 at death
		LifePct = FClamp(LifeSpan / Default.LifeSpan, 0.0, 1.0);

		// Smoothly fade out over the full 2 seconds
		ScaleGlow = LifePct;

		// Scale from 1.0 up to 4.0 over its lifetime
		DrawScale = 1.0 + (1.0 - LifePct) * 3.0;


		if (Frand()*90 > 88)
		{
			SB = Spawn(class'SparkBit',,, Location, RotRand());
			
			if ( SB != None )
				SB.DrawScale = 1.5+FRand()*5;
				SB.Velocity = VRand() * (250.0 + FRand() * 250.0);
		}

	}
}

defaultproperties
{
	Skin=Texture'jrmxmasctf.Skins.newtree'
	Style=STY_Translucent
	DrawType=DT_Mesh
	Mesh=Mesh'TreeStar'
	LifeSpan=2.0
	Physics=PHYS_Projectile
	bFixedRotationDir=True
	RotationRate=(Pitch=0,Yaw=32768,Roll=0)
	bStatic=False
	bCollideWorld=False
	RemoteRole=ROLE_SimulatedProxy
}