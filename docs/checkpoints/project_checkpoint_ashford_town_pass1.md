# Ashford Starting Town Expansion & Living NPCs Pass 1

**Status:** IMPLEMENTED -- headless validation passed -- visual playtest pending  
**Date:** 2026-12-18  
**Engine:** Godot 4.6 - GDScript  

**Agent entry:** [`PROJECT_STATE.md`](../PROJECT_STATE.md)  
**Level notes:** [`ashford_town.md`](../level/ashford_town.md)  
**World constitution:** [`world_design_framework.md`](../design/world_design_framework.md)

---

## Objective

Expand the existing Ashford graybox into a larger inhabited starting town with recognizable districts, solid residents, and purposeful routines.

---

## What was implemented

- Town footprint expanded well beyond the original seven-house graybox.
- 28 structures across market, commercial, workshop, residential, agricultural, and gate districts.
- Player home with a dragon resting patch in the southwest yard.
- Watchtower, palisade, forest edge, rocks, and a west stream as readable boundaries.
- 18 solid NPCs on a dedicated physics layer, with Godot navigation, work/idle/rest states, and stuck recovery.
- Townspeople now use the same outlined rig language as the rider and enemies, with occupation tools and work motion.
- Buildings are y-sorted structures with foundations, framed walls, distinct roofs, windows, chimneys, and occupation props.
- Ground uses generated grass, dirt, cobble, and soil textures. Chimneys, forge, and fountain use particles. Forge, tower, fountain, home, and inn use local lights.
- Ambient dialogue with chance, cooldown, and a single nearby bubble.
- Intentional talk on existing **E** interact, with facing and range checks.
- Placeholder town audio reused from the existing catalog.
- Dragon remains on its original collision mask so townspeople do not trap it.

---

## Decisions

- **E interact, not attack.** Attack remains combat. `E` is already the project's interaction key for dragon revive.
- **No permanent player-home lore.** The house is visually distinct and future-ready, without new family or backstory.
- **No shop, quest, or interior systems** in this pass.
- **Placeholder audio only.** Town events reuse existing WAVs on the Ambient bus.

---

## Validation

| Check | Method | Result |
|---|---|---|
| Scene loads, 28 buildings, 18 NPCs | Headless `tools/validate_ashford_town.gd` | PASS |
| Player spawns at home; mask includes NPC layer | Headless | PASS |
| Dragon mask excludes NPC layer | Headless | PASS |
| At least 4 NPCs moved during the observation window | Headless | PASS |
| Navigation region, effects, and y-sorted buildings present | Headless | PASS |
| Waypoint references and spawn clearance | Headless | PASS |
| Walk every district, talk, collision feel, dragon pathing | Manual playtest | **Pending** |

Do not treat visual acceptance criteria as passed until a player walkthrough is done.

---

## Known limitations

- Buildings and props are still drawn in the project's procedural 2D style, not unique painted sprites.
- NPC work is readable motion and props, not full animation sets.
- No day/night schedule or economy.
- Interiors are not enterable.
- Town audio is placeholder reuse, not recorded ambience.

---

## Next pass

Manual first-visit playtest of Ashford, then any identity, congestion, or navigation corrections found there. Cinderwatch first-visit playtest remains pending on this branch.
