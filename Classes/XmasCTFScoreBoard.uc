//=============================================================================
// XmasCTFScoreBoard - Replaces the tiny flag carrier icon on the CTF
// scoreboard with the masked Christmas tree icon.
//=============================================================================
class XmasCTFScoreBoard extends UnrealCTFScoreBoard;

function DrawNameAndPing(Canvas Canvas, PlayerReplicationInfo PRI, float XOffset, float YOffset, bool bCompressed)
{
	local Decoration SavedFlag;
	local Texture TreeTex;
	local float IconSize;
	local float MyPosX,MyPosY;

	// Temporarily hide HasFlag so Super.DrawNameAndPing doesn't draw the stock tiny flag
	SavedFlag = PRI.HasFlag;
	PRI.HasFlag = None;

	Super.DrawNameAndPing(Canvas, PRI, XOffset, YOffset, bCompressed);

	PRI.HasFlag = SavedFlag;

	// Draw the masked Christmas tree icon right next to the player's name (at XOffset)
	if ( PRI.HasFlag != None )
	{
		TreeTex = Texture'jrmxmasctf.Icons.jrm_ui_tree_icon';
		if ( TreeTex != None )
		{
			IconSize = 40.0;
			Canvas.DrawColor = WhiteColor;
			Canvas.Style = ERenderStyle.STY_Masked;
			MyPosx=XOffset - IconSize - 4.0;
			MyPosY= YOffset - (IconSize *0.25 ) ;
			MyPosX+=Sin(Level.TimeSeconds*0.45) * (48 / 8);
			MyPosY+=Cos(Level.TimeSeconds*0.5) *  (48 / 6);
			Canvas.SetPos(MyPosX,MyPosY);
			Canvas.DrawTile(TreeTex, IconSize, IconSize, 0.0, 0.0, TreeTex.USize, TreeTex.VSize);
		}
	}
}