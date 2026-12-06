class_name RushEffects
extends Node3D
## Near-miss / crash FX hook — deliberately NOT Effekseer (yet).
##
## v1 effects are Godot's built-in GPUParticles3D: sparks on a
## near-miss, dust behind the rickshaw, a crash burst. That is
## enough, costs no native plugin and adds no megabytes.
##
## Effekseer (effekseer/EffekseerForGodot4, Godot 4.3+; latest
## 1.80.2 needs 4.6+) is the right tool for richer effects —
## near-miss sparks, crash explosions, monsoon rain — and this
## is the file that changes when / if it is added: swap the
## GPUParticles3D nodes for EffekseerEmitter nodes and keep
## the same play_near_miss() / play_crash() API so main.gd
## and the spawner do not change.
## See docs/THIRD_PARTY_REPOS.md, section 3.

func play_near_miss(at_position: Vector3) -> void:
	# TODO: GPUParticles3D, gold sparks, 20 particles, 0.4 s.
	print("near-miss sparks at ", at_position)


func play_crash(at_position: Vector3) -> void:
	# TODO: GPUParticles3D, smoke + debris burst, 60 particles.
	print("crash burst at ", at_position)


func play_dust(at_position: Vector3) -> void:
	# TODO: small looping dust puff behind the rickshaw.
	print("dust at ", at_position)
