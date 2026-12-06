//=============================================================================
// XmasFlagCatcher - swaps each stock CTF flag for an XmasTree as it spawns.
// Team colour, light and flag-base styling are done by XmasTree itself.
//=============================================================================
class XmasFlagCatcher extends SpawnNotify;

var Mesh TreeMesh;

simulated event Actor SpawnNotification(Actor A)
{
	local vector L;
	local rotator R;
	local Actor NewFlag;

	if ( A.IsA('CTFFlag') && !A.IsA('XmasTree') )
	{
		if ( TreeMesh == None )
			TreeMesh = Mesh(DynamicLoadObject("jrmxmasctf.XmasTreeM", class'Mesh', true));
		if ( TreeMesh == None )
		{
			Log("XmasFlagCatcher: tree mesh not found - leaving the stock flag alone");
			return A;
		}

		L = A.Location;
		R = A.Rotation;
		A.Destroy();

		NewFlag = Spawn(class'XmasTree',,, L, R);
		if ( NewFlag == None )
		{
			Log("XmasFlagCatcher: couldn't spawn XmasTree");
			return None;
		}
		if ( NewFlag.Mesh == None )
			NewFlag.Mesh = TreeMesh;

		return NewFlag;
	}

	return A;
}

defaultproperties
{
	ActorClass=Class'Botpack.CTFFlag'
}
