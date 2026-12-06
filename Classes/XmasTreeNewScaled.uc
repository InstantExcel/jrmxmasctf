//=============================================================================
// XmasTreeNewScaled.
//=============================================================================
class XmasTreeNewScaled expands actor;

#exec MESH IMPORT MESH=TreeNew ANIVFILE=Models\XmasTreeNewScaled_a.3d DATAFILE=Models\XmasTreeNewScaled_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=TreeNew X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=TreeNew SEQ=ALL    STARTFRAME=0 NUMFRAMES=12 RATE=24
#exec MESH SEQUENCE MESH=TreeNew SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=TreeNew MESH=TreeNew
#exec MESHMAP SCALE MESHMAP=TreeNew X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Texture FILE=Textures\Texture.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=0 TEXTURE=Texture

#exec TEXTURE IMPORT NAME=Texture FILE=Textures\Texture.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=1 TEXTURE=Texture

#exec TEXTURE IMPORT NAME=benvmap00.bmp FILE=Textures\benvmap00.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=2 TEXTURE=benvmap00.bmp

#exec TEXTURE IMPORT NAME=benvmap00.bmp FILE=Textures\benvmap00.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=3 TEXTURE=benvmap00.bmp

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=TreeNew
}