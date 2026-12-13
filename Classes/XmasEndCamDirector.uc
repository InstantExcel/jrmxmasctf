//=============================================================================
// XmasEndCamDirector - Retargets end-of-game camera to orbit the star statue
// at the top of the winning tree.
//=============================================================================
class XmasEndCamDirector extends ReplicationInfo;

var Actor TargetActor;
var Pawn WinningScorer;

replication
{
	reliable if ( Role == ROLE_Authority )
		TargetActor, WinningScorer;
}

simulated event Tick(float DeltaTime)
{
	local PlayerPawn PP;

	if ( WinningScorer != None )
		WinningScorer.bHidden = True;

	if ( TargetActor == None )
		return;

	foreach AllActors(class'PlayerPawn', PP)
	{
		if ( PP.ViewTarget != TargetActor )
		{
			PP.ViewTarget = TargetActor;
			PP.bBehindView = True;
		}
	}
}

defaultproperties
{
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
}