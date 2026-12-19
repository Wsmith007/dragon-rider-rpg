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
| Broken Signal Span | The dragon stops at the collapse. The far road is visible, and trail cairns mark both ways around the gap. |
| North shelf and Hearth Grove | The shelf leads into a sheltered rest area. The dragon studies Ember-scar Stone when the rider approaches it. The east opening leads around the occupied Hold and Gate. |
| South ledge and occupied road | The ledge rejoins the road by scavengers. Camp smoke marks Waystation Hold, and a Brute holds Old Watch Gate. |
| Bellkeeper’s Rest | A short side trail leads to a cracked watch bell and its intact rope. |
| Ash Kilns | An occupied switchback with a lower loop around the old firing chambers. |
| Rainwater Cistern | Follow the rim to inspect a basin where rain still gathers. |
| Last Beacon Steps | Climb the final switchback toward the eastern overlook. |
| Ridge Outlook | Reaching the overlook stages a final dragon pause and reveals a distant watchfire. There is no encounter-clear requirement. |

The expanded ridge bounds measure 4,640 × 1,085 world units, roughly 2.6 times the previous bounding area. The title screen uses original illustrated key art and animated embers. The combat report is docked on the right.

The watchtower and sealed high ledge remain landmarks for later visits. Shift+R resets the route feedback, dragon moments, health, and encounter triggers through the existing playtest controls.

## Validation

The Godot 4.8 headless physics check covers player clearance along both routes from the approach to the outlook, the direct span collision, the three dragon moments, and replay reset. An input-driven walk through the normal Cinderwatch shell also reached the outlook via the north shelf and grove. The target editor remains Godot 4.6. A first-visit playtest should judge whether the routes read clearly from the span, whether the quiet and occupied routes feel distinct, and whether the outlook feels like a destination.
