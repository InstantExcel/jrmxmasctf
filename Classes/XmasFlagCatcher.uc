//=============================================================================
// XmasFlagCatcher - swaps every stock CTF flag for an XmasTree as it spawns.
// If the tree can't be spawned (its collision cylinder can be bigger than the
// stock flag's, so tight bases can reject it) we retry a little higher and, as a
// last resort, put the STOCK flag back - a map is never left without a flag.
//=============================================================================
class XmasFlagCatcher extends SpawnNotify;

var Mesh TreeMesh;
var bool bBusy;            // stops our own fallback spawn re-triggering us

simulated event Actor SpawnNotification(Actor A)
{
	local vector L;
	local rotator R;
	local XmasTree NewFlag;
	local Actor Fallback;
	local class<Actor> OrigClass;
	local FlagBase FB, BestFB;
	local float Dist, BestDist;
	local int i;

	if ( bBusy || !A.IsA('CTFFlag') || A.IsA('XmasTree') )
		return A;

	if ( TreeMesh == None )
		TreeMesh = Mesh(DynamicLoadObject("jrmxmasctf.TreeNew", class'Mesh', true));
	if ( TreeMesh == None )
	{
		Log("XmasFlagCatcher: tree mesh not found - leaving the stock flag alone");
		return A;
	}

	L = A.Location;
	R = A.Rotation;
	OrigClass = A.Class;

	// Find the FlagBase that owns this spawn location
	BestDist = 512.0;
	foreach AllActors(class'FlagBase', FB)
	{
		Dist = VSize(FB.Location - L);
		if ( Dist < BestDist )
		{
			BestDist = Dist;
			BestFB = FB;
		}
	}

	A.Destroy();

	// Exact spot first, then nudged up in 12uu steps
	for ( i = 0; i < 4 && NewFlag == None; i++ )
		NewFlag = Spawn(class'XmasTree',,, L + vect(0,0,1) * (float(i) * 12.0), R);

	if ( NewFlag == None )
	{
		Log("XmasFlagCatcher: could not spawn XmasTree at "$L$" - putting the stock flag back");
		bBusy = true;
		Fallback = Spawn(OrigClass,,, L, R);
		bBusy = false;
		return Fallback;
	}
	if ( i > 1 )
		Log("XmasFlagCatcher: XmasTree needed a nudge at "$L);

	if ( NewFlag.Mesh == None )
		NewFlag.Mesh = TreeMesh;

	// Link XmasTree to its FlagBase
	if ( BestFB != None )
	{
		NewFlag.HomeBase = BestFB;
		NewFlag.Team = BestFB.Team;
	}
	else
		Log("XmasFlagCatcher: no FlagBase within 512uu of "$L);

	return NewFlag;
}

defaultproperties
{
	ActorClass=Class'Botpack.CTFFlag'
	RemoteRole=ROLE_None
}
