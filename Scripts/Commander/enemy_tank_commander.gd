class_name EnemyTankCommander
extends Commander

@export var DEBUG: bool = false
@export var STEER_HARDNESS: float = 1.5
@export var TURN_SPEED_CURVE: Curve
@export var LOITER_RADIUS: float = 150.0
@export var ENGAGE_RANGE_RATIO: float = 0.4
@export var gunner: EnemyGunner
@export var RADIO_ENABLED: bool

@onready var nav: NavigationAgent2D = %NavigationAgent2D

var face_to: Vector2
# --- Patrol state ---

var patrol_path: PackedVector2Array
var patrol_idx: int

func notify_target(target: Vector2) -> void:
	if gunner.spotted_tank == null:
		_drive_to(target)

func _drive_to(pos: Vector2) -> void:
	nav.target_position = pos	

func _on_patrol_state_entered() -> void:
	var paths := get_tree().get_nodes_in_group("enemy_patrol_paths")
	var path := (paths[randi_range(0, paths.size()-1)] as Polygon2D).polygon
	_set_patrol_path(path, randi_range(0, path.size()-1))
	
func _set_patrol_path(path: PackedVector2Array, start_idx: int = 0) -> void:
	patrol_path = path
	patrol_idx = start_idx

func _on_patrol_state_physics_processing(_delta: float) -> void:
	if nav.is_navigation_finished():
		_drive_to(patrol_path[patrol_idx])
		if patrol_idx == patrol_path.size()-1:
			_set_patrol_path(patrol_path, 0)
		else:
			patrol_idx += 1
	# randomly point target to the front
	if randf() < 0.01:
		var angle = global_rotation + deg_to_rad(randf() * 20) + PI / 2
		commander_target = global_position + Vector2.from_angle(angle) * turret.shell_data.MAX_RANGE
	
# --- Hunt state ---

func _on_hunt_state_entered() -> void:
	# radio function for level 3 coordination
	if RADIO_ENABLED:
		var allies = get_tree().get_nodes_in_group("enemy").filter(func(t):
			return t is Tank && t != tank && not t.destroyed && t.commander is EnemyTankCommander
		)
		allies.sort_custom(func(t1: Tank, t2: Tank):
			return tank.global_position.distance_squared_to(t1.global_position) \
			 < tank.global_position.distance_squared_to(t2.global_position)
		)
		for t in allies:
			print("radioing ", t.name)
			t.commander.notify_target(gunner.spotted_tank.global_position)
			
func _on_hunt_state_physics_processing(delta: float) -> void:
	# Gunner handles aim + fire via its own _physics_process.
	# Commander keeps tank positioned near the player.
	var spotted := gunner.spotted_tank
	if spotted:
		var engage_range := turret.shell_data.MAX_RANGE * ENGAGE_RANGE_RATIO
		var distance := global_position.distance_to(spotted.global_position)
		if distance > engage_range:
			#print("intercepting %s, range %f" % [spotted.name, global_position.distance_to(spotted.global_position)])
			_drive_to(spotted.global_position + spotted.global_position.direction_to(global_position) * engage_range)
		elif distance > engage_range / 2:
			pass
			face_to = global_position + Vector2.from_angle(global_rotation + PI/2)
		else:
			face_to = spotted.global_position
			
		gunner.update_aim_and_fire(delta)

# --- Seek / Loiter state ---

func _on_seek_state_entered() -> void:
	# drive to last seen position + estimated player's moving direction
	var search_pos: Vector2 = gunner.last_spotted_pos \
		+ gunner.last_spotted_velocity.normalized() * 100.0
	_drive_to(search_pos)

func _on_search(event: StringName) -> void:
	if event == "navigation_finished":
		_drive_to(pick_random_loiter(gunner.last_spotted_pos))

func pick_random_loiter(centre: Vector2) -> Vector2:
	var pos = centre + Vector2.from_angle(randf() * TAU) * randf_range(0.0, LOITER_RADIUS)
	return NavigationServer2D.map_get_closest_point(get_world_2d().navigation_map, pos)

# --- Navigation finished ---

func _on_navigation_agent_2d_navigation_finished() -> void:
	%StateChart.send_event("navigation_finished")
	
# --- Drive computation ---

func _compute_drive() -> void:
	var speed := 0.0
	var steer := 0.0
	
	var current_heading := face_to - global_position
	var current_angle_diff := global_transform.y.angle_to(current_heading)
	
	if not nav.is_navigation_finished():
		var next_speed_limit := 0.0
		var next := nav.get_next_path_position()
		var current_idx: int = nav.get_current_navigation_path_index()
		var path: PackedVector2Array = nav.get_current_navigation_path()
		if !path.is_empty() and current_idx < path.size()-1:
			var after_next := path[current_idx+1]
			var next_heading := after_next - next
			var next_angle_diff := (next - global_position).angle_to(next_heading)
			next_speed_limit = TURN_SPEED_CURVE.sample(rad_to_deg(abs(next_angle_diff)))
		
		current_heading = next - global_position
		current_angle_diff = global_transform.y.angle_to(current_heading)
		var current_speed_limit := TURN_SPEED_CURVE.sample(rad_to_deg(abs(current_angle_diff)))
		var distance := global_position.distance_to(next)
		speed = clampf(
			_aggressive_drive(next_speed_limit, distance),
			-current_speed_limit, 1.0
		)
	
	steer = clampf(
		current_angle_diff * STEER_HARDNESS / tank.STEER_POWER,
		-1, 1
	)

	tank_input = Vector2(steer, speed)

func _aggressive_drive(target: float, distance: float) -> float:
	var current = tank.speed
	var best_distance_to_target := (
		(tank.SPEED_CURVE_DX(current) - tank.SPEED_CURVE_DX(target)) * tank.ENGINE_POWER
	)
	if distance > best_distance_to_target:
		return -1
	else:
		return 1
	
func _physics_process(_delta: float) -> void:
	_compute_drive()
	%StateChart.set_expression_property("is_player_spotted", gunner.spotted_tank != null)

# --- Enemy destroyed ---

func _on_red_tank_destroy(_tank: Tank) -> void:
	queue_free()
	
func _ready() -> void:
	# init gunner
	assert(gunner)	
	gunner.commander = self
	gunner.fire.connect(func() -> void:
		fire.emit()
	)
		
func _process(delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if DEBUG:
		if not nav.is_navigation_finished():
			draw_line(Vector2(), to_local(nav.target_position), Color.BLUE, 1.0)
		
			
