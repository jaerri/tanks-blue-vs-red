class_name ATCommander
extends Commander

@export var gunner: EnemyGunner

func _ready() -> void:
	# init gunner
	assert(gunner)	
	gunner.commander = self
	gunner.fire.connect(func() -> void:
		fire.emit()
	)

func _physics_process(delta: float) -> void:
	gunner.update_aim_and_fire(delta)
	
