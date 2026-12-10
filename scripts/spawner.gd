class_name TrafficSpawner
extends Node3D
## Spawns traffic, fares and obstacles by distance.
##
## Difficulty is distance-driven: spawn interval shrinks and
## vehicle speed rises as the run goes on. The first 30 seconds
## are deliberately kind — wide gaps, slow traffic, fares in
## the open lane. If the average first run is under 20 seconds,
## this file is where the fix goes (see docs/GAME_DESIGN.md).
##
## Fairness rule, enforced here: never block all three lanes
## at the same z. At least one lane is always passable.

var rickshaw: Rickshaw
var game_state: RunnerState
var spawn_timer: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(p_rickshaw: Rickshaw, p_state: RunnerState) -> void:
	rickshaw = p_rickshaw
	game_state = p_state
	rng.randomize()


func _process(delta: float) -> void:
	if game_state == null or not game_state.is_running:
		return
	spawn_timer -= delta
	if spawn_timer > 0.0:
		return
	_spawn_wave()
	# Interval shrinks with distance: 1.4 s early, 0.7 s late.
	var t: float = clampf(game_state.distance / 2000.0, 0.0, 1.0)
	spawn_timer = lerpf(1.4, 0.7, t)


func _spawn_wave() -> void:
	# Pick 1-2 lanes to block, never all 3. The free lane is
	# where a fare usually goes — risk/reward, not a trap.
	var lanes: Array[int] = [0, 1, 2]
	lanes.shuffle()
	var blocked: int = 1 if game_state.distance < 500.0 else rng.randi_range(1, 2)
	# Traffic mix: cars are common, buses and trucks rarer,
	# taxis and scooters everywhere, tempos on delivery runs.
	var kinds: Array[String] = ["car", "car", "car", "bus", "truck", "taxi", "taxi", "scooter", "tempo"]
	for i in blocked:
		var vehicle := TrafficVehicle.new()
		var speed: float = game_state.speed * rng.randf_range(0.25, 0.5)
		vehicle.setup(lanes[i], speed, false, rickshaw, kinds[rng.randi_range(0, kinds.size() - 1)])
		vehicle.near_miss_passed.connect(_on_near_miss)
		add_child(vehicle)
	# TODO: spawn a fare (coin) in a free lane here, once the
	# fare scene exists. Fares are the risk/reward — the best
	# fare line is usually the most dangerous lane.


func _on_near_miss(_vehicle: TrafficVehicle) -> void:
	if game_state != null:
		game_state.register_near_miss()
