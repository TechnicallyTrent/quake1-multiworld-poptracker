# Quake 1 Multiworld – PopTracker pack

A [PopTracker](https://github.com/black-sliver/PopTracker) pack for the Quake 1 world in
[Archipelago](https://archipelago.gg) and MultiworldGG, played with
[Ironwail AP](https://github.com/randomcodegen/ironwail_ap). It covers original Quake
Episodes 1–4 and Episode 5, Dimension of the Past. Mission packs are not included.

Built for `quake.apworld` 1.2.3. A newer apworld that changes the logic or locations may make
the tracker drift until the pack is updated. Tested end to end on MultiworldGG.

> **Unofficial fan project.** Not affiliated with, endorsed by, or sponsored by id Software,
> Bethesda Softworks, ZeniMax Media, Microsoft or MachineGames. "Quake" is a trademark of its
> owner. This pack contains no game files; you need your own copy of Quake to play.

## Screenshots

**Overworld:** every episode at a glance, one pin per level.

![Overworld view showing all five episodes and the hub, with a pin per level](preview_01.png)

**Level map:** E1M1 with a pin per check, the START and EXIT markers, and the coordinate grid.

![E1M1 level map with check pins, START and EXIT markers, and coordinate grid](preview_02.png)

## Install
1. Download `quake1_multiworld_poptracker-<version>.zip` from the
   [Releases](../../releases) page.
2. Put the zip in PopTracker's `packs` folder (no need to unzip it).
3. In PopTracker, load **Quake 1 Multiworld (Episodes 1-5)**.

Requires PopTracker 0.26.0 or newer.

## Testing status

| | Tested | Untested |
| --- | --- | --- |
| **Server** | MultiworldGG | Archipelago |
| **Episodes** | Episodes 1–4 | Episode 5 (Dimension of the Past) |

Episodes 1–4 were played through a full seed on MultiworldGG. Archipelago and Episode 5 should
work, since they use the same apworld (1.2.3) and the same tracker logic, but they haven't been
played end to end yet. Please open an issue if you find a problem.

## Use
Click **AP** and connect with your server address and slot name. The pack:
- tracks the items you receive and the checks you have done;
- hides levels and checks that aren't in your seed;
- applies your yaml's logic difficulty, heal scaling, skill and unlock options;
- shows your Exit / Secret / Boss goal counts.

It supports slots with basegame `quake` (Episodes 1–4) or `dopa` (Episode 5). Slots that use
an expansion basegame aren't covered.


## Maps
- **Overworld** – Episodes 1–5 and Hub & Finales as a 3×2 grid, one pin per level.
- **Episode N** – a tab per level, each with a top-down map of the level and one pin per check
  at the item's real position. "All Kills" has no position and sits at the top right.
- **START** (blue) marks the player spawn; **EXIT → ExMy** (orange) and **SECRET EXIT → ExMy**
  (purple) mark the level exits.
- The coordinate grid uses Quake world units. Type `viewpos` in the console to find your
  position on the map.

Pin colours: green = in logic, yellow = possible only with harder logic than your yaml
(a sequence break), red = out of logic.

## Credits
- **Logic and location data** are translated from the Quake 1 apworld by rand(0)
  ([Ironwail AP](https://github.com/randomcodegen/ironwail_ap) `quake.apworld`, world_version
  1.2.3, as bundled with MultiworldGG), used under the MIT License.
  See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- **Layout** follows the style of the Doom 1993 and Heretic Archipelago trackers. No code or
  images were taken from them.
- **Level maps** are top-down renders of the level geometry of Quake and Dimension of the Past
  by id Software / MachineGames. They are included as fan-made reference material.
- **Overworld art** by Trent.

## License
The pack's own code, layouts and icons are released under the MIT License (see
[LICENSE](LICENSE)). That license does not cover id Software's game content or the
third-party material listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
