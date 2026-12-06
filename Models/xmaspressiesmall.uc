//=============================================================================
// xmaspressiesmall.
//=============================================================================
class xmaspressiesmall expands actor;

#exec MESH IMPORT MESH=PresentSmall ANIVFILE=Models\xmaspressiesmall_a.3d DATAFILE=Models\xmaspressiesmall_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=PresentSmall X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=PresentSmall SEQ=ALL    STARTFRAME=0 NUMFRAMES=12 RATE=24
#exec MESH SEQUENCE MESH=PresentSmall SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=PresentSmall MESH=PresentSmall
#exec MESHMAP SCALE MESHMAP=PresentSmall X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Texture FILE=Textures\Texture.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=PresentSmall NUM=0 TEXTURE=Texture

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=PresentSmall
}