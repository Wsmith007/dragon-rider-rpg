# Cinderwatch Ridge -- Graybox Implementation Notes

**Scene (shell):** `res://scenes/world/Cinderwatch_Ridge.tscn`  
**Game root:** `res://scenes/world/CinderwatchRidgeGame.tscn`  
**Brief:** [`representative_area_brief.md`](../design/representative_area_brief.md)  
**Production:** [`exploration_framework.md`](../design/exploration_framework.md)  
**Constitution:** [`world_design_framework.md`](../design/world_design_framework.md)  
**Validation checkpoint:** [`project_checkpoint_cinderwatch_graybox_pass1.md`](../checkpoints/project_checkpoint_cinderwatch_graybox_pass1.md)  

**Status:** The playable first-level pass is ready for a first-visit playtest. The original validation result remains in the checkpoint above.

Launch **Emberbound Playtest → Cinderwatch Ridge**.

## Player route

| Place | What happens |
|---|---|
| Western Approach | Follow the worn signal road through scrub. A scout can ambush the approach. |
| Broken Signal Span | A washout took the bridge deck. Both anchor piers remain visible across the cut, making this the obvious place for a future dragon glide shortcut. |
| Survey Trail and Hearth Grove | Follow cairns north above the ravine head, then descend along its far bank. The grove offers shelter and the Ember-scar Stone. |
| Occupied road | The far road leads by scavengers. Camp smoke marks Waystation Hold, and a Brute guards Old Watch Gate. |
| Bellkeeper’s Rest | A short side trail leads to a cracked watch bell and its intact rope. |
| Ash Kilns | An occupied switchback with a lower loop around the old firing chambers. |
| Rainwater Cistern and south terraces | Follow the rim to inspect the basin, or take the wider route through the old quarry terraces. |
| Last Beacon Steps | Climb the final switchback toward the eastern overlook. |
| Ridge Outlook | Reaching the overlook stages a final dragon pause and reveals a distant watchfire. The lantern arch leads to Second Watch, a compact arrival area with a beacon to inspect. |

The expanded ridge bounds measure 4,640 × 1,720 world units. The title screen uses original illustrated key art and animated embers. The combat report is docked on the right.

The watchtower and sealed high ledge remain landmarks for later visits. Shift+R resets the route feedback, dragon moments, health, and encounter triggers through the existing playtest controls.

## Validation

The Godot 4.8 headless checks cover clearance on the long survey trail and additional quarry loop, a blocked direct bridge crossing, and entry through the lantern arch into Second Watch. The arrival area loads a fresh rider and dragon for transition testing. Carrying health, inventory or encounter state between areas is a separate milestone. The target editor remains Godot 4.6.
