# Ashford -- Starting Town Implementation Notes

**Scene (shell):** `res://scenes/world/AshfordTown.tscn`  
**Game root:** `res://scenes/world/AshfordTownGame.tscn`  
**Constitution:** [`world_design_framework.md`](../design/world_design_framework.md)  
**Production:** [`exploration_framework.md`](../design/exploration_framework.md)  
**Checkpoint:** [`project_checkpoint_ashford_town_pass1.md`](../checkpoints/project_checkpoint_ashford_town_pass1.md)

**Status:** Pass 1 implemented, then visually upgraded. Headless checks passed. Visual / first-visit playtest pending.

Launch **Begin at Ashford**. The player starts at the southwest home yard. The east gate leads to Cinderwatch Ridge. Returning from the ridge places the pair just inside that gate.

## Districts

| District | What is there |
|---|---|
| Market square | Circular cobbled gathering ground, fountain, stalls, benches, noticeboard, crates and sacks |
| Commercial | Butcher, baker, general goods, herbalist, tailor, inn, produce shop facing the square |
| Workshop | Blacksmith, carpenter, leatherworker with occupation props |
| Residential | Player home plus eleven varied houses, yards, and connecting lanes |
| Agriculture | Crop fields, farmhouses, barns, granary, chicken coop, livestock pen |
| Gate / outskirts | Watchtower, palisade, forest edge, rocks, west stream |

## Counts

- **Structures:** 28
- **Residents:** 18 (including one child)
- **Livestock:** 4 chickens, 1 cow

## Interaction

Town talk uses the existing **E** `interact` action. Dragon revive still takes priority while the dragon is knocked out. Attack input is unchanged.

## Related files

- `scripts/world/ashford_town.gd`
- `scripts/town/ashford_layout.gd`
- `scripts/town/ashford_art.gd`
- `scripts/town/ashford_building.gd`
- `scripts/town/ashford_tree.gd`
- `scripts/town/ashford_fx.gd`
- `scripts/town/ashford_nav.gd`
- `scripts/town/town_npc_catalog.gd`
- `scripts/town/town_npc.gd`
- `scripts/town/town_npc_art.gd`
- `scripts/town/town_life.gd`
- `scripts/town/town_chicken.gd`
- `scripts/town/town_cow.gd`
