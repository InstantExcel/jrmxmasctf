//=============================================================================
// XmasMutator - Christmas CTF (cosmetic only).
//   * new capture sounds   (Red = Bells01, Blue = Bells02)
//   * starts XmasCTF, which paints the flags and bases as trees
// It replaces nothing and overrides no gameplay, so it sits alongside other mods.
//=============================================================================
class XmasMutator extends Mutator;

#exec AUDIO IMPORT FILE=Sounds\CapSoundBells01.wav NAME=CapSoundBells01 GROUP=CTF
#exec AUDIO IMPORT FILE=Sounds\CapSoundBells02.wav NAME=CapSoundBells02 GROUP=CTF


#exec MESH IMPORT MESH=TreeNew ANIVFILE=Models\XmasTreeNewScaled_a.3d DATAFILE=Models\XmasTreeNewScaled_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=TreeNew X=0 Y=0 Z=-192 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=TreeNew SEQ=ALL   STARTFRAME=0 NUMFRAMES=90 RATE=24
#exec MESH SEQUENCE MESH=TreeNew SEQ=Still STARTFRAME=0 NUMFRAMES=2  RATE=24
#exec MESH SEQUENCE MESH=TreeNew SEQ=Wind  STARTFRAME=2 NUMFRAMES=88 RATE=24

#exec MESHMAP NEW MESHMAP=TreeNew MESH=TreeNew
#exec MESHMAP SCALE MESHMAP=TreeNew X=0.1 Y=0.1 Z=0.2
#exec MESH SEQUENCE MESH=TreeNew SEQ=pflag STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec TEXTURE IMPORT NAME=Lospec500 FILE=Textures\LoSpec500.bmp GROUP=Skins


#exec TEXTURE IMPORT NAME=bbd00 FILE=Textures\bbd00.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbd01 FILE=Textures\bbd01.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbd02 FILE=Textures\bbd02.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbd03 FILE=Textures\bbd03.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbd04 FILE=Textures\bbd04.bmp GROUP=Skins

#exec TEXTURE IMPORT NAME=bbl00 FILE=Textures\bbl00.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbl01 FILE=Textures\bbl01.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbl02 FILE=Textures\bbl02.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbl03 FILE=Textures\bbl03.bmp GROUP=Skins
#exec TEXTURE IMPORT NAME=bbl04 FILE=Textures\bbl04.bmp GROUP=Skins


// Slot 0 = tree + star (LoSpec500). Slot 1 = bbl0N, slot 2 = bbd0N (N = team, 04 = no team).
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=0 TEXTURE=Lospec500
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=1 TEXTURE=bbl04
#exec MESHMAP SETTEXTURE MESHMAP=TreeNew NUM=2 TEXTURE=bbd04


var Sound CaptureSoundRed, CaptureSoundBlue;

function PostBeginPlay()
{
    Super.PostBeginPlay();

    AddToPackageMap("XmasMutator");

}

defaultproperties
{
	CaptureSoundRed=Sound'jrmxmasctf.CTF.CapSoundBells01'
	CaptureSoundBlue=Sound'jrmxmasctf.CTF.CapSoundBells02'
}
