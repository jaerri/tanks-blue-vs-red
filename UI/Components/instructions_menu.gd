extends Control

func _ready():
	$BackButton.pressed.connect(_on_back_pressed)

func _on_back_pressed():
	visible = false
