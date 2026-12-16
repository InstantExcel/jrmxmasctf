//=============================================================================
// Zoom out a bit, OR , if the 'statue' is enabled  ( tree topper )
// then orbit that.. 
//=============================================================================

class XmasEndCamDirector extends ReplicationInfo;

var Actor TargetActor;
var Pawn WinningScorer;
var float OrbitAngle;
var float OrbitRadius;
var float OrbitHeight;

replication
{
	reliable if ( Role == ROLE_Authority )
		TargetActor, WinningScorer;
}

simulated event Tick(float DeltaTime)
{
	local PlayerPawn PP;
	local vector CamOffset, DesiredLoc, HitLoc, HitNormal;
	local Actor HitActor;

	if ( WinningScorer != None )
		WinningScorer.bHidden = True;

	if ( TargetActor == None )
		return;

	// Advance orbit angle smoothly on each client
	OrbitAngle += 0.65 * DeltaTime;

	CamOffset.X = Cos(OrbitAngle) * OrbitRadius;
	CamOffset.Y = Sin(OrbitAngle) * OrbitRadius;
	CamOffset.Z = OrbitHeight;

	DesiredLoc = TargetActor.Location + CamOffset;

	// Prevent camera from clipping outside room walls
	HitActor = Trace(HitLoc, HitNormal, DesiredLoc, TargetActor.Location, False);
	if ( HitActor != None )
		DesiredLoc = HitLoc + HitNormal * 16.0;

	SetLocation(DesiredLoc);
	SetRotation(rotator(TargetActor.Location - DesiredLoc));

	foreach AllActors(class'PlayerPawn', PP)
	{
		if ( PP.ViewTarget != Self )
		{
			PP.ViewTarget = Self;
			PP.bBehindView = False;
		}
		PP.SetRotation(Rotation);
	}
}

defaultproperties
{
	OrbitRadius=240.0
	OrbitHeight=40.0
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
}