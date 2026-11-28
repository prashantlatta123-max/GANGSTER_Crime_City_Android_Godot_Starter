extends Node2D
## Main coordinator for the Android-first vertical slice.
const PlayerSceneScript = preload("res://scripts/player/player.gd")
const VehicleScript = preload("res://scripts/vehicles/vehicle.gd")
const CityScript = preload("res://scripts/world/city_generator.gd")
const MissionManagerScript = preload("res://scripts/missions/mission_manager.gd")
const HUDScript = preload("res://scripts/ui/hud.gd")
const SaveManagerScript = preload("res://scripts/core/save_manager.gd")

var player: CharacterBody2D
var vehicle: CharacterBody2D
var city: Node2D
var missions: Node
var hud: CanvasLayer
var save_manager: Node
var cash := 250
var health := 100.0
var wanted_level := 0
var game_paused := false

func _ready() -> void:
    _configure_input()
    city = CityScript.new()
    add_child(city)

    player = PlayerSceneScript.new()
    player.global_position = Vector2(350, 340)
    add_child(player)

    vehicle = VehicleScript.new()
    vehicle.global_position = Vector2(470, 340)
    add_child(vehicle)
    player.vehicle = vehicle
    vehicle.driver = player

    var camera := Camera2D.new()
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 8.0
    camera.limit_left = 0
    camera.limit_top = 0
    camera.limit_right = int(city.world_size.x)
    camera.limit_bottom = int(city.world_size.y)
    player.add_child(camera)
    camera.make_current()

    missions = MissionManagerScript.new()
    add_child(missions)
    missions.mission_message.connect(_on_mission_message)
    missions.reward_earned.connect(_on_reward)

    hud = HUDScript.new()
    add_child(hud)
    hud.action_requested.connect(_on_hud_action)
    hud.set_message("MISSION 1 • Reach the yellow marker")
    _refresh_hud()

func _process(_delta: float) -> void:
    if Input.is_action_just_pressed("interact"):
        _toggle_vehicle()
    if Input.is_action_just_pressed("pause_game"):
        _toggle_pause()
    if Input.is_action_just_pressed("fire"):
        _fire()
    if missions:
        var pos: Vector2 = vehicle.global_position if player.in_vehicle else player.global_position
        missions.update_player_position(pos)
    _refresh_hud()

func _configure_input() -> void:
    _bind_keys("move_left", [KEY_A, KEY_LEFT])
    _bind_keys("move_right", [KEY_D, KEY_RIGHT])
    _bind_keys("move_up", [KEY_W, KEY_UP])
    _bind_keys("move_down", [KEY_S, KEY_DOWN])
    _bind_keys("accelerate", [KEY_W, KEY_UP])
    _bind_keys("brake", [KEY_S, KEY_DOWN])
    _bind_keys("steer_left", [KEY_A, KEY_LEFT])
    _bind_keys("steer_right", [KEY_D, KEY_RIGHT])
    _bind_keys("sprint", [KEY_SHIFT])
    _bind_keys("interact", [KEY_E])
    _bind_keys("fire", [KEY_SPACE])
    _bind_keys("pause_game", [KEY_ESCAPE])

func _bind_keys(action_name: String, keycodes: Array) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    for keycode in keycodes:
        var event := InputEventKey.new()
        event.physical_keycode = keycode
        InputMap.action_add_event(action_name, event)

func _toggle_vehicle() -> void:
    if player.in_vehicle:
        player.exit_vehicle()
        hud.set_message("Exited vehicle")
    elif player.global_position.distance_to(vehicle.global_position) <= 100.0:
        player.enter_vehicle()
        hud.set_message("Driving • joystick steers, up/down accelerates")
    else:
        hud.set_message("Move closer to the vehicle")

func _fire() -> void:
    if player.in_vehicle:
        hud.set_message("Exit the vehicle to use this action")
        return
    wanted_level = mini(5, wanted_level + 1)
    hud.set_message("Action triggered • wanted level %d" % wanted_level)

func _toggle_pause() -> void:
    game_paused = not game_paused
    get_tree().paused = game_paused
    hud.set_message("Paused" if game_paused else "Resumed")

func _on_hud_action(action_name: String) -> void:
    match action_name:
        "interact": _toggle_vehicle()
        "fire": _fire()
        "save": _save_game()
        "load": _load_game()
        "pause": _toggle_pause()
        "quality": hud.set_message("Quality preset selector is a prototype setting")

func _on_mission_message(message: String) -> void:
    hud.set_message(message)

func _on_reward(amount: int) -> void:
    cash += amount

func _save_game() -> void:
    save_manager = SaveManagerScript.new()
    add_child(save_manager)
    var payload := {
        "player_position": [player.global_position.x, player.global_position.y],
        "vehicle_position": [vehicle.global_position.x, vehicle.global_position.y],
        "cash": cash,
        "health": health,
        "wanted_level": wanted_level,
        "mission_state": missions.get_save_state()
    }
    var ok: bool = save_manager.save_data(payload)
    hud.set_message("Game saved" if ok else "Save failed")
    save_manager.queue_free()

func _load_game() -> void:
    save_manager = SaveManagerScript.new()
    add_child(save_manager)
    var payload: Dictionary = save_manager.load_data()
    if payload.is_empty():
        hud.set_message("No valid save found")
    else:
        var pp: Array = payload.get("player_position", [350.0, 340.0])
        var vp: Array = payload.get("vehicle_position", [470.0, 340.0])
        player.global_position = Vector2(float(pp[0]), float(pp[1]))
        vehicle.global_position = Vector2(float(vp[0]), float(vp[1]))
        cash = int(payload.get("cash", 250))
        health = float(payload.get("health", 100.0))
        wanted_level = int(payload.get("wanted_level", 0))
        missions.load_save_state(payload.get("mission_state", {}))
        hud.set_message("Game loaded")
    save_manager.queue_free()

func _refresh_hud() -> void:
    if is_instance_valid(hud) and is_instance_valid(player):
        hud.update_stats(health, cash, wanted_level, missions.current_mission_number(), player.in_vehicle)
