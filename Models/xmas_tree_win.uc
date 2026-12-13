//=============================================================================
// xmas_tree_win.
//=============================================================================
class xmas_tree_win expands actor;

#exec MESH IMPORT MESH=StarLessFlagBase ANIVFILE=Models\xmas_tree_win_a.3d DATAFILE=Models\xmas_tree_win_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=StarLessFlagBase X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=StarLessFlagBase SEQ=ALL    STARTFRAME=0 NUMFRAMES=90 RATE=24
#exec MESH SEQUENCE MESH=StarLessFlagBase SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=StarLessFlagBase MESH=StarLessFlagBase
#exec MESHMAP SCALE MESHMAP=StarLessFlagBase X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Untitled FILE=Textures\Untitled.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=StarLessFlagBase NUM=0 TEXTURE=Untitled

#exec TEXTURE IMPORT NAME=Untitled.001 FILE=Textures\Untitled.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=StarLessFlagBase NUM=1 TEXTURE=Untitled.001

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=StarLessFlagBase
}