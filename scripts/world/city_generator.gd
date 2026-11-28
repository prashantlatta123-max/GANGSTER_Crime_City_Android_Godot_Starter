extends Node2D
## Procedural placeholder district. Replace with original authored tilemaps/art for production.
var world_size := Vector2(2600, 1900)
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.seed = 240619
    _draw_roads()
    _draw_buildings()

func _draw_roads() -> void:
    var ground := ColorRect.new()
    ground.position = Vector2.ZERO
    ground.size = world_size
    ground.color = Color("#65705a")
    ground.z_index = -30
    add_child(ground)
    var roads := Node2D.new()
    roads.z_index = -20
    add_child(roads)
    for x in range(0, int(world_size.x), 520):
        _add_road(roads, Vector2(x, 0), Vector2(138, world_size.y))
        _add_marking(roads, Vector2(x + 68, 0), Vector2(3, world_size.y))
    for y in range(0, int(world_size.y), 470):
        _add_road(roads, Vector2(0, y), Vector2(world_size.x, 132))
        _add_marking(roads, Vector2(0, y + 65), Vector2(world_size.x, 3))

func _add_road(parent: Node2D, pos: Vector2, size: Vector2) -> void:
    var road := ColorRect.new()
    road.position = pos
    road.size = size
    road.color = Color("#34393c")
    parent.add_child(road)

func _add_marking(parent: Node2D, pos: Vector2, size: Vector2) -> void:
    var mark := ColorRect.new()
    mark.position = pos
    mark.size = size
    mark.color = Color("#d0c078")
    parent.add_child(mark)

func _draw_buildings() -> void:
    for x in range(4):
        for y in range(4):
            var block := StaticBody2D.new()
            block.position = Vector2(x * 520 + 290, y * 470 + 300)
            var collision := CollisionShape2D.new()
            var shape := RectangleShape2D.new()
            shape.size = Vector2(270, 230)
            collision.shape = shape
            block.add_child(collision)
            var visual := Polygon2D.new()
            visual.polygon = PackedVector2Array([
                Vector2(-135,-115), Vector2(135,-115),
                Vector2(135,115), Vector2(-135,115)
            ])
            visual.color = [Color("#8b8173"), Color("#777f79"), Color("#9a8b76"), Color("#77716d")][(x+y)%4]
            block.add_child(visual)
            block.z_index = -5
            add_child(block)
