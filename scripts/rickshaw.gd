class_name Rickshaw
extends CharacterBody3D
## The player rickshaw. 3 lanes, jump, slide, crash.
##
## CharacterBody3D, not RigidBody3D, on purpose: a runner
## needs tight, predictable lane changes, not full physics
## simulation. Jolt still does the collision detection
## underneath (project.godot sets 3D physics to Jolt).
## Switch to RigidBody3D only if the crash tumble needs
## full simulation — and test it on a low-end phone first.
##
## Lanes are x = -LANE_WIDTH, 0, +LANE_WIDTH. The rickshaw
## moves forward by the world moving towards it (road.gd
## recycles segments); the rickshaw itself stays near z = 0.
## That is the standard endless-runner trick and it keeps
## floating-point precision sane over a long run.

signal crashed
signal lane_changed(new_lane: int)

const LANE_WIDTH: float = 3.0
const LANE_CHANGE_SPEED: float = 14.0
const JUMP_VELOCITY: float = 9.0
const GRAVITY: float = 24.0
const SLIDE_TIME: float = 0.7

## Player art — regenerated flat Mumbai-street sprites
## (assets/sprites/*.svg, see assets/README.md). One Sprite3D
## billboard keeps the skeleton light: no 3D model import,
## no extra megabytes, and the same SVGs are used by the
## Flutter port and the web preview. Godot 4 imports SVG
## natively, so the sources are the textures — no PNGs in
## the repo (PNG exports are generated on demand, see
## assets/tools/render-pngs.mjs).
const PAINT_TEXTURES: Dictionary = {
	"yellow_black": preload("res://assets/sprites/rickshaw-yellow-black.svg"),
	"green_cream": preload("res://assets/sprites/rickshaw-green-cream.svg"),
	"festival": preload("res://assets/sprites/rickshaw-festival.svg"),
}

var lane: int = 1  # 0 = left, 1 = middle, 2 = right
var vertical_velocity: float = 0.0
var is_sliding: bool = false
var slide_timer: float = 0.0
var is_alive: bool = true
var paint_id: String = "yellow_black"
var _sprite: Sprite3D


func _ready() -> void:
	_sprite = Sprite3D.new()
	_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	# 480 px wide PNG at 0.005 m/px = 2.4 m wide on screen,
	# about the width of a real auto-rickshaw.
	_sprite.pixel_size = 0.005
	_sprite.position = Vector3(0, 1.0, 0)
	_sprite.texture = PAINT_TEXTURES[paint_id]
	add_child(_sprite)


## Switch the Garage paint (data/rickshaws.json ids).
func set_paint(p_paint_id: String) -> void:
	if not PAINT_TEXTURES.has(p_paint_id):
		return
	paint_id = p_paint_id
	if _sprite != null:
		_sprite.texture = PAINT_TEXTURES[paint_id]


func _physics_process(delta: float) -> void:
	if not is_alive:
		return
	# Lane movement: ease towards the target lane x.
	var target_x: float = (lane - 1) * LANE_WIDTH
	position.x = move_toward(position.x, target_x, LANE_CHANGE_SPEED * delta)
	# Jump / gravity.
	if not is_on_floor():
		vertical_velocity -= GRAVITY * delta
	else:
		vertical_velocity = 0.0
	if is_sliding:
		slide_timer -= delta
		if slide_timer <= 0.0:
			is_sliding = false
	velocity = Vector3(0.0, vertical_velocity, 0.0)
	move_and_slide()
	# Collisions are reported by the traffic / obstacle areas
	# calling crash() — CharacterBody3D move_and_slide() alone
	# does not know a hit is a crash. See traffic.gd.


func move_left() -> void:
	if lane > 0:
		lane -= 1
		lane_changed.emit(lane)


func move_right() -> void:
	if lane < 2:
		lane += 1
		lane_changed.emit(lane)


func jump() -> void:
	if is_on_floor() and not is_sliding:
		vertical_velocity = JUMP_VELOCITY


func slide() -> void:
	if is_on_floor() and not is_sliding:
		is_sliding = true
		slide_timer = SLIDE_TIME


func crash() -> void:
	if not is_alive:
		return
	is_alive = false
	crashed.emit()
