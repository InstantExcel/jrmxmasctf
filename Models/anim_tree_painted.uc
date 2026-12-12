//=============================================================================
// anim_tree_painted.
//=============================================================================
class anim_tree_painted expands actor;

#exec MESH IMPORT MESH=MyNewTree ANIVFILE=Models\anim_tree_painted_a.3d DATAFILE=Models\anim_tree_painted_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=MyNewTree X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=MyNewTree SEQ=ALL    STARTFRAME=0 NUMFRAMES=90 RATE=24
#exec MESH SEQUENCE MESH=MyNewTree SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=MyNewTree MESH=MyNewTree
#exec MESHMAP SCALE MESHMAP=MyNewTree X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Untitled FILE=Textures\Untitled.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=MyNewTree NUM=0 TEXTURE=Untitled

#exec TEXTURE IMPORT NAME=Untitled.001 FILE=Textures\Untitled.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=MyNewTree NUM=1 TEXTURE=Untitled.001

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=MyNewTree
}