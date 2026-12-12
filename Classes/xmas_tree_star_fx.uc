//=============================================================================
// tree_star_fx.
//=============================================================================
class xmas_tree_star_fx expands actor;

#exec MESH IMPORT MESH=TreeStar ANIVFILE=Models\tree_star_fx_a.3d DATAFILE=Models\tree_star_fx_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=TreeStar X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=TreeStar SEQ=ALL    STARTFRAME=0 NUMFRAMES=2 RATE=24
#exec MESH SEQUENCE MESH=TreeStar SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=TreeStar MESH=TreeStar
#exec MESHMAP SCALE MESHMAP=TreeStar X=0.1 Y=0.1 Z=0.2

var float ShockSize;
var int ICount;


simulated function PostBeginPlay()
{

	DrawScale = 1;
	SetPhysics(PHYS_Rotating);
	SetTimer(1.5, True);
}


simulated function Tick( float DeltaTime )
{
	if (Level.NetMode != NM_DedicatedServer) 
	{
		ScaleGlow = Lifespan;
		DrawScale = 1 +  (1-(LifeSpan/Default.LifeSpan )) *3 ;
	}
}




defaultproperties
{
	Skin=Texture'jrmxmasctf.Skins.newtree'
	Style=STY_Translucent
    DrawType=DT_Mesh
    Mesh=TreeStar

}