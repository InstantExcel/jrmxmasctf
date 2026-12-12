//=============================================================================
// StarLessTree.
//=============================================================================
class StarLessTree expands actor;

#exec MESH IMPORT MESH=StarLessTree ANIVFILE=Models\StarLessTree_a.3d DATAFILE=Models\StarLessTree_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=StarLessTree X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=StarLessTree SEQ=ALL    STARTFRAME=0 NUMFRAMES=2 RATE=24
#exec MESH SEQUENCE MESH=StarLessTree SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=StarLessTree MESH=StarLessTree
#exec MESHMAP SCALE MESHMAP=StarLessTree X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Untitled FILE=Textures\Untitled.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=StarLessTree NUM=0 TEXTURE=Untitled

#exec TEXTURE IMPORT NAME=Untitled.001 FILE=Textures\Untitled.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=StarLessTree NUM=1 TEXTURE=Untitled.001

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=StarLessTree
}