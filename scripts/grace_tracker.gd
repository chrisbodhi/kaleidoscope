## grace_tracker.gd
## Tracks the astronaut's "acceptance" — how gracefully they've surrendered
## to their fate. Never shown to the player as a number.
##
## Grace increases when the player is still, drifts naturally, or uses
## minimal thrust. Grace decreases when the player thrashes or fights.
##
## At the end, grace determines the entry burn's beauty and the child's wish.

extends Node

# 0.0 = full chaos/fear, 1.0 = full acceptance/grace
var grace: float = 0.5

# Accumulated thrust impulse since last frame (set by astronaut.gd)
var _thrust_this_frame: float = 0.0

# How quickly grace shifts toward calm or chaos
const GRACE_TOWARD_CALM: float = 0.004   # per physics frame, when still
const GRACE_TOWARD_CHAOS: float = 0.012  # per physics frame per unit of thrust

# Clamp bounds
const GRACE_MIN: float = 0.0
const GRACE_MAX: float = 1.0

func _physics_process(_delta: float) -> void:
	if _thrust_this_frame > 0.0:
		# Fighting the fall — grace erodes proportionally to thrust used
		grace -= GRACE_TOWARD_CHAOS * _thrust_this_frame
	else:
		# Drifting free — grace gently accumulates
		grace += GRACE_TOWARD_CALM

	grace = clamp(grace, GRACE_MIN, GRACE_MAX)
	_thrust_this_frame = 0.0

## Called by astronaut.gd each time a thruster fires
func register_thrust(magnitude: float) -> void:
	_thrust_this_frame += magnitude

## Returns a [0..4] bucket for wish selection
func get_grace_tier() -> int:
	if grace < 0.2:
		return 0
	elif grace < 0.4:
		return 1
	elif grace < 0.6:
		return 2
	elif grace < 0.8:
		return 3
	else:
		return 4

## Entry burn visuals — keyed to grace
func get_entry_color() -> Color:
	# Low grace: orange/red chaos. High grace: cold blue-white serenity.
	return Color(1.0, 0.4 + grace * 0.4, grace * 0.6).lerp(
		Color(0.8, 0.9, 1.0), grace
	)

func get_entry_duration() -> float:
	# Grace controls how long (and beautiful) the burn is: 2s to 6s
	return lerp(2.0, 6.0, grace)

func get_entry_particle_amount() -> int:
	# More graceful = more particles, denser trail
	return int(lerp(40.0, 200.0, grace))
