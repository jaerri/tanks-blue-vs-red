class_name Turret
extends RigidBody2D

@export var TURRET_TURN_POWER := 100.0
@export var shell_data: ShellData
@export var ammo_counter: AmmoCounter
@export var commander: Commander:
	set(value):
		commander = value
		if commander:
			commander.turret = self
			commander.fire.connect(fire)

var reload_timer: Timer
var maintenance_locked := false

const TURRET_DEADZONE := deg_to_rad(1)
const PITCH_DEADZONE := 1.0 
const BULLET_TRAIL = preload("res://Scenes/Effects/bullet_trail.tscn")

var actual_aimpoint: Vector2
var previous_aimpoint := Vector2()
## Current dispersion radius in pixels
var dispersion := 0.0

func turn_to(delta: float, pos: Vector2) -> void:
	# get the current rotation of the current
	var rot: float = global_rotation
	# get the rotation from the turret to the mouse position
	var targetAngle: float = global_position.angle_to_point(pos)
	
	#print("mouse: ", pos)
	#print("rot: ", rad_to_deg(rot))
	#print("target: ", rad_to_deg(targetAngle))
	# fix the turret to target angle if close enough
	if (abs(targetAngle - rot) < TURRET_DEADZONE):
		#if (randf() < 0.7):
		set_global_rotation(targetAngle)

		#print("stop")
	else:
		# calculate how much to rotate and which direction
		var torque = TURRET_TURN_POWER * signf(angle_difference(rot, targetAngle)) * delta
		#print("rotate ", "right" if torque > 0 else "left")
		apply_torque(torque)

func fire() -> void:
	if maintenance_locked or commander == null:
		return
	# reload
	if not reload_timer.is_stopped():
		return
	# out of ammo	
	if ammo_counter:
		if not ammo_counter.change_ammo(-1):
			print("out of ammo!")
			return
		
	# create shell
	var shell: Shell = shell_data.shell.instantiate()
	shell.global_position = $MuzzlePosition.global_position
	# apply accuracy dispersion to the aim point
	var dispersed_aimpoint := actual_aimpoint
	if dispersion > 0.0:
		var angle := randf() * TAU
		var dist := randf() * dispersion
		dispersed_aimpoint = actual_aimpoint + Vector2.from_angle(angle) * dist
	# setup to fire where we looking
	add_child(shell)
	# go
	shell.go(shell_data, dispersed_aimpoint)
	# muzzle effect & sounds
	$MuzzlePosition/FiringEffect/AnimationPlayer.play("cannon_firing")
	EffectSpawner.spawn(BULLET_TRAIL, shell)	
	
	# reload mechanic
	print("reloading...")	
	reload_timer.start()

@export var GUN_PITCH_RATE := 200.0
var fly_distance: float
func _change_rate(r: float) -> float:
	var rate := clampf(pow(1-r, 0.25), 0.1, 1)
	return rate * GUN_PITCH_RATE
	
func _change_pitch(delta: float, target: Vector2) -> void:
	var starting_pos: Vector2 = $MuzzlePosition.global_position
	# adjust fly distance, aka the pitch of the cannon
	var new_distance := clampf(starting_pos.distance_to(target), shell_data.MIN_RANGE, shell_data.MAX_RANGE)
	#print("pitch ", fly_distance, " ", new_distance)
	fly_distance = move_toward(fly_distance, new_distance, _change_rate(fly_distance/shell_data.MAX_RANGE) * delta)
	# calculate actual point the bullet might hit
	actual_aimpoint = starting_pos + Vector2.from_angle($MuzzlePosition.global_rotation) * fly_distance

func _ready() -> void:
	assert(shell_data)
	reload_timer = $ReloadTimer
	reload_timer.wait_time = shell_data.RELOAD_SEC
	fly_distance = shell_data.MAX_RANGE / 2
	dispersion = shell_data.BASE_DISPERSION

func _physics_process(delta: float) -> void:
	if commander and not maintenance_locked:
		turn_to(delta, commander.commander_target)
		_change_pitch(delta, commander.commander_target)
		_update_dispersion(delta)

func _update_dispersion(delta: float) -> void:
	var move_penalty := linear_velocity.length() * shell_data.ACCURACY_SPEED_FACTOR
	var steer_penalty := 0.0
	if "angular_velocity" in get_parent():
		steer_penalty = abs(rad_to_deg(get_parent().angular_velocity)) * shell_data.ACCURACY_STEER_FACTOR
	var range_penalty := fly_distance / shell_data.MAX_RANGE * shell_data.ACCURACY_RANGE_FACTOR
	var aim_penalty := previous_aimpoint.distance_to(actual_aimpoint) * shell_data.ACCURACY_AIM_FACTOR
	previous_aimpoint = actual_aimpoint
	
	var penalty = move_penalty + steer_penalty + range_penalty + aim_penalty

	var target_dispersion: float = min(shell_data.BASE_DISPERSION + penalty, shell_data.MAX_DISPERSION)
	dispersion = move_toward(dispersion, target_dispersion, shell_data.ACCURACY_RECOVERY_RATE * delta)
