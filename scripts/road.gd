class_name EndlessRoad
extends Node3D
## Endless road: recycled segments.
##
## The rickshaw stays near z = 0 and the world moves towards
## it. Road segments are a fixed pool: when a segment passes
## behind the camera it is moved back to the front, so the
## road is endless without spawning infinite nodes.
## Terrain3D is NOT used here in v1 — a runner needs a long
## corridor, not 65 km of open terrain. If the 3D version
## ever needs real landscape, that decision is documented in
## docs/THIRD_PARTY_REPOS.md, section 2.

const SEGMENT_LENGTH: float = 20.0
const SEGMENT_COUNT: int = 8
const LANE_WIDTH: float = 3.0

## Road + backdrop art — regenerated flat sprites
## (assets/sprites/*.svg, see assets/README.md). The road tile
## textures each segment; the route backdrop is one big
## unshaded quad far down the road, swapped per route.
const ROAD_TEXTURE: Texture2D = preload("res://assets/sprites/road-tile.svg")
const ROUTE_BACKDROPS: Dictionary = {
	"marine_drive": preload("res://assets/sprites/bg-marine-drive.svg"),
	"old_delhi": preload("res://assets/sprites/bg-old-delhi.svg"),
	"chennai_beach": preload("res://assets/sprites/bg-chennai-beach.svg"),
	"jaipur_pink": preload("res://assets/sprites/bg-jaipur-pink.svg"),
}

var segments: Array[Node3D] = []
var speed: float = 0.0
var _backdrop: MeshInstance3D


func _ready() -> void:
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_texture = ROAD_TEXTURE
	for i in SEGMENT_COUNT:
		var segment := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(LANE_WIDTH * 3.0 + 4.0, 0.2, SEGMENT_LENGTH)
		mesh.material = road_mat
		segment.mesh = mesh
		segment.position = Vector3(0, -0.1, -i * SEGMENT_LENGTH)
		add_child(segment)
		segments.append(segment)
	set_route("marine_drive")


## Swap the city backdrop (route ids from data/routes.json).
func set_route(route_id: String) -> void:
	if not ROUTE_BACKDROPS.has(route_id):
		return
	if _backdrop != null:
		_backdrop.queue_free()
	_backdrop = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(140.0, 70.0)
	_backdrop.mesh = quad
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = ROUTE_BACKDROPS[route_id]
	_backdrop.material_override = mat
	_backdrop.position = Vector3(0, 12.0, -150.0)
	add_child(_backdrop)


func _process(delta: float) -> void:
	if speed <= 0.0:
		return
	for segment in segments:
		segment.position.z += speed * delta
		if segment.position.z > SEGMENT_LENGTH:
			# Recycle: move it to the front of the road.
			segment.position.z -= SEGMENT_LENGTH * SEGMENT_COUNT


func set_speed(new_speed: float) -> void:
	speed = new_speed
