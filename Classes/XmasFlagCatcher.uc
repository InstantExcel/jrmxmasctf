//=============================================================================
// XmasFlagCatcher - swaps every CTF flag for a tree as it spawns, and gives
// the matching FlagBase the tree's mesh/skin. (Same method as Capture the Tree.)
//=============================================================================
class XmasFlagCatcher extends SpawnNotify;

simulated event Actor SpawnNotification(Actor A)
{
	local FlagBase FB, T;
	local vector L;
	local rotator R;
	local byte TeamNum;

	if ( A.IsA('CTFFlag') && !A.IsA('XmasTree') )
	{
		L = A.Location;
		R = A.Rotation;

		if ( A.IsA('RedFlag') )
		{
			TeamNum = 0;
			A.Destroy();
			A = Spawn(class'XmasTreeRed',,, L, R);
		}
		else
		{
			TeamNum = 1;
			A.Destroy();
			A = Spawn(class'XmasTreeBlue',,, L, R);
		}

		if ( A == None )
		{
			Log("XmasFlagCatcher: couldn't spawn tree flag for team "$TeamNum);
			return None;
		}

		foreach AllActors(class'FlagBase', T)
			if ( T.Team == TeamNum )
				FB = T;

		Log("XmasFlagCatcher: base "$FB$" mesh "$A.Mesh);

		if ( FB != None )
		{
			FB.Mesh = A.Mesh;
			FB.Skin = A.Skin;
			FB.bUnlit = true;
		}
	}

	return A;
}

defaultproperties
{
	ActorClass=Class'Botpack.CTFFlag'
}
