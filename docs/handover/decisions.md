# Decisions and lessons

What the owner decided and what was learned, up to 2026-12-31. Quotes are the owner's words. These are working notes: check the code before relying on a detail.

## Publishing

- Two Workshop mods from this one repository: Armor (`addons/armor` alone, item 3295946793) and Aux (everything else, item 3326671387).
- `tools/publish.py` does one HEMTT build, splits it and uploads both. It signs with the owner's key, which stays out of git. `--dry-run` uploads nothing. Separate change notes: `armor --note ...`, then `aux --last-build --note ...`; leave "Version x" out of the note.
- Uploading needs HEMTT 1.25.0 or later (1.23.0 is too old).
- Before building, check the owner's own copy for unmerged armor changes: one release went out with helmet textures missing.
- After merging `master` into a branch, check that new changelog lines still sit under "Unreleased".
- After an upload, commit the version, the changelog and `.hemtt/published.json`.
- Hannibal is optional for Aux: don't list it as a required Workshop item.
- OokamiJamie's credit for the Recon Cloak must stay on the Armor Workshop page.
- Known build warnings: the two dress uniform models point to four base game files.

## Recon Cloak

- Used and changed with permission from its author, OokamiJamie ([credit](../../CREDITS.md)).
- One shape per shoulder type of the M43/D and M43/A, swapped with the vest; hoods for the ECH55D and Army helmets; separate models for performance. Hood down is switched by an ACE action and an arsenal option.
- Fabric: "military style, maybe even sort of plastic-cloth like hunters or mountain climbers would wear". Colors: Olive, Black, Sand, Arid, Arctic, Urban, Woodland. "dont do tiger".
- "breacher and sharpshooter are not symmetrical and the model should reflect this". Study the shapes of the vest variants and helmets before fitting.
- Code: `addons/armor/CfgGlasses.hpp`, `data/cfg/CloakTypes.hpp` (vests), `CloakHelmets.hpp`, `data/XtdGear.hpp`, `functions/fn_cloakInit.sqf`. A new vest needs an entry in `CloakTypes.hpp` and may match one type only.
- Every shape class goes in `XtdGearInfos` before the plain ones; every new model needs a class in `reconHood/model.cfg`, or its colors don't change.
- Each model has close-up, first person, distance and shadow levels: check all four.
- Drawing `.p3d` files: seen from +z, screen right is -x (older render scripts had left and right swapped).

## Vests and backpacks

- TCP swaps the backpack by vest, using its own list of vest classes. A new vest type needs an entry in `addons/armor/data/cfg/BackpackVests.hpp`.
- A vest must match one type only, or TCP asks for a class that doesn't exist.

## Dress uniforms

