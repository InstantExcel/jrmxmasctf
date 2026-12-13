//=============================================================================
// XmasPlayerStats - Replicated per-player tree capture counter & team MVP flag.
//=============================================================================
class XmasPlayerStats extends ReplicationInfo;

var PlayerReplicationInfo OwnerPRI;
var int TreeCaps;
var bool bIsTeamMVP;

replication
{
	reliable if ( Role == ROLE_Authority )
		OwnerPRI, TreeCaps, bIsTeamMVP;
}

defaultproperties
{
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
}