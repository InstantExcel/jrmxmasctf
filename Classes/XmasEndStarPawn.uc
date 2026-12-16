//=============================================================================
// XmasEndStarPawn - Scaled clone of the winning team's MVP standing atop
// the winning Christmas tree, complete with a translucent env-mapped shield.
//=============================================================================
class XmasEndStarPawn extends Actor;

var Pawn SourcePawn;
var XmasEndStarShield ShieldFX;
var bool bSyncedAppearance;

replication
{
	reliable if ( Role == ROLE_Authority )
		SourcePawn;
}

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	// Spawn a local client-side shield overlay
	ShieldFX = Spawn(class'XmasEndStarShield', Self,, Location, Rotation);
	if ( ShieldFX != None )
		ShieldFX.TargetStatue = Self;
}

simulated function Destroyed()
{
	if ( ShieldFX != None && !ShieldFX.bDeleteMe )
		ShieldFX.Destroy();

	Super.Destroyed();
}

simulated function SyncFromSource()
{
	local int i;

	if ( SourcePawn == None || SourcePawn.Mesh == None )
		return;

	DrawType = DT_Mesh;
	Mesh = SourcePawn.Mesh;
	Skin = SourcePawn.Skin;
	for ( i = 0; i < 8; i++ )
		MultiSkins[i] = SourcePawn.MultiSkins[i];

	DrawScale = SourcePawn.DrawScale * 0.65;
	PrePivot = SourcePawn.PrePivot * 0.65;

	if ( HasAnim('Taunt1') )
		LoopAnim('Taunt1', 1.0);
	else if ( HasAnim('Victory1') )
		LoopAnim('Victory1', 1.0);
	else if ( HasAnim('Breath1') )
		LoopAnim('Breath1', 1.0);

	bSyncedAppearance = True;
}

simulated function SyncShield()
{
	local int i;

	if ( ShieldFX == None || ShieldFX.bDeleteMe || Mesh == None )
		return;

	if ( ShieldFX.Mesh != Mesh )
		ShieldFX.Mesh = Mesh;

	ShieldFX.DrawScale = DrawScale;
	ShieldFX.PrePivot = PrePivot;
	ShieldFX.AnimSequence = AnimSequence;
	ShieldFX.AnimFrame = AnimFrame;
	ShieldFX.AnimRate = AnimRate;
	ShieldFX.bAnimLoop = bAnimLoop;

	ShieldFX.SetLocation(Location);
	ShieldFX.SetRotation(Rotation);

	for ( i = 0; i < 8; i++ )
		ShieldFX.MultiSkins[i] = ShieldFX.Skin;
}

simulated event Tick(float DeltaTime)
{
	local rotator NewRot;

	if ( !bSyncedAppearance && SourcePawn != None )
		SyncFromSource();

	// Keep the real winning player hidden on both server and clients
	if ( SourcePawn != None && !SourcePawn.bDeleteMe )
		SourcePawn.bHidden = True;

	// Slowly spin the statue on top of the tree
	NewRot = Rotation;
	NewRot.Yaw += int(8192.0 * DeltaTime);
	SetRotation(NewRot);

	// Sync the shield AFTER the statue's animation and rotation update this frame
	SyncShield();
}

defaultproperties
{
	DrawType=DT_Mesh
	Style=STY_Normal
	bUnlit=False
	LODBias=3.0
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
	Physics=PHYS_None
	bCollideActors=False
	bCollideWorld=False
	Mesh=LodMesh'EpicCustomModels.TCowMesh'
}