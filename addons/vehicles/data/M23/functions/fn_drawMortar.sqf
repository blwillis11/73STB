/*
 * Makes a stand-in mortar for our moves, folded or set up, on this machine only.
 *
 * Arguments:
 * 0: Position ASL <ARRAY>
 *
 * Return Value:
 * Stand-in <OBJECT>
 */
params ["_pos"];
private _shown = createSimpleObject ["STB73_M23_Gurrier", _pos, true];
// A stand-in starts with every part at 0. The legs' own setting is 30/43 at the barrel's rest, see fold_aim in the config
{ _shown animate [_x, 30 / 43, true]; } forEach ((animationNames _shown) select { (toLower _x) find "undo_" == 0 });
_shown animate ["round_drop", 1, true];
{ _shown animate [_x, 1, true]; } forEach ((animationNames _shown) select { (toLower _x) find "round_hide" == 0 });
{ _shown animate [_x, 1, true]; } forEach ((animationNames _shown) select { (toLower _x) find "fold_" == 0 });
_shown
