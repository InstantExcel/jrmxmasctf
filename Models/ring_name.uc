//=============================================================================
// ring_name.
//=============================================================================
class ring_name expands actor;

#exec MESH IMPORT MESH=Cylinder ANIVFILE=Models\ring_name_a.3d DATAFILE=Models\ring_name_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=Cylinder X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=Cylinder SEQ=ALL    STARTFRAME=0 NUMFRAMES=2 RATE=24
#exec MESH SEQUENCE MESH=Cylinder SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=Cylinder MESH=Cylinder
#exec MESHMAP SCALE MESHMAP=Cylinder X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=ringbg00.bmp FILE=Textures\ringbg00.PCX GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=Cylinder NUM=0 TEXTURE=ringbg00.bmp

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=Cylinder
}