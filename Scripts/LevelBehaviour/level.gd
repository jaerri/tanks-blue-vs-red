class_name Level
extends Node2D

## Next level scene to load on victory (set in editor or by level selector)
@export var next_level: PackedScene

var remaining := 0
var player: Tank
var _game_ended := false

const EndScreen = preload("res://UI/Components/end_screen.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%CanvasModulate.visible = true
	# Count enemies in the "enemy" group and connect to their destroy signals
	var enemies = get_tree().get_nodes_in_group("enemy")
	remaining = enemies.size()
	for e in enemies:
		if e:
			e.destroy.connect(_on_enemy_destroy)

	# Track the player tank in the "player" group for defeat condition
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]
		if player:
			player.destroy.connect(_on_player_destroy)

func _on_enemy_destroy(tank: Node2D) -> void:
	remaining -= 1
	print(tank.name, " destroyed! Remaining: ", remaining)
	# guide last tank to player, to end the level quickly
	if remaining == 1:
		var enemy = get_tree().get_nodes_in_group("enemy").filter(func(t):
			return t is Tank && not t.destroyed && t.commander is EnemyTankCommander
		)
		if not enemy.is_empty():
			var timer := Timer.new()
			timer.one_shot = false
			timer.autostart = true
			timer.wait_time = 20.0
			var guide_enemy = func():
				print("guiding ", enemy[0].name, " to player")
				enemy[0].commander.notify_target(player.global_position)
			guide_enemy.call()
			timer.timeout.connect(guide_enemy)
			add_child(timer)

func _on_player_destroy(_tank: Node2D) -> void:
	lose()

func win() -> void:
	if _game_ended:
		return
	_game_ended = true
	print("Level won!")
	_show_end_screen("VICTORY")

func lose() -> void:
	if _game_ended:
		return
	_game_ended = true
	print("Level lost!")
	_show_end_screen("MISSION FAILED")

func _show_end_screen(result: String) -> void:
	await get_tree().create_timer(2.0).timeout
	var screen = EndScreen.instantiate()
	screen.result = result
	screen.last_level = load(get_tree().current_scene.scene_file_path)
	screen.next_level = next_level
	get_tree().change_scene_to_node(screen)
