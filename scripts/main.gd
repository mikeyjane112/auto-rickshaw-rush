extends Node3D
## Main scene controller — Auto Rickshaw Rush (skeleton, Godot 4).
##
## Wires the rickshaw (rickshaw.gd), the endless road (road.gd),
## the traffic spawner (spawner.gd) and the run state
## (game_state.gd) together.
##
## Input (wired here, 2026-12-10): swipe left/right -> lane,
## swipe up / tap -> jump, swipe down -> slide. Arrow keys /
## WASD / Space do the same on desktop. Mouse drag emulates
## a swipe so the controls can be tested without a phone.
## Traffic / obstacle areas call rickshaw.crash() on contact.
##
## The twist (track creator / async party / upgrade meta) is
## NOT in this skeleton — it is decided by playtesting first.
## See README.md. Do not build the twist before the retention
## test against Chai Stall Puzzle.

var rickshaw: Rickshaw
var road: EndlessRoad
var spawner: TrafficSpawner
var effects: RushEffects
var state: RunnerState

## Swipe tracking: press position, evaluated on release.
var _drag_start: Vector2 = Vector2.ZERO
var _dragging: bool = false
const SWIPE_MIN: float = 40.0
const TAP_MAX: float = 24.0


func _ready() -> void:
	state = RunnerState.new()
	rickshaw = Rickshaw.new()
	rickshaw.position = Vector3(0, 0, 0)
	add_child(rickshaw)
	road = EndlessRoad.new()
	add_child(road)
	spawner = TrafficSpawner.new(rickshaw, state)
	add_child(spawner)
	effects = RushEffects.new()
	add_child(effects)
	rickshaw.crashed.connect(_on_crash)
	# Default look: Marine Drive route at sunset, Yellow-Black Classic.
	# The Garage / route picker swaps these via set_route()
	# (route + time of day) and rickshaw.set_paint() — same ids
	# as data/*.json.
	road.set_route("marine_drive", "sunset")
	rickshaw.set_paint("yellow_black")
	state.start_run()
	print("Auto Rickshaw Rush ready. Twist not built yet — see README.md.")


func _input(event: InputEvent) -> void:
	if not state.is_running or not rickshaw.is_alive:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT, KEY_A:
				rickshaw.move_left()
			KEY_RIGHT, KEY_D:
				rickshaw.move_right()
			KEY_UP, KEY_W, KEY_SPACE:
				rickshaw.jump()
			KEY_DOWN, KEY_S:
				rickshaw.slide()
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_drag_start = event.position
			_dragging = true
		elif _dragging:
			_dragging = false
			_apply_swipe(event.position - _drag_start)
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drag_start = event.position
			_dragging = true
		elif _dragging:
			_dragging = false
			_apply_swipe(event.position - _drag_start)


## A swipe is a press + release: the release delta decides.
## Short press with almost no movement is a tap -> jump.
func _apply_swipe(delta: Vector2) -> void:
	if delta.length() < TAP_MAX:
		rickshaw.jump()
		return
	if delta.length() < SWIPE_MIN:
		return
	if absf(delta.x) > absf(delta.y):
		if delta.x < 0.0:
			rickshaw.move_left()
		else:
			rickshaw.move_right()
	elif delta.y < 0.0:
		rickshaw.jump()
	else:
		rickshaw.slide()


func _process(delta: float) -> void:
	if not state.is_running:
		return
	state.tick(delta)
	road.set_speed(state.speed)


func _on_crash() -> void:
	state.register_crash()
	effects.play_crash(rickshaw.position)
	road.set_speed(0.0)
	print("Crash! Distance: ", int(state.distance), "m, score: ", state.score())
	print("Best distance: ", int(state.best_distance), "m")
