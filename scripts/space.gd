## space.gd
## Main gameplay scene. All visuals are procedurally generated — no assets needed.
## Starfield, planet, HUD: built entirely from ColorRect / Line2D / Label nodes.

extends Node2D

@onready var astronaut: RigidBody2D = $Astronaut
@onready var altitude_label: Label = $HUD/AltitudeLabel
@onready var planet: ColorRect = $Planet
@onready var stars_layer: Node2D = $StarsLayer
@onready var grace_tracker: Node = $GraceTracker

const PLANET_START_SIZE := Vector2(180.0, 180.0)
const PLANET_END_SIZE   := Vector2(1400.0, 1400.0)

var _stars: Array = []

func _ready() -> void:
	astronaut.altitude_changed.connect(_on_altitude_changed)
	astronaut.atmosphere_entry_begun.connect(_on_atmosphere_entry)
	_build_starfield()

func _build_starfield() -> void:
	# Two layers of dots: far (dim, small) and near (bright, bigger)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in range(200):
		var star := ColorRect.new()
		var near := i < 60
		var sz := rng.randf_range(1.0, 3.5) if near else rng.randf_range(0.5, 1.5)
		star.size = Vector2(sz, sz)
		star.position = Vector2(rng.randf_range(0, 1280), rng.randf_range(0, 720))
		var brightness := rng.randf_range(0.6, 1.0) if near else rng.randf_range(0.3, 0.7)
		star.color = Color(brightness, brightness, brightness + rng.randf_range(-0.05, 0.1))
		star.set_meta("near", near)
		star.set_meta("base_y", star.position.y)
		stars_layer.add_child(star)
		_stars.append(star)

func _on_altitude_changed(new_altitude: float) -> void:
	# Altitude readout
	var km: int = int(new_altitude / 10.0)
	altitude_label.text = "%d km" % km

	# Planet grows from a circle at bottom to fill screen
	var t: float = 1.0 - clamp(new_altitude / astronaut.MAX_ALTITUDE, 0.0, 1.0)
	var sz := PLANET_START_SIZE.lerp(PLANET_END_SIZE, t * t)
	planet.size = sz
	planet.position = Vector2(640.0 - sz.x * 0.5, 720.0 - sz.y * 0.55)

	# Parallax scroll on stars
	var scroll: float = (astronaut.MAX_ALTITUDE - new_altitude) * 0.003
	for star in _stars:
		var near: bool = star.get_meta("near")
		var base_y: float = star.get_meta("base_y")
		var rate := 0.9 if near else 0.25
		star.position.y = fmod(base_y + scroll * rate, 720.0)

func _on_atmosphere_entry() -> void:
	var grace_val: float = grace_tracker.grace
	var entry := load("res://scenes/entry.tscn").instantiate() as Node
	entry.grace = grace_val
	get_tree().root.add_child(entry)
	queue_free()
