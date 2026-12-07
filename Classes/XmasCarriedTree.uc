//=============================================================================
// XmasCarriedTree - the tree you see on a flag carrier. A local-only visual,
// centred on the carrier's hitbox. The carrier doesn't see it in first person.
//=============================================================================
class XmasCarriedTree extends Actor;

var CTFFlag Flag;
var Pawn    Carrier;
var vector  Offset;

simulated function Setup(CTFFlag F, Pawn P, Mesh M, float S, vector Off)
{
	Flag = F;
	Carrier = P;
	Offset = Off;

	Mesh = M;
	DrawScale = S;
	MultiSkins[0] = F.MultiSkins[0];
	Texture = F.Texture;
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
