//=============================================================================
// XmasAssets.uc - holds the #exec imports for the package.
// Everything is commented out so the package compiles before you have assets.
// Uncomment each block as you finish the matching file.
//=============================================================================
class XmasAssets extends Object;

// ---- MESHES (Models\ folder: export from your 3D tool as _a.3d / _d.3d) ----
//#exec MESH IMPORT MESH=XmasTree ANIVFILE=MODELS\XmasTree_a.3d DATAFILE=MODELS\XmasTree_d.3d X=0 Y=0 Z=0
//#exec MESH ORIGIN MESH=XmasTree X=0 Y=0 Z=0 YAW=64
//#exec MESH SEQUENCE MESH=XmasTree SEQ=All   STARTFRAME=0 NUMFRAMES=1
//#exec MESH SEQUENCE MESH=XmasTree SEQ=Still STARTFRAME=0 NUMFRAMES=1
//#exec MESHMAP NEW   MESHMAP=XmasTree MESH=XmasTree
//#exec MESHMAP SCALE MESHMAP=XmasTree X=0.1 Y=0.1 Z=0.2

// :: Christmas Treeeeeeeeeeeeee :: 

#exec MESH IMPORT MESH=Tree ANIVFILE=Models\xmastree_a.3d DATAFILE=Models\xmastree_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=Tree X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=Tree SEQ=ALL    STARTFRAME=0 NUMFRAMES=0 RATE=24
#exec MESH SEQUENCE MESH=Tree SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=Tree MESH=Tree
#exec MESHMAP SCALE MESHMAP=Tree X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Texture FILE=Textures\Texture.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=Tree NUM=0 TEXTURE=Texture

// :: HealtPack/ Multi-Present:: 

#exec MESH IMPORT MESH=PresentBig ANIVFILE=Models\xmaspressiesmall_a.3d DATAFILE=Models\xmaspressiesmall_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=PresentBig X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=PresentBig SEQ=ALL    STARTFRAME=0 NUMFRAMES=0 RATE=24
#exec MESH SEQUENCE MESH=PresentBig SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=PresentBig MESH=PresentBig
#exec MESHMAP SCALE MESHMAP=PresentBig X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Texture FILE=Textures\Texture.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=PresentBig NUM=0 TEXTURE=Texture

// :: Medbox / Single Present:: 

#exec MESH IMPORT MESH=PresentSmall ANIVFILE=Models\xmaspressiebig_a.3d DATAFILE=Models\xmaspressiebig_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=PresentSmall X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=PresentSmall SEQ=ALL    STARTFRAME=0 NUMFRAMES=0 RATE=24
#exec MESH SEQUENCE MESH=PresentSmall SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=PresentSmall MESH=PresentSmall
#exec MESHMAP SCALE MESHMAP=PresentSmall X=0.1 Y=0.1 Z=0.2

// :: Health Vial / Candy Cane :: 
#exec MESH IMPORT MESH=Cane ANIVFILE=Models\candycane_a.3d DATAFILE=Models\candycane_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=Cane X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=Cane SEQ=ALL    STARTFRAME=0 NUMFRAMES=0 RATE=24
#exec MESH SEQUENCE MESH=Cane SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=Cane MESH=Cane
#exec MESHMAP SCALE MESHMAP=Cane X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=Texture FILE=Textures\Texture.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=Cane NUM=0 TEXTURE=Texture

//#exec TEXTURE IMPORT NAME=Texture FILE=Textures\Texture.PCX GROUP=Skins FLAGS=2
//#exec MESHMAP SETTEXTURE MESHMAP=Tree NUM=0 TEXTURE=Texture



// Repeat the same block for: XmasFlag, XmasFlagBase, XmasVial, XmasMedBox, XmasHealthPack

// ---- TEXTURES (Textures\ folder: 256x256 8-bit .pcx) ----
//#exec TEXTURE IMPORT NAME=TreeNeutral FILE=TEXTURES\TreeNeutral.pcx GROUP=Skins
//#exec TEXTURE IMPORT NAME=TreeRed     FILE=TEXTURES\TreeRed.pcx     GROUP=Skins
//#exec TEXTURE IMPORT NAME=TreeBlue    FILE=TEXTURES\TreeBlue.pcx    GROUP=Skins
//#exec TEXTURE IMPORT NAME=TreeGreen   FILE=TEXTURES\TreeGreen.pcx   GROUP=Skins
//#exec TEXTURE IMPORT NAME=TreeGold    FILE=TEXTURES\TreeGold.pcx    GROUP=Skins
//#exec MESHMAP SETTEXTURE MESHMAP=XmasTree NUM=0 TEXTURE=TreeNeutral

// ---- SOUNDS (Sounds\ folder: 22050/44100Hz 16-bit mono .wav) ----

#exec AUDIO IMPORT FILE=SOUNDS\CapSoundBells01.wav	NAME=CapSoundBells01 GROUP=CTF
#exec AUDIO IMPORT FILE=SOUNDS\CapSoundBells02.wav	NAME=CapSoundBells02 GROUP=CTF
#exec AUDIO IMPORT FILE=SOUNDS\jrmctrltake01.wav	NAME=jrmctrltake01 GROUP=CTF
#exec AUDIO IMPORT FILE=SOUNDS\HealthGrab01.wav		NAME=HealthGrab01 GROUP=CTF
#exec AUDIO IMPORT FILE=SOUNDS\HealthGrab02.wav		NAME=HealthGrab02 GROUP=CTF
#exec AUDIO IMPORT FILE=SOUNDS\HealthGrab03.wav		NAME=HealthGrab03 GROUP=CTF

//#exec AUDIO IMPORT FILE=SOUNDS\FlagCapture.wav NAME=FlagCapture GROUP=CTF
//#exec AUDIO IMPORT FILE=SOUNDS\FlagAlarm.wav   NAME=FlagAlarm   GROUP=CTF
//#exec AUDIO IMPORT FILE=SOUNDS\FlagReturn.wav  NAME=FlagReturn  GROUP=CTF
//#exec AUDIO IMPORT FILE=SOUNDS\TreeCapture.wav NAME=TreeCapture GROUP=Dom
//#exec AUDIO IMPORT FILE=SOUNDS\VialPickup.wav  NAME=VialPickup  GROUP=Health
//#exec AUDIO IMPORT FILE=SOUNDS\MedBoxPickup.wav  NAME=MedBoxPickup  GROUP=Health
//#exec AUDIO IMPORT FILE=SOUNDS\HealthPackPickup.wav NAME=HealthPackPickup GROUP=Health

defaultproperties
{
}
