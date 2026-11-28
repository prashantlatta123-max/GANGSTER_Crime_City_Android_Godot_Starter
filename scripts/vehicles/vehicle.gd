extends CharacterBody2D
## Arcade top-down car handling. Tune parameters for the target device/game feel.
var driver: Node2D
var player_controlled := false
var speed := 0.0
var max_forward_speed := 310.0
var max_reverse_speed := 115.0
var acceleration := 460.0
var braking := 680.0
var rolling_friction := 235.0
var steering_rate := 2.35
var damage := 0.0

func _ready() -> void:
    collision_layer = 1
    collision_mask = 1
    var shape := RectangleShape2D.new()
    shape.size = Vector2(52, 28)
    var collider := CollisionShape2D.new()
    collider.shape = shape
    add_child(collider)

func set_player_controlled(value: bool) -> void:
    player_controlled = value
    if not value:
        speed = 0.0
        velocity = Vector2.ZERO

func _physics_process(delta: float) -> void:
    if not player_controlled:
        velocity = Vector2.ZERO
        return
    var throttle := Input.get_axis("brake", "accelerate")
    var steering := Input.get_axis("steer_left", "steer_right")
    if throttle > 0.0:
        speed = move_toward(speed, max_forward_speed * (1.0 - damage * 0.004), acceleration * delta)
    elif throttle < 0.0:
        speed = move_toward(speed, -max_reverse_speed, braking * delta)
    else:
        speed = move_toward(speed, 0.0, rolling_friction * delta)
    var steer_scale := clampf(abs(speed) / 90.0, 0.18, 1.0)
    rotation += steering * steering_rate * steer_scale * delta * (1.0 if speed >= 0.0 else -1.0)
    velocity = Vector2.RIGHT.rotated(rotation) * speed
    move_and_slide()
    if get_slide_collision_count() > 0:
        speed *= -0.12
        damage = minf(100.0, damage + 3.0)

func _draw() -> void:
    draw_rect(Rect2(-28, -15, 56, 30), Color("#b64a3f"))
    draw_rect(Rect2(-11, -11, 23, 22), Color("#91bdc7"))
    draw_rect(Rect2(-25, -18, 12, 5), Color("#17191c"))
    draw_rect(Rect2(13, -18, 12, 5), Color("#17191c"))
    draw_rect(Rect2(-25, 13, 12, 5), Color("#17191c"))
    draw_rect(Rect2(13, 13, 12, 5), Color("#17191c"))
    draw_rect(Rect2(24, -5, 4, 10), Color("#f4d68b"))
