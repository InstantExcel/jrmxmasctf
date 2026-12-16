//=============================================================================
// XmasEndStarShield - Translucent environment-mapped shell around XmasEndStarPawn.
//=============================================================================
class XmasEndStarShield extends Actor;

var XmasEndStarPawn TargetStatue;

defaultproperties
{
	DrawType=DT_Mesh
	Texture=Texture'jrmxmasctf.Skins.jrmstarEnvMap'
	Style=STY_Normal // STY_Translucent
	ScaleGlow=0.5
	bUnlit=True
	bMeshEnviroMap=True
	Fatness=150
	LODBias=3.0
	RemoteRole=ROLE_None
	Physics=PHYS_None
	bCollideActors=False
	bCollideWorld=False
	Mesh=LodMesh'EpicCustomModels.TCowMesh'
}