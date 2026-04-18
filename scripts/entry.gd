## entry.gd
## Atmospheric entry burn — procedural visuals only, no external assets.

extends Node2D

var grace: float = 0.5

@onready var glow_bg: ColorRect = $GlowBg
@onready var streak_particles: CPUParticles2D = $StreakParticles
@onready var burn_timer: Timer = $BurnTimer

const COLOR_CHAOTIC: Color = Color(1.0, 0.28, 0.0)
const COLOR_GRACEFUL: Color = Color(0.82, 0.94, 1.0)

func _ready() -> void:
	_configure_burn()
	burn_timer.start()
	burn_timer.timeout.connect(_on_burn_complete)

func _configure_burn() -> void:
	var burn_color := COLOR_CHAOTIC.lerp(COLOR_GRACEFUL, grace)
	var duration := lerpf(2.0, 6.5, grace)
	burn_timer.wait_time = duration

	# Particles — the meteor trail
	streak_particles.default_particle_color = burn_color
	streak_particles.amount = int(lerp(40.0, 220.0, grace))
	streak_particles.lifetime = lerp(0.35, 1.6, grace)
	streak_particles.initial_velocity_min = lerp(90.0, 45.0, grace)
	streak_particles.initial_velocity_max = lerp(210.0, 90.0, grace)
	streak_particles.spread = lerp(38.0, 7.0, grace)
	streak_particles.scale_amount_min = lerp(3.0, 1.5, grace)
	streak_particles.scale_amount_max = lerp(7.0, 3.0, grace)
	streak_particles.emitting = true

	# Glow tween
	glow_bg.color = Color(burn_color.r, burn_color.g, burn_color.b, 0.0)
	var tween := create_tween()
	tween.tween_property(glow_bg, "color:a", lerp(0.15, 0.75, grace), duration * 0.25)
	tween.tween_property(glow_bg, "color:a", 0.0, duration * 0.75)

func _on_burn_complete() -> void:
	streak_particles.emitting = false
	# Fade to black then transition
	var fade := ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fade)
	var t := create_tween()
	t.tween_property(fade, "color:a", 1.0, 1.0)
	t.tween_callback(_load_ending)

func _load_ending() -> void:
	var ending := load("res://scenes/ending.tscn").instantiate()
	ending.grace = grace
	get_tree().root.add_child(ending)
	queue_free()
