//=============================================================================
// XmasMessagePatcher - Rewrites CTFMessage & CTFMessage2 defaults on server
// and clients to say "tree" instead of "flag".
//=============================================================================
class XmasMessagePatcher extends ReplicationInfo;

var bool bPatched;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	PatchCTFMessages();
}

simulated function Tick(float DeltaTime)
{
	if ( !bPatched )
		PatchCTFMessages();
}

simulated function PatchCTFMessages()
{
	if ( bPatched )
		return;
	bPatched = True;

	// Center-screen / console event announcements (Botpack.CTFMessage)
	class'CTFMessage'.default.ReturnBlue   = "returned the blue tree!";
	class'CTFMessage'.default.ReturnRed    = "returned the red tree!";
	class'CTFMessage'.default.ReturnedBlue = "The blue tree was returned!";
	class'CTFMessage'.default.ReturnedRed  = "The red tree was returned!";
	class'CTFMessage'.default.CaptureBlue  = "cancelled Christmas for blue!";
	class'CTFMessage'.default.CaptureRed   = "stole Christmas from Red!";
	class'CTFMessage'.default.DroppedBlue  = "fumbled the blue tree!";
	class'CTFMessage'.default.DroppedRed   = "fumbled the red tree!";
	class'CTFMessage'.default.HasBlue      = "has the blue tree!";
	class'CTFMessage'.default.HasRed       = "has the red tree!";

	// Persistent HUD status banner (Botpack.CTFMessage2)
	class'CTFMessage2'.default.YouHaveFlagString  = "You've got their tree!";
	class'CTFMessage2'.default.EnemyHasFlagString = "They've got your tree!";
	//class'CTFMessage2'.default.BothFlagsString    = "You have the tree! Return to base!";
}

defaultproperties
{
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
}