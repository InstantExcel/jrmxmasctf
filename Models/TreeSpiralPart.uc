//=============================================================================
// TreeSpiralPart.
//=============================================================================
class TreeSpiralPart expands actor;

#exec MESH IMPORT MESH=Spiral ANIVFILE=Models\TreeSpiralPart_a.3d DATAFILE=Models\TreeSpiralPart_d.3d X=0 Y=0 Z=0 LODSTYLE=10 LODFRAME=0 
#exec MESH ORIGIN MESH=Spiral X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=0

#exec MESH SEQUENCE MESH=Spiral SEQ=ALL    STARTFRAME=0 NUMFRAMES=20 RATE=24
#exec MESH SEQUENCE MESH=Spiral SEQ=Still    STARTFRAME=0 NUMFRAMES=1 RATE=24

#exec MESHMAP NEW MESHMAP=Spiral MESH=Spiral
#exec MESHMAP SCALE MESHMAP=Spiral X=0.1 Y=0.1 Z=0.2

defaultproperties
{
    DrawType=DT_Mesh
    Mesh=Spiral
}