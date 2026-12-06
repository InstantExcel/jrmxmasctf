//=============================================================================
// XmasCarriedTree - the tree you see on a flag carrier. Local-only visual
// (spawned on every client by XmasTree), centred on the carrier's hitbox and
// raised by XmasTree.CarriedOffset. The carrier doesn't see it in first person.
//=============================================================================
class XmasCarriedTree extends Actor;

var CTFFlag Flag;
var Pawn    Carrier;
var vector  Offset;

simulated function Setup(CTFFlag F, Pawn P)
{
	Flag = F;
	Carrier = P;
	Offset = class'XmasTree'.default.CarriedOffset;

	Mesh = F.Mesh;
	DrawScale = class'XmasTree'.default.CarriedScale;
	MultiSkins[0] = F.MultiSkins[0];
	Texture = F.Texture;               // env-map texture (slot 1)
	MultiSkins[2] = F.MultiSkins[2];
	LoopAnim('Wind', 1.0);
	SetLocation(P.Location + Offset);
}

simulated event Tick(float DeltaTime)
{
	if ( Flag == None || Flag.bDeleteMe || !Flag.bHeld
		|| Carrier == None || Carrier.bDeleteMe || Carrier.Health <= 0 )
	{
		Destroy();
		return;
	}
	SetLocation(Carrier.Location + Offset);
}

defaultproperties
{
	DrawType=DT_Mesh
	RemoteRole=ROLE_None
	bStatic=False
	Physics=PHYS_None
	bCollideActors=False
	bCollideWorld=False
	bBlockActors=False
	bBlockPlayers=False
	bOwnerNoSee=True
	bUnlit=False
	AmbientGlow=0
	LODBias=3.000000
}
