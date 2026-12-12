//=============================================================================
// tree_pot.
//=============================================================================
class tree_pot extends Actor;

defaultproperties
{
	DrawType=DT_Mesh
	Mesh=Mesh'TreePot'
	Skin=Texture'jrmxmasctf.Skins.xmas_pot'
	bStatic=False
	bCollideActors=False
	bCollideWorld=False
	RemoteRole=ROLE_SimulatedProxy
	DrawScale=1.25
}