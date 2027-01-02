# Open work

State on 2026-12-31, at `master` after pull request 43. No pull request was open here before the one that added this file. Tick items off or delete them as they are done.

## Next

- [ ] **Upload the Aux mod** with pull request 43 (motion tracker markers and look, under "Unreleased" in the changelog). Needs the owner's yes.
- [ ] After that upload, look at the tracker in game: the **outline of the optional role symbols** was recolored to the HUD colour and has not been seen in Arma.
- [ ] Work on the moved items (mortars, drop pod, drop bay, AUG A7, HVAP-1, Jackdaw) is tracked in Hannibal Weapon Systems.

- [ ] **GALAHAD's screens:** the ones on Hannibal's monitors (`addons/compats/hannibal/screens`) switch on by themselves with the first Hannibal version that has the addon `HWS_ShipScreens`. None of his screens has been seen in Arma yet; look at the brightness and the place of the picture. New pictures in the look of his moving emotes are planned.

## Fix later

Recon Cloak clipping (the owner: "some small clipping issues, but that can be fixed later"):

- [ ] All hoods, standing: the back of the BR55 shows through the right front. Hood down, standing and aiming: small black hole near the armpit.
- [ ] Base Security, hood up, prone: black strip on the lower edge of the left sleeve.
- [ ] Sharpshooter (a little on Breacher), hood down, prone: the hood creases into the left shoulder, small black gaps.
- [ ] Pads, aiming, and standing with the hood down: pointed corner at the sleeve's lower edge.
- [ ] From measurements only: ODST prone shows more armor than the old cloak; the ECH35/J goes about 2 cm into the lowered hood when looking down; backpacks poke 12 to 18 mm into it.

## Never checked in game

- [ ] Recon Cloak: the shadow fix, the Hood and Camo buttons in the arsenal, backpacks with the hood down, a real respawn, other players on a server.
- [ ] Mod icon in the launcher and arsenal.
- [ ] Dress uniform: the reshaped neck and the chest pocket fix; a second player or late joiner; awards shown from the roster.
- [ ] Aux without Hannibal loaded, and the split since mortars, pod and others moved out.
- [ ] Chemical Warfare PLUS: the function fix passed tests, gas and masks have not been tried in play.
- [ ] Trait selector with several players on a server.
- [ ] ODST Drop: whether the menu remembers picks.

## Questions the owner has not answered

- Should the ODST Drop module use Hannibal's drop pod instead of OPTRE's?
- Should the TCP Warthogs we lack (M68A, M79 rockets) be added to the menus?
- `hws.py configs` lists 554 units, crews and groups that a Zeus can't see. Is that intended?
- "ODST Engineer" exists in the trait selector's code but has no button. Add one?
