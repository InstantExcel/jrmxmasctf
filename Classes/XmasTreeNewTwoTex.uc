//=============================================================================
// XmasTreeNewTwoTex.
//=============================================================================
class XmasTreeNewTwoTex expands actor;

#exec MESH IMPORT MESH=TreeNew ANIVFILE=Models\XmasTreeNewTwoTex_a.3d DATAFILE=Models\XmasTreeNewTwoTex_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=TreeNew X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=TreeNew SEQ=ALL    STARTFRAME=0 NUMFRAMES=12 RATE=24
#exec MESH SEQUENCE MESH=TreeNew SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=TreeNew MESH=TreeNew
#exec MESHMAP SCALE MESHMAP=TreeNew X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Lospec500 FILE=Textures\LoSpec500.bmp GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=0 TEXTURE=Lospec500
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=1 TEXTURE=Lospec500

#exec TEXTURE IMPORT NAME=benvmap00 FILE=Textures\benvmap00.bmp GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=benvmap01 FILE=Textures\benvmap01.bmp GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=benvmap02 FILE=Textures\benvmap02.bmp GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=benvmap03 FILE=Textures\benvmap03.bmp GROUP=Skins FLAGS=2

#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=2 TEXTURE=benvmap00
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=3 TEXTURE=benvmap00

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=TreeNew
}