- Our own model (not a Workshop pack), in `addons/armor/dress`. Nearly black charcoal cloth, no blue. A white Navy jacket with white, grey or blue trousers; the shoulder wrap is blue with blue trousers, dark otherwise, gold edge.
- One Marine variant (no separate officer one). One cap in the arsenal; it changes with the wearer's branch.
- Ranks and ribbons are swappable planes. Name and rank come from The Cole Protocol (TCP) settings; AI soldiers use Arma's rank.
- Awards come from the unit website's records: run `tools/update_dress_roster.py` before each build. 21 awards, highest top left; a short row goes on top, centered; a gold star per extra award, silver per five, at most four.
- Navy sleeve stripes are for commissioned and warrant officers only, following current U.S. Navy rules (officers a star, warrant officers crossed anchors). No anchors on rank pictures, shoulder boards stay white.
- Officer collar ranks use TCP's gold and silver set; enlisted use the branch's black chevrons. The major and lieutenant colonel leaves are TCP's files, referenced, not copied.
- No cord on Navy uniforms. Use official UNSC emblems, not our own drawings.
- Sleeves smooth, trouser creases tight and sharp, no creases above the belt (they read as smudges). The body must follow Arma's character.
- Fit (January 2027): the owner approved the charcoal uniform's fit in Arma; Navy follows it. Male only, no female version until asked.
- **Leave the collar and the cloth within about 12 mm of it where they are.** Arma's heads have a thicker neck than the body in Arma 3 Samples, so skin shows through if the collar's base moves in. The collar rank pins stay with the collar.
- Fit changes are made in Blender, not by a converter (owner's wish). Navy is tied to the charcoal cloth with a Surface Deform and kept as a shape key. Even out the guide first, or the gold edge ripples; ease off at the sleeve seam, or the panel gets notches. Put only positions and normals back into the `.p3d`, so UVs, weights, selections and the non-visual LODs stay identical. The Blender file with both uniforms is with the owner.
- A uniform replaces the body in Arma, so cloth slightly inside the sample body does not show.
- Cloth has no shine (SMDI green and blue 0); whites about 140, dark cloth about 50 sRGB. Flat dark greys need neutral DXT1 blocks or they blotch.
- If the owner repaints textures in Substance Painter, don't overwrite them by regenerating. The old Painter projects no longer match the models.
- Arma can reset the textures after a headgear or uniform change, so the script re-sends them a few times.

## Menus, trait selector, motion tracker

- Menus should "look like others we have" (the trait selector's look) and be on par with 73stb.com.
- TCP's own main menu is turned off once per profile (`TCP_MAINMENU_ENABLED`). A new menu picture: a 2048x1024 `.paa` in `addons/mainmenu/Textures` and a line in `STB73_menuPictures`.
- A bare `class X;` in CfgWeapons, CfgVehicles or CfgAmmo that no mod defines gives a "No entry ... scope" error box: declare it inside its real parent.
- The trait selector sets ACE levels only, on purpose.
- Motion tracker (`addons/compats/tcp_hud`): friendlies use TCP's own icon and size, so it "looks like part of the natural hud". Role symbols are a setting, off by default.

## GALAHAD

- The 73rd's ship AI: a mint glass orb with two glowing eyes and a tilted gold crown that never touches it. The owner (January 2027): his art is only for the 73rd, so nothing of him goes into Hannibal.
- On screens he looks as in his emotes: a hologram, large in the middle, with his voice as a line at both sides and below him "GALAHAD" and "GHD-092-2", in the gold and light blue of our menu. The owner picked this frame (January 2027). No UNSC symbol, because this repository is public.
- Pictures: `addons/objects/data/galahad`. `galahad_<face>_co.paa` (2048x1024) fills a 16:9 screen with its own texture slot; `briefing_<face>_co.paa` is the sheet of our briefing screen. A new face needs both, and a line in `addons/objects/data/cfg/galahadFaces.hpp`.
- "[73] GALAHAD Screen" works without other mods than Aux needs. The desk, wall, stand and overhead screens are Hannibal's, so they are in `addons/compats/hannibal/screens`, apart from the rest of that compat.

## Units, vehicles and Zeus modules

- Tropic ODSTs wear the Green uniform, armor stays Olive. The separate Tropic uniform was removed by the owner: don't bring it back without asking.
- Air Assault: the Pelican moves 30 to 50 m away after dropping, and the menu picks a direction. Our Warthogs inherit TCP's. Falcons, Stallion and Mule stay out of the menus until tested.
- Jump pack fall protection applies below 5 m/s falling speed (our reading of the request).
- Damage handlers were left out of the 2026-12-27 fixes as risky with ACE.
- Don't "correct" the check in `fn_ThrusterDeAnimate.sqf`: it would blank the Nandao's canopy texture.
- In Arma: `setVectorUp` every frame holds a vehicle in the air; `limitSpeed` can't be lifted, only set high (negative makes helicopters fly backwards); `OPTRE_fnc_MathsTriangulatePos` overwrites the caller's `_pos` (use `STB73_fnc_OffsetPos`); waypoints given to a squad aboard a Pelican count as reached, so give them after they are out.

## Testing

- testkit's code lives in the shared tools in the private repository; don't copy it here. `tests/in_game.sqf` holds the checks: add a case when something breaks.
- A full run in Arma takes about 30 minutes.
- Arma ignores simulated mouse clicks on the owner's PC, so menu buttons need a real click by the owner. A locked PC blocks clicks and filming.
