//=============================================================================
// xmaspressiebig.
//=============================================================================
class xmaspressiebig expands actor;

#exec MESH IMPORT MESH=PresentLarge ANIVFILE=Models\xmaspressiebig_a.3d DATAFILE=Models\xmaspressiebig_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=PresentLarge X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=PresentLarge SEQ=ALL    STARTFRAME=0 NUMFRAMES=12 RATE=24
#exec MESH SEQUENCE MESH=PresentLarge SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=PresentLarge MESH=PresentLarge
#exec MESHMAP SCALE MESHMAP=PresentLarge X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Texture FILE=Textures\Texture.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=PresentLarge NUM=0 TEXTURE=Texture

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=PresentLarge
}