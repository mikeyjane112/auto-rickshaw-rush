class_name TrafficVehicle
extends CharacterBody3D
## One traffic vehicle (car / bus / bike) or pedestrian.
##
## Vehicles drive towards the player at their own speed and
## are removed when they pass behind the camera. Pedestrians
## use Godot's built-in NavigationAgent3D to cross the road —
## Godot bakes the navmesh with Recast internally, so there
## is no Recast repo to clone. See docs/THIRD_PARTY_REPOS.md.
##
## Near-miss detection lives here: when a vehicle passes the
## rickshaw's z without a crash and within NEAR_MISS_DISTANCE
## sideways, it reports a near-miss to game_state.gd, which
## chains the combo. The rickshaw script owns the crash.

signal near_miss_passed(vehicle: TrafficVehicle)

const NEAR_MISS_DISTANCE: float = 2.2

var vehicle_speed: float = 6.0
var lane: int = 1
var is_pedestrian: bool = false
var _reported_near_miss: bool = false
var _rickshaw: Rickshaw


func setup(p_lane: int, p_speed: float, p_pedestrian: bool, rickshaw: Rickshaw) -> void:
	lane = p_lane
	vehicle_speed = p_speed
	is_pedestrian = p_pedestrian
	_rickshaw = rickshaw
	position = Vector3((lane - 1) * Rickshaw.LANE_WIDTH, 0, -90.0)


func _physics_process(delta: float) -> void:
	# Vehicles move towards the player (positive z).
	# The road speed is added by the spawner via vehicle_speed;
	# the rickshaw's forward speed is the world's speed.
	position.z += vehicle_speed * delta
	if _rickshaw != null and not _reported_near_miss and position.z > 0.0:
		_reported_near_miss = true
		var sideways: float = absf(position.x - _rickshaw.position.x)
		if sideways > 0.0 and sideways < NEAR_MISS_DISTANCE and _rickshaw.is_alive:
			near_miss_passed.emit(self)
	if position.z > 15.0:
		queue_free()
