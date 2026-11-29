extends Control

func _ready() -> void:
	%Level1Button.pressed.connect(_on_level_1_pressed)
	%Level2Button.pressed.connect(_on_level_2_pressed)
	%Level3Button.pressed.connect(_on_level_3_pressed)
	%BackButton.pressed.connect(_on_back_pressed)

func _on_level_1_pressed() -> void:
	get_tree().change_scene_to_file("res://Levels/level1.tscn")

func _on_level_2_pressed() -> void:
	get_tree().change_scene_to_file("res://Levels/level2.tscn")

func _on_level_3_pressed() -> void:
	get_tree().change_scene_to_file("res://Levels/level3.tscn")

func _on_back_pressed() -> void:
	visible = false
