# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Main menu background that fades through the unit's pictures.
- Captions, unit name and progress bar on the loading screens.

### Changed

- New splash screen, title and Join Server button, in the style of 73stb.com.
- TCP's own main menu is off by default, so ours shows. It can be switched on in Addon Options.

### Fixed

- "Script not found" box when the game starts.
- Empty ItemInfo classes in our addons that caused a "No entry" box on the main menu.
- The same box when Age of Reclamation or Naval Special Weapons causes it.
- The next "No entry" box, for an empty Single class in the weapons addon.
- The "No entry" box for a Phaelia backpack. Phaelia backpacks and BR55HBs now use existing TCP and Naval Special Weapons items.
- Empty classes in the vehicles, armor, objects and weapons addons that would have caused the next boxes.
- The "No entry" boxes for six empty classes and six missing needle sounds in Age of Reclamation.
- Black gap between the splash screens and dark strip on the map loading screens.

## [1.4.0] - 2026-12-26

### Added

- VT-37X VTOL: two-seater, CAS, EW and CAP versions.
- AUG A7 rifle family with sights, suppressor, lights, grips, launchers, ammo and reloads.
- Dress uniforms and caps, including Navy versions, with name, rank and ribbons.
- TCP HUD squad list with ACE team colors, role symbols and distance, plus friendlies on the motion tracker.
- SORC vest variants.
- Flecktarn in Snow, Arid and Urban.
- M739.
- Pelican resupply Zeus module.
- Custom helmets for unit members.

### Changed

- Refined textures on all unit helmets.
- Urban camo is brighter, and utility covers use it for now.
- The version number has three parts instead of four.

### Fixed

- SORC vests sharing class names with the Standard vests.
- Missing textures on the M43A Aviator vest, custom helmets and utility covers.
- Missing black Sergeant Major rank icon.
