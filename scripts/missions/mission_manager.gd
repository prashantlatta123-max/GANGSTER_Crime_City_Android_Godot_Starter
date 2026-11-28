extends Node
## Simple data-driven waypoint mission chain. Add Resource/JSON definitions for a full campaign.
signal mission_message(message: String)
signal reward_earned(amount: int)

var mission_index := 0
var completed := false
var targets: Array[Vector2] = [
    Vector2(1050, 300),
    Vector2(2100, 1200),
    Vector2(520, 1500)
]
var reward_per_checkpoint := 500

func update_player_position(player_position: Vector2) -> void:
    if completed or mission_index >= targets.size():
        return
    if player_position.distance_to(targets[mission_index]) <= 72.0:
        mission_index += 1
        reward_earned.emit(reward_per_checkpoint)
        if mission_index >= targets.size():
            completed = true
            mission_message.emit("DISTRICT TASKS COMPLETE • +$%d" % reward_per_checkpoint)
        else:
            mission_message.emit("CHECKPOINT COMPLETE • +$%d" % reward_per_checkpoint)

func current_mission_number() -> int:
    return mission_index + 1

func get_save_state() -> Dictionary:
    return {"mission_index": mission_index, "completed": completed}

func load_save_state(data: Dictionary) -> void:
    mission_index = clampi(int(data.get("mission_index", 0)), 0, targets.size())
    completed = bool(data.get("completed", mission_index >= targets.size()))
