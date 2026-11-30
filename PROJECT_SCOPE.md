# Pokesword — Project Scope

## Game vision

Pokesword is a 2.5D RPG built in Godot. The player explores the world and meets its inhabitants. The current design direction connects collectible spirits, swords, and forges. How the player obtains a spirit and how it becomes associated with a sword are still open design questions.

## Current foundation

The developer reports that player movement, camera follow, and collisions are working. Before changing any of these, check the existing Godot scenes, scripts, and input actions to see how they work together.

The first playable interaction is the trail sign north of the spawn in `mapa.tscn`. Press E while facing it within reach to read its configured pages. The player keeps their facing direction when stopped and calls `interact(player)` on the first object hit in front of them if it implements that method.

While the player stays near the sign, E advances one page or closes the box after the final page. Walking beyond the player's `dialogue_exit_distance` (2 m by default) closes the box without another press; returning and interacting starts on page one. Interactables opt into distance-based closing with `player.start_dialogue(pages, self)`. On the trail sign, `message` is the first page and `additional_pages` holds any continuation.

In `mapa.tscn`, select `InteractionMessage` to tune **Box Layout** (minimum/maximum width, height, bottom margin) and **Typography** (font, size, word spacing). **Editor Preview → Show Preview** displays sample text in the 2D editor only. The box widens before wrapping; if an authored page is too long for the available space, E reveals the remaining lines before moving to the next page.

The front door of `house` in `mapa.tscn` leads to `interior.tscn` when the player walks forward (W) at the threshold. Inside, walk down (S) into the south-wall doorway to return to `mapa.tscn`; no reverse step or action key is needed. A door's local -Z points through the wall, and its narrow trigger straddles the walkable face. Set `Destination Scene` and `Destination Arrival` on each door. The latter names a scene-unique Marker3D under the receiving door (`InteriorArrival` or `HouseArrival`). Put the marker just clear of the threshold: the player appears there facing from the door toward the marker before the fade reveals the scene.

Doors use `SceneTransition.travel_to(destination)` to fade to black before swapping scenes and reveal the destination afterward. Edit **Transition Duration** on the root of `ui/scene_transition.tscn` to set the total fade time (default 0.5 seconds; 0 disables the fade).

`GameState.has_visited_house` is a run-only flag. It starts false, becomes true when `interior.tscn` is ready with the player inside, and stays true after returning to the map. Approaching the house or talking to the NPC does not set it.

The NPC in `mapa.tscn` says “Hello Friend!” and “Enter the house, friend.” before that visit. Afterward, a new conversation starts with “Welcome back! What did you think of the house?” The trail sign has its own independent dialogue.

To author the NPC, select `npc/StaticBody3D` in the Inspector. **Default Dialogue → Default Pages** and **Conditional Dialogue → Alternate Pages** are ordered lists. Under **Conditional Dialogue → Conditions**, add `DialogueCondition` entries and choose each **Condition Type** (currently **Visited House**). **Match Mode** chooses **All** or **Any**. A new conversation uses the default pages if no conditions are set, the rule fails, or the alternate list contains no nonblank text.

## Proposed next milestone — the first NPC interaction

Give the player one character they can approach and talk to. A single test NPC and one line of text are enough to test the interaction in a playable scene.

| In-game check | Expected result |
| --- | --- |
| Approach the NPC, face them, and press the interaction button once. | The NPC's line appears once. |
| Press the interaction button outside the NPC's reach. | The NPC does not respond. |
| Finish the exchange and walk away. | Movement, camera follow, and collisions still work as before. |

## Future tools and systems

| Item | Intended use | Planning status |
| --- | --- | --- |
| NPC editor | Give a designer one place to configure a character, including what the character says when approached. | Planned tool. Its fields and interface are open. |
| NPC movement routines | Let a designer specify where a particular NPC goes and in what order. | Under consideration. The choice between a dedicated editor and a section of the NPC editor is open. |
| Game state | Track facts that affect play. | The house visit is tracked in memory and is available as the Visited House dialogue condition. No other state flags or persistent saves are implemented. |
| Event engine | Run authored actions when a gameplay condition is met. For example, finishing a conversation could cause an NPC to move. | Possible runtime system. The first event that needs it has yet to be chosen. |

## Open gameplay decisions

- What does the player do at a forge to obtain or bond with a spirit?
- Does the spirit become a sword or inhabit a blade? If it needs a blade, how does the player obtain one?

## Using this file with Codex

Use the current request to determine what to implement. The proposed milestone, future tools, and examples provide planning context. For example, a request to build the first NPC interaction can be completed with one NPC and one line of text. Work on the NPC editor begins when a task calls for it.

Update the current foundation after a feature works in the game. When a design question is settled, record the decision in the relevant section.
