//=============================================================================
// XmasMutator - Christmas CTF (cosmetic only).
//   * new capture sounds   (Red = Bells01, Blue = Bells02)
//   * starts XmasCTF, which paints the flags and bases as trees
// It replaces nothing and overrides no gameplay, so it sits alongside other mods.
//=============================================================================
class XmasMutator extends Mutator;

#exec AUDIO IMPORT FILE=Sounds\CapSoundBells01.wav NAME=CapSoundBells01 GROUP=CTF
#exec AUDIO IMPORT FILE=Sounds\CapSoundBells02.wav NAME=CapSoundBells02 GROUP=CTF

var Sound CaptureSoundRed, CaptureSoundBlue;

function PostBeginPlay()
{
	local CTFGame CG;
	local XmasCTF X;

	Super.PostBeginPlay();

	// Makes clients download this package (same call Team InstaGib uses for its own).
	AddToPackageMap("jrmxmasctf");

	Log("XmasMutator: started, game is "$Level.Game);

	CG = CTFGame(Level.Game);
	if ( CG == None )
	{
		Log("XmasMutator: not a CTFGame - idle");
		return;                              // not a CTF game: do nothing
	}

	CG.CaptureSound[0] = CaptureSoundRed;    // index = capturing team (swap if reversed)
	CG.CaptureSound[1] = CaptureSoundBlue;

	foreach AllActors(class'XmasCTF', X)
		break;
	if ( X == None )
		Spawn(class'XmasCTF');

	Log("XmasMutator: CTF set-up done on "$Level.Title);
}

defaultproperties
{
	CaptureSoundRed=Sound'jrmxmasctf.CTF.CapSoundBells01'
	CaptureSoundBlue=Sound'jrmxmasctf.CTF.CapSoundBells02'
}
