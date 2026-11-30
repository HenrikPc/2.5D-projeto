class_name ConditionalNpcDialogue
extends StaticBody3D
## Chooses one set of pages when the player starts talking to this NPC.

enum MatchMode { ALL = 0, ANY = 1 }

@export_group("Default Dialogue")
## Fallback dialogue. Each entry is one page, in reading order.
@export_multiline var default_pages: PackedStringArray = PackedStringArray()

@export_group("Conditional Dialogue")
## Add or load DialogueCondition resources. Empty slots are ignored; no tests means default dialogue.
@export var conditions: Array[DialogueCondition] = []
## All requires every configured condition to pass. Any requires at least one.
@export var match_mode: MatchMode = MatchMode.ALL
## One alternate page per entry. If all entries are blank, the default pages are used.
@export_multiline var alternate_pages: PackedStringArray = PackedStringArray()


func interact(player: MapPlayer) -> void:
	var pages: PackedStringArray = default_pages
	if _matches_rule(GameState):
		for page: String in alternate_pages:
			if not page.strip_edges().is_empty():
				pages = alternate_pages
				break
	player.start_dialogue(pages, self)


func _matches_rule(state: RunGameState) -> bool:
	var has_condition: bool = false
	for condition: DialogueCondition in conditions:
		if condition == null:
			continue
		has_condition = true
		var passed: bool = condition.is_met(state)
		if match_mode == MatchMode.ALL and not passed:
			return false
		if match_mode == MatchMode.ANY and passed:
			return true
	return has_condition and match_mode == MatchMode.ALL
