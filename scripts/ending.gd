## ending.gd
## Final screen. All built-in primitives — no external assets.
## Child silhouette = Polygon2D. Star streak = Line2D. Wish = Label.
## Background stars scattered procedurally.

extends Node2D

var grace: float = 0.5

@onready var child_poly: Polygon2D = $ChildSilhouette
@onready var stars_container: Node2D = $Stars
@onready var star_streak: Line2D = $StarStreak
@onready var wish_label: Label = $WishLabel

const WISHES: Array[String] = [
	'"I wish I had more time."',
	'"I wish my family knows I loved them."',
	'"I wish for a good harvest."',
	'"I wish the children of the world are safe."',
	'"I wish for peace."',
]

const STREAK_LOW:  Color = Color(1.0, 0.45, 0.15, 0.7)
const STREAK_HIGH: Color = Color(0.88, 0.96, 1.0,  1.0)

func _ready() -> void:
	wish_label.modulate.a = 0.0
	star_streak.clear_points()
	_scatter_stars()
	_build_child_silhouette()
	_animate()

func _scatter_stars() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in range(160):
		var dot := ColorRect.new()
		var sz := rng.randf_range(0.8, 2.2)
		dot.size = Vector2(sz, sz)
		dot.position = Vector2(rng.randf_range(0, 1280), rng.randf_range(0, 600))
		var b := rng.randf_range(0.35, 0.9)
		dot.color = Color(b, b, b + rng.randf_range(0.0, 0.1))
		stars_container.add_child(dot)

func _build_child_silhouette() -> void:
	child_poly.color = Color(0.045, 0.04, 0.07)
	child_poly.polygon = PackedVector2Array([
		Vector2(-10, 0), Vector2(10, 0),
		Vector2(8, -28), Vector2(5, -28),
		Vector2(4, -50), Vector2(-4, -50),
		Vector2(-5, -28), Vector2(-8, -28),
		Vector2(-12, -52), Vector2(-10, -78),
		Vector2(-22, -100), Vector2(-18, -102),
		Vector2(-10, -82),
		Vector2(-6, -80), Vector2(-5, -90),
		Vector2(0, -95), Vector2(5, -90),
		Vector2(6, -80),
		Vector2(10, -82), Vector2(18, -102),
		Vector2(22, -100),
		Vector2(10, -78), Vector2(12, -52),
	])
	child_poly.position = Vector2(640, 660)

func _get_wish() -> String:
	var tier := 0
	if grace >= 0.8:   tier = 4
	elif grace >= 0.6: tier = 3
	elif grace >= 0.4: tier = 2
	elif grace >= 0.2: tier = 1
	return WISHES[tier]

func _animate() -> void:
	var streak_color := STREAK_LOW.lerp(STREAK_HIGH, grace)
	star_streak.default_color = streak_color
	star_streak.width = lerp(1.5, 4.5, grace)

	var streak_dur := lerp(0.7, 2.4, grace)
	var tween := create_tween()
	tween.tween_interval(1.8)
	tween.tween_callback(_fire_streak.bind(streak_dur))
	tween.tween_interval(streak_dur + 0.6)
	wish_label.text = _get_wish()
	tween.tween_property(wish_label, "modulate:a", 1.0, 2.8)
	tween.tween_interval(6.0)
	tween.tween_callback(_allow_exit)

func _fire_streak(dur: float) -> void:
	var start := Vector2(180, 170)
	var end   := Vector2(1080, 310)
	star_streak.clear_points()
	star_streak.add_point(start)
	star_streak.add_point(start)
	create_tween().tween_method(
		func(p: Vector2) -> void: star_streak.set_point_position(1, p),
		start, end, dur
	)

func _allow_exit() -> void:
	set_process_input(true)

func _input(event: InputEvent) -> void:
	if event.is_pressed():
		get_tree().quit()
