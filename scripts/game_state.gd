class_name RunnerState
extends RefCounted
## Run state: speed, distance, fares, combo, best score.
##
## No ads, no IAP, no save in v1. This is the pure run.
## Monetisation (rewarded continue, 2x fares, remove-ads)
## is added only after the retention gate passes — and for
## a runner, the gate matters more than for a puzzle:
## runners make ~63% of Day-60 ad revenue on Day 1, so
## without a meta layer paid acquisition never pays back.
## See docs/GAME_DESIGN.md.

const BASE_SPEED: float = 12.0
const MAX_SPEED: float = 32.0
const SPEED_RAMP_PER_METRE: float = 0.004

var is_running: bool = false
var distance: float = 0.0
var speed: float = BASE_SPEED
var fares: int = 0
var combo: int = 0
var best_combo: int = 0
var best_distance: float = 0.0


func start_run() -> void:
	is_running = true
	distance = 0.0
	speed = BASE_SPEED
	fares = 0
	combo = 0
	best_combo = 0


func tick(delta: float) -> void:
	if not is_running:
		return
	distance += speed * delta
	speed = minf(MAX_SPEED, BASE_SPEED + distance * SPEED_RAMP_PER_METRE)


func register_near_miss() -> void:
	# A near-miss chains the combo: x2, x3, ... The combo
	# is the clip moment — a near-miss is made for Reels.
	combo += 1
	best_combo = maxi(best_combo, combo)
	fares += combo


func register_crash() -> void:
	is_running = false
	combo = 0
	best_distance = maxf(best_distance, distance)


func score() -> int:
	return int(distance) + fares * 10 + best_combo * 50
