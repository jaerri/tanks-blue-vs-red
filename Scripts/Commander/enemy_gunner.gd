class_name EnemyGunner
extends Node2D

## Emitted when the gunner decides to fire
signal fire

@export var DEBUG: bool = false
@export var SPOTTING_RANGE: float = 350.0
@export var FIRING_TOLERANCE: float = 45.0
@export var REACTION_TIME: float = 0.5

## Back-reference to the Commander this gunner belongs to
var commander: Commander

var spotted_tank: Tank

var last_spotted_pos: Vector2
var last_spotted_velocity: Vector2

var aimed_time := 0.0
var spotting_timer: Timer
var spotting_raycast: RayCast2D
var aiming_raycast: RayCast2D

func _create_spotting_timer() -> Timer:
	var timer = Timer.new()
	timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	timer.wait_time = 0.05
	timer.timeout.connect(_on_spotting_timeout)
	add_child(timer)
	timer.start()
	return timer

func _create_raycast(mask: int = 1) -> RayCast2D:
	var raycast = RayCast2D.new()
	raycast.collision_mask = mask
	add_child(raycast)
	return raycast

func _ready() -> void:
	spotting_timer = _create_spotting_timer()
	spotting_raycast = _create_raycast()
	aiming_raycast = _create_raycast(2)

func _on_spotting_timeout() -> void:
	_update_spotting()
	
@onready var player_tank = get_tree().get_first_node_in_group("player")
func _update_spotting() -> void:
	if not player_tank:
		return
	
	spotting_raycast.target_position = to_local(player_tank.global_position)

	var spotted: bool = (!spotting_raycast.is_colliding() and
		global_position.distance_to(player_tank.global_position) <= SPOTTING_RANGE)
	if spotted:
		last_spotted_pos = player_tank.global_position
		last_spotted_velocity = player_tank.get_real_velocity()
		spotted_tank = player_tank
	else:
		spotted_tank = null
	
func update_aim_and_fire(delta: float) -> void:
	if not spotted_tank:
		return
	var target = spotted_tank.global_position + spotted_tank.velocity \
		* global_position.distance_to(spotted_tank.global_position) \
		/ commander.turret.shell_data.FLIGHT_SPEED
	
	var aimpoint = commander.turret.actual_aimpoint
	# rotate turret
	commander.commander_target = target
	# aim and fire
	if aimpoint.distance_to(target) < FIRING_TOLERANCE:
		aiming_raycast.target_position = to_local(aimpoint)
		var rayhit = aiming_raycast.get_collider()
		var friendly_in_sight = rayhit is Tank && rayhit.is_in_group("enemy")
		
		if aimed_time >= REACTION_TIME && not friendly_in_sight:
			fire.emit()
		else:
			aimed_time += delta * randf()

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if DEBUG:
		draw_circle(Vector2(), SPOTTING_RANGE, Color.YELLOW, false)
		if spotted_tank:
			draw_line(Vector2(), to_local(commander.turret.actual_aimpoint), Color.RED, 1.0)
			
