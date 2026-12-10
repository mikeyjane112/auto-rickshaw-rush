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

## Traffic art — regenerated flat sprites (assets/sprites/*.svg).
## Sprite3D billboards, same SVGs as the Flutter port.
## pixel_size 0.008: a 480 px car reads ~3.8 m wide.
const KIND_TEXTURES: Dictionary = {
	"car": preload("res://assets/sprites/car.svg"),
	"bus": preload("res://assets/sprites/bus.svg"),
	"truck": preload("res://assets/sprites/truck.svg"),
	"taxi": preload("res://assets/sprites/taxi.svg"),
	"scooter": preload("res://assets/sprites/scooter.svg"),
	"tempo": preload("res://assets/sprites/tempo.svg"),
}

var vehicle_speed: float = 6.0
var lane: int = 1
var kind: String = "car"
var is_pedestrian: bool = false
var _reported_near_miss: bool = false
var _rickshaw: Rickshaw
var _sprite: Sprite3D


func setup(p_lane: int, p_speed: float, p_pedestrian: bool, rickshaw: Rickshaw, p_kind: String = "car") -> void:
	lane = p_lane
	vehicle_speed = p_speed
	is_pedestrian = p_pedestrian
	_rickshaw = rickshaw
	kind = p_kind if KIND_TEXTURES.has(p_kind) else "car"
	position = Vector3((lane - 1) * Rickshaw.LANE_WIDTH, 0, -90.0)
	if not is_pedestrian:
		_sprite = Sprite3D.new()
		_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_sprite.pixel_size = 0.008
		_sprite.position = Vector3(0, 1.2, 0)
		_sprite.texture = KIND_TEXTURES[kind]
		add_child(_sprite)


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
