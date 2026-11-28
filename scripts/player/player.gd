extends CharacterBody2D
## Player controller. Movement is top-down and input-map driven.
var vehicle: CharacterBody2D
var in_vehicle := false
var walk_speed := 190.0
var sprint_speed := 260.0
var facing := Vector2.DOWN
var animation_clock := 0.0

func _ready() -> void:
    collision_layer = 1
    collision_mask = 1
    var shape := CircleShape2D.new()
    shape.radius = 10.0
    var collider := CollisionShape2D.new()
    collider.shape = shape
    add_child(collider)

func _physics_process(delta: float) -> void:
    animation_clock += delta
    if in_vehicle:
        if is_instance_valid(vehicle):
            global_position = vehicle.global_position
        visible = false
        velocity = Vector2.ZERO
        return
    visible = true
    var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
    if direction.length() > 0.04:
        facing = direction.normalized()
    var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
    velocity = direction * speed
    move_and_slide()

func enter_vehicle() -> void:
    if not is_instance_valid(vehicle):
        return
    in_vehicle = true
    collision_layer = 0
    collision_mask = 0
    vehicle.set_player_controlled(true)
    global_position = vehicle.global_position

func exit_vehicle() -> void:
    if not is_instance_valid(vehicle):
        return
    in_vehicle = false
    collision_layer = 1
    collision_mask = 1
    vehicle.set_player_controlled(false)
    global_position = vehicle.global_position + Vector2(46, 0)
    visible = true

func _draw() -> void:
    var bob := sin(animation_clock * 10.0) * 1.2 if velocity.length() > 5.0 else 0.0
    draw_circle(Vector2(0, bob), 11.0, Color("#22272d"))
    draw_circle(Vector2(0, -5 + bob), 6.5, Color("#d3a17a"))
    draw_rect(Rect2(-7, 3 + bob, 14, 13), Color("#416b8d"))
