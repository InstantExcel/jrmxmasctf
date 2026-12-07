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
var float ScanTimer;
var bool  bIncludeHiddenPoints; // also tree-ify points the mapper hid (bSelfDisplayed=False)

replication
{
	reliable if ( Role == ROLE_Authority )
		Tracked;
}

// Server: pick up any control point we aren't tracking yet.
function ScanPoints()
{
	local ControlPoint CP;
	local int i, n;
	local bool bKnown;

	foreach AllActors(class'ControlPoint', CP)
	{
		bKnown = false;
		for ( i = 0; i < 16; i++ )
			if ( Tracked[i] == CP )
				bKnown = true;
		if ( bKnown )
			continue;

		if ( !CP.bSelfDisplayed && !bIncludeHiddenPoints )
			continue;                         // mapper hid it on purpose

		for ( n = 0; n < 16; n++ )
			if ( Tracked[n] == None )
				break;
		if ( n >= 16 )
			return;

		CP.bSelfDisplayed = False;            // stops stock mesh/scale/light changes
		CP.bHidden = False;
		Tracked[n] = CP;
		Log("XmasDomWatcher: tracking "$CP);
	}
}

simulated event Tick(float DeltaTime)
{
	local ControlPoint CP;
	local int i, Idx;
	local Mesh TreeMesh;

	TreeMesh = class'XmasTree'.default.Mesh;
	if ( TreeMesh == None )
		return;

	// Server: scan now and every 3s (maps can add/enable points late)
	if ( Role == ROLE_Authority )
	{
		ScanTimer -= DeltaTime;
		if ( ScanTimer <= 0 )
		{
			ScanTimer = 3.0;
			ScanPoints();
		}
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
	bIncludeHiddenPoints=True
}
