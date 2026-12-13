//=============================================================================
// XmasEndStarPawn - Scaled clone of the winning player perched atop the
// starless FlagBase tree, mirroring their exact animation frame.
//=============================================================================
class XmasEndStarPawn extends Actor;

var Pawn SourcePawn;
var float SpinYaw;

replication
{
	reliable if ( Role == ROLE_Authority )
		SourcePawn;
}

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	SpinYaw = Rotation.Yaw;
}

simulated event Tick(float DeltaTime)
{
	local int i;
	local rotator NewRot;

	if ( SourcePawn == None || SourcePawn.bDeleteMe )
		return;

	SourcePawn.bHidden = True;

	if ( Mesh != SourcePawn.Mesh )
		Mesh = SourcePawn.Mesh;

	Skin = SourcePawn.Skin;
	for ( i = 0; i < 8; i++ )
		MultiSkins[i] = SourcePawn.MultiSkins[i];

	AnimSequence = SourcePawn.AnimSequence;
	AnimFrame    = SourcePawn.AnimFrame;
	AnimRate     = 0.0;
	bAnimLoop    = False;

	// 1 full clockwise revolution (65536 units) every 88 frames at 24fps * 0.4 rate (9.167s)
	// Use 17874.0 instead of 7149.0 if FlagBase Wind plays at Rate = 1.0
	SpinYaw -= 17874.0 * DeltaTime;
	NewRot.Pitch = 0;
	NewRot.Yaw   = int(SpinYaw);
	NewRot.Roll  = 0;
	SetRotation(NewRot);
}

defaultproperties
{
	DrawType=DT_Mesh
	DrawScale=0.49
	PrePivot=(X=0.0,Y=0.0,Z=-4.50)
	CollisionRadius=80.0
	CollisionHeight=20.0
	Style=STY_Normal
	bUnlit=False
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
	Physics=PHYS_None
	bCollideActors=False
	bCollideWorld=False
}