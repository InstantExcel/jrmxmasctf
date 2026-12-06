//=============================================================================
// XmasDomWatcher - keeps Domination control points as Christmas trees.
// Stock ControlPoint.UpdateStatus() swaps Mesh, DrawScale (0.4) and light every
// time a team takes the point - but ONLY if bSelfDisplayed is true. So on the
// server we switch bSelfDisplayed off (and unhide the point ourselves), then
// style the tree from ControllingTeam, which the stock class already replicates.
// This is a ReplicationInfo, so its Tick also runs on every client.
//=============================================================================
class XmasDomWatcher extends ReplicationInfo;

var ControlPoint Tracked[16];   // points we are styling (server fills, clients receive)
var bool bScanned;

replication
{
	reliable if ( Role == ROLE_Authority )
		Tracked;
}

simulated event Tick(float DeltaTime)
{
	local ControlPoint CP;
	local int i, Idx, n;
	local Mesh TreeMesh;

	TreeMesh = class'XmasTree'.default.Mesh;
	if ( TreeMesh == None )
		return;

	// Server, once: take over every point that the map shows.
	if ( Role == ROLE_Authority && !bScanned )
	{
		bScanned = true;
		foreach AllActors(class'ControlPoint', CP)
			if ( CP.bSelfDisplayed && n < 16 )
			{
				CP.bSelfDisplayed = False;   // stops stock mesh/scale/light changes
				CP.bHidden = False;
				Tracked[n++] = CP;
			}
		Log("XmasDomWatcher: tracking "$n$" control point(s)");
	}

	for ( i = 0; i < 16; i++ )
	{
		CP = Tracked[i];
		if ( CP == None )
			continue;

		Idx = 4;                              // 04 = no team
		if ( CP.ControllingTeam != None )
			Idx = class'XmasTree'.static.SkinIdx(CP.ControllingTeam.TeamIndex);

		CP.DrawType = DT_Mesh;
		CP.Mesh = TreeMesh;
		CP.DrawScale = class'XmasTree'.default.DrawScale;   // 1.0
		class'XmasTree'.static.StyleActor(CP, Idx);

		if ( Idx < 4 )
		{
			CP.LightHue = class'XmasTree'.default.TeamHue[Idx];
			CP.LightSaturation = 0;
		}
		else
		{
			CP.LightHue = 0;
			CP.LightSaturation = 255;
		}

		if ( CP.AnimSequence != 'Wind' )
			CP.LoopAnim('Wind', 1.0);
	}
}

defaultproperties
{
}
