//=============================================================================
// \xmas_no_twist.
//=============================================================================
class \xmas_no_twist expands actor;

#exec MESH IMPORT MESH=LOOONGTREE ANIVFILE=Models\\xmas_no_twist_a.3d DATAFILE=Models\\xmas_no_twist_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=LOOONGTREE X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=LOOONGTREE SEQ=ALL    STARTFRAME=0 NUMFRAMES=90 RATE=24
#exec MESH SEQUENCE MESH=LOOONGTREE SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=LOOONGTREE MESH=LOOONGTREE
#exec MESHMAP SCALE MESHMAP=LOOONGTREE X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Untitled FILE=Textures\Untitled.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=LOOONGTREE NUM=0 TEXTURE=Untitled

#exec TEXTURE IMPORT NAME=Untitled.001 FILE=Textures\Untitled.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=LOOONGTREE NUM=1 TEXTURE=Untitled.001

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=LOOONGTREE
}