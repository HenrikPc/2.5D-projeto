class_name DialogueCondition
extends Resource
## A reusable test of the current run's state. It never changes that state.

# These IDs are saved in scenes/resources. Add new IDs without renumbering old ones.
enum ConditionType { VISITED_HOUSE = 0 }

## Visited House is true after the player enters the house in this run.
@export var condition_type: ConditionType = ConditionType.VISITED_HOUSE


func is_met(state: RunGameState) -> bool:
	match condition_type:
		ConditionType.VISITED_HOUSE:
			return state.has_visited_house
		_:
			return false
