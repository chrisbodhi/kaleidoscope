## astronaut.gd
## Player character — RigidBody2D drawn as a simple polygon silhouette.
## Everything is built-in: no sprites, no audio, no external files.

extends RigidBody2D

@onready var grace_tracker: Node = get_node("/root/GraceTracker")
@onready var body_poly: Polygon2D = $BodyPoly
@onready var thruster_particles: CPUParticles2D = $ThrusterParticles

const MAX_ALTITUDE: float = 10000.0
const START_ALTITUDE: float = 9800.0
const THRUST_FORCE: float = 20.0
const TORQUE_FORCE: float = 10.0
const DRAG_START_ALTITUDE: float = 900.0

var altitude: float = START_ALTITUDE
var entering_atmosphere: bool = false

signal altitude_changed(new_altitude: float)
signal atmosphere_entry_begun()

func _ready() -> void:
	linear_damp = 0.02
	angular_damp = 0.06
	gravity_scale = 0.25
	position = Vector2(640, 240)

	# Build astronaut shape from polygons — spacesuit silhouette
	body_poly.color = Color(0.85, 0.87, 0.9)
	body_poly.polygon = PackedVector2Array([
		# Helmet (rough circle approximation as octagon)
		Vector2(0, -22), Vector2(10, -19), Vector2(16, -11),
		Vector2(16, 0), Vector2(10, 8),
		# Torso
		Vector2(12, 8), Vector2(14, 24), Vector2(8, 32),
		Vector2(-8, 32), Vector2(-14, 24), Vector2(-12, 8),
		# Back to helmet
		Vector2(-10, 8), Vector2(-16, 0), Vector2(-16, -11),
		Vector2(-10, -19),
	])

	thruster_particles.emitting = false
	thruster_particles.amount = 10
	thruster_particles.lifetime = 0.25
	thruster_particles.direction = Vector2(0.0, 1.0)
	thruster_particles.spread = 25.0
	thruster_particles.initial_velocity_min = 15.0
	thruster_particles.initial_velocity_max = 40.0
	thruster_particles.gravity = Vector2.ZERO
	thruster_particles.color = Color(0.5, 0.8, 1.0, 0.8)

func _physics_process(delta: float) -> void:
	_update_altitude(delta)
	_handle_input()
	_apply_atmospheric_drag()
	_check_entry()

func _update_altitude(_delta: float) -> void:
	# Altitude falls as vertical velocity increases (gravity pulls down)
	altitude -= linear_velocity.y * 0.08
	altitude = clamp(altitude, 0.0, MAX_ALTITUDE)
	altitude_changed.emit(altitude)

func _handle_input() -> void:
	var thrust_used: float = 0.0

	if Input.is_action_pressed("thrust_up"):
		apply_central_force(Vector2(0, -THRUST_FORCE))
		thrust_used += 1.0
	if Input.is_action_pressed("thrust_down"):
		apply_central_force(Vector2(0, THRUST_FORCE))
		thrust_used += 1.0
	if Input.is_action_pressed("thrust_left"):
		apply_central_force(Vector2(-THRUST_FORCE, 0))
		thrust_used += 1.0
	if Input.is_action_pressed("thrust_right"):
		apply_central_force(Vector2(THRUST_FORCE, 0))
		thrust_used += 1.0
	if Input.is_action_pressed("rotate_cw"):
		apply_torque(TORQUE_FORCE)
		thrust_used += 0.4
	if Input.is_action_pressed("rotate_ccw"):
		apply_torque(-TORQUE_FORCE)
		thrust_used += 0.4

	if thrust_used > 0.0:
		grace_tracker.register_thrust(thrust_used)
		thruster_particles.emitting = true
	else:
		thruster_particles.emitting = false

func _apply_atmospheric_drag() -> void:
	if altitude < DRAG_START_ALTITUDE:
		var t: float = 1.0 - (altitude / DRAG_START_ALTITUDE)
		var drag: float = t * t * 80.0
		linear_damp = 0.02 + drag
		angular_damp = 0.06 + drag * 0.3

func _check_entry() -> void:
	if altitude <= 0.0 and not entering_atmosphere:
		entering_atmosphere = true
		atmosphere_entry_begun.emit()
