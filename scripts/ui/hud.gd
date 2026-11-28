extends CanvasLayer
## Touch-first HUD. Left stick is gesture-based; buttons on right issue actions.
signal action_requested(action_name: String)

var message_label: Label
var stats_label: Label
var joystick_touch_id := -1
var joystick_radius := 60.0
var driving := false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    var root := Control.new()
    root.process_mode = Node.PROCESS_MODE_ALWAYS
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(root)

    message_label = Label.new()
    message_label.position = Vector2(16, 10)
    message_label.add_theme_font_size_override("font_size", 18)
    message_label.add_theme_color_override("font_color", Color.WHITE)
    root.add_child(message_label)

    stats_label = Label.new()
    stats_label.position = Vector2(16, 40)
    stats_label.add_theme_font_size_override("font_size", 15)
    stats_label.add_theme_color_override("font_color", Color("#f2e7ce"))
    root.add_child(stats_label)

    _add_action_button(root, "ENTER", Vector2(-128, -164), "interact")
    _add_action_button(root, "ACTION", Vector2(-128, -110), "fire")
    _add_hold_button(root, "GAS", Vector2(-128, -56), "accelerate")
    _add_hold_button(root, "BRAKE", Vector2(-250, -56), "brake")
    _add_hold_button(root, "LEFT", Vector2(-250, -110), "steer_left")
    _add_hold_button(root, "RIGHT", Vector2(-250, -164), "steer_right")
    _add_action_button(root, "SAVE", Vector2(-128, -218), "save")
    _add_action_button(root, "LOAD", Vector2(-250, -218), "load")
    _add_action_button(root, "PAUSE", Vector2(-372, -218), "pause")

func _add_action_button(root: Control, title: String, offset: Vector2, action_name: String) -> void:
    var button := Button.new()
    button.text = title
    button.size = Vector2(108, 46)
    button.position = get_viewport().get_visible_rect().size + offset
    button.pressed.connect(func(): action_requested.emit(action_name))
    root.add_child(button)

func _add_hold_button(root: Control, title: String, offset: Vector2, action_name: String) -> void:
    var button := Button.new()
    button.text = title
    button.size = Vector2(108, 46)
    button.position = get_viewport().get_visible_rect().size + offset
    button.button_down.connect(func(): Input.action_press(action_name))
    button.button_up.connect(func(): Input.action_release(action_name))
    root.add_child(button)

func set_message(value: String) -> void:
    if is_instance_valid(message_label):
        message_label.text = value

func update_stats(hp: float, cash: int, wanted: int, mission: int, is_driving: bool) -> void:
    driving = is_driving
    if is_instance_valid(stats_label):
        stats_label.text = "HP %d   CASH $%d   WANTED %d/5   TASK %d   %s" % [
            int(hp), cash, wanted, mission, "DRIVING" if driving else "ON FOOT"
        ]

func _input(event: InputEvent) -> void:
    var viewport_size := get_viewport().get_visible_rect().size
    var center := Vector2(112, viewport_size.y - 112)
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x < viewport_size.x * 0.42 and event.position.y > viewport_size.y * 0.50:
            joystick_touch_id = event.index
            _update_stick(event.position, center)
        elif not event.pressed and event.index == joystick_touch_id:
            joystick_touch_id = -1
            _apply_stick(Vector2.ZERO)
    elif event is InputEventScreenDrag and event.index == joystick_touch_id:
        _update_stick(event.position, center)

func _update_stick(pos: Vector2, center: Vector2) -> void:
    _apply_stick((pos - center).limit_length(joystick_radius) / joystick_radius)

func _apply_stick(value: Vector2) -> void:
    if driving:
        _set_action("steer_left", value.x < -0.22)
        _set_action("steer_right", value.x > 0.22)
        _set_action("accelerate", value.y < -0.22)
        _set_action("brake", value.y > 0.22)
    else:
        _set_action("move_left", value.x < -0.22)
        _set_action("move_right", value.x > 0.22)
        _set_action("move_up", value.y < -0.22)
        _set_action("move_down", value.y > 0.22)

func _set_action(action_name: String, pressed: bool) -> void:
    if pressed and not Input.is_action_pressed(action_name):
        Input.action_press(action_name)
    elif not pressed and Input.is_action_pressed(action_name):
        Input.action_release(action_name)
