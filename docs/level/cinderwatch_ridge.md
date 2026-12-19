# Cinderwatch Ridge -- Graybox Implementation Notes

**Scene (shell):** `res://scenes/world/Cinderwatch_Ridge.tscn`  
**Game root:** `res://scenes/world/CinderwatchRidgeGame.tscn`  
**Brief:** [`representative_area_brief.md`](../design/representative_area_brief.md)  
**Production:** [`exploration_framework.md`](../design/exploration_framework.md)  
**Constitution:** [`world_design_framework.md`](../design/world_design_framework.md)  
**Validation checkpoint:** [`project_checkpoint_cinderwatch_graybox_pass1.md`](../checkpoints/project_checkpoint_cinderwatch_graybox_pass1.md)  

**Status:** The playable first-level pass is ready for a first-visit playtest. The original validation result remains in the checkpoint above.

Launch **Begin at Ashford**. Ashford is the expanded starting town; see [`ashford_town.md`](./ashford_town.md). The east gate leads to Cinderwatch Ridge, and the lantern arch at Ridge Outlook leads to Second Watch. Each area has a return crossing.

## Player route

| Place | What happens |
|---|---|
| Western Approach | Follow the worn signal road through scrub. A slower Scout can ambush travelers, and an unmarked track through dense foliage leads to a surveyor’s cache. |
| Broken Signal Span | A washout took the bridge deck. The anchor piers and a second cache remain visible across the cut. The far cache is enclosed and reserved for a future glide crossing. |
| Survey Trail and Hearth Grove | Follow cairns north above the ravine head, then descend along its far bank. The grove offers shelter and the Ember-scar Stone. |
| Ashroad Watch | Walk up the marked outside stair to the upper landing. The top-down landing is the future anchor for a first-person lookout. |
| Occupied road | Canvas shelters and crates identify Waystation Hold, with an open apron between the occupiers and the road. A Brute guards Old Watch Gate. |
| Bellkeeper’s Rest | A short side trail leads to a cracked watch bell and its intact rope. |
| Ash Kilns | An occupied switchback with a lower loop around the old firing chambers. |
| Rainwater Cistern and south terraces | Follow the rim to inspect the basin, or take the wider route through the old quarry terraces. |
| Last Beacon Steps | Climb the final switchback toward the eastern overlook. |
| Ridge Outlook | Reaching the overlook stages a final dragon pause and reveals a distant watchfire. The lantern arch leads to Second Watch, a compact arrival area with a beacon to inspect. |

The expanded ridge bounds measure 4,640 × 1,720 world units. The title screen uses original illustrated key art and animated embers. The combat report is docked on the right.

The recovered compass stays claimed while traveling between scenes in the current run. Shift+R resets the route feedback, dragon moments, health, and encounter triggers through the existing playtest controls.

## Validation

The Godot 4.8 headless checks cover clearance on the long survey trail and additional quarry loop, a blocked direct bridge crossing, and entry through the lantern arch into Second Watch. Headless checks also cover the hidden path, tower stair and descent, and round trips between all three areas. Travel places a fresh rider and dragon at the appropriate gate. Persistent health, inventory, and encounter state remain separate from this prototype. The target editor remains Godot 4.6.
