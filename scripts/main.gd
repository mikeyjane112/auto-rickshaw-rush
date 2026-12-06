extends Node3D
## Main scene controller — Auto Rickshaw Rush (skeleton, Godot 4).
##
## Wires the rickshaw (rickshaw.gd), the endless road (road.gd),
## the traffic spawner (spawner.gd) and the run state
## (game_state.gd) together.
##
## NOT wired yet (next step in the editor): swipe / tap input.
## Swipe left/right -> rickshaw.move_left() / move_right(),
## swipe up -> rickshaw.jump(), swipe down -> rickshaw.slide().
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
	state.start_run()
	print("Auto Rickshaw Rush ready. Twist not built yet — see README.md.")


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
