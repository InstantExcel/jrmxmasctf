//=============================================================================
// bauble_drop.
//=============================================================================
class xmas_bauble expands UT_Grenade;

var int TeamSkinIdx;
var int AppliedSkinIdx;

#exec MESH IMPORT MESH=BaubleDrop ANIVFILE=Models\bauble_drop_a.3d DATAFILE=Models\bauble_drop_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=BaubleDrop X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=BaubleDrop SEQ=ALL    STARTFRAME=0 NUMFRAMES=2 RATE=24
#exec MESH SEQUENCE MESH=BaubleDrop SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=BaubleDrop MESH=BaubleDrop
#exec MESHMAP SCALE MESHMAP=BaubleDrop X=0.1 Y=0.1 Z=0.2

#exec MESHMAP SETTEXTURE MESHMAP=MyNewTree NUM=0 TEXTURE=newtree

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=BaubleDrop
}