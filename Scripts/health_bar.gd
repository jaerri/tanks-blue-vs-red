extends Node2D

@export var hitbox: Hitbox

func _ready() -> void:
	hitbox.health_changed.connect(_on_hitbox_health_changed)

func _on_hitbox_health_changed(_old: float, new: float) -> void:
	%ProgressBar.value = lerpf(0.0, 100.0, new / hitbox.MAX_HEALTH)
