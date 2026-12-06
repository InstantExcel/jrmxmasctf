jrmxmasctf - build steps
1. Copy this folder to  <UT>\jrmxmasctf\  (so Classes\ sits at <UT>\jrmxmasctf\Classes)
2. In <UT>\System\UnrealTournament.ini, under [Editor.EditorEngine], add:
       EditPackages=jrmxmasctf
   (below the existing Botpack line)
3. Delete <UT>\System\jrmxmasctf.u if present, then run:  ucc make
4. Add jrmxmasctf.XmasMutator as a mutator. For servers, also add
       ServerPackages=jrmxmasctf   under [Engine.GameEngine]
   so clients download the meshes, textures and sounds.
5. Uncomment the #exec lines in XmasAssets.uc and the defaultproperties in
   XmasMutator.uc as each asset is finished.
