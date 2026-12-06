//=============================================================================
// candycane.
//=============================================================================
class candycane expands actor;

#exec MESH IMPORT MESH=Cane ANIVFILE=Models\candycane_a.3d DATAFILE=Models\candycane_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=Cane X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=Cane SEQ=ALL    STARTFRAME=0 NUMFRAMES=250 RATE=24
#exec MESH SEQUENCE MESH=Cane SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=Cane MESH=Cane
#exec MESHMAP SCALE MESHMAP=Cane X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Texture FILE=Textures\Texture.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=Cane NUM=0 TEXTURE=Texture

#exec TEXTURE IMPORT NAME=Texture FILE=Textures\Texture.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=Cane NUM=1 TEXTURE=Texture

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=Cane
}