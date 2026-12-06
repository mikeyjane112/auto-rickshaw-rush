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

var segments: Array[Node3D] = []
var speed: float = 0.0


func _ready() -> void:
	# Placeholder segments: flat boxes for the road surface.
	# Real art replaces each segment's mesh with a street
	# section (road, pavements, buildings, stalls).
	for i in SEGMENT_COUNT:
		var segment := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(LANE_WIDTH * 3.0 + 4.0, 0.2, SEGMENT_LENGTH)
		segment.mesh = mesh
		segment.position = Vector3(0, -0.1, -i * SEGMENT_LENGTH)
		add_child(segment)
		segments.append(segment)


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
