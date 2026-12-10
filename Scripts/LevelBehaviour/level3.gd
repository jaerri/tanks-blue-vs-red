class_name Level3
extends Level

# Level 3 (Last Stand):
# Victory = all enemies defeated (coordinated enemy AI not yet implemented).
# Lose = player tank destroyed.

func _physics_process(_delta: float) -> void:
	if remaining <= 0:
		win()
		
func _ready() -> void:
	var enemies = get_tree().get_nodes_in_group("enemy")
	for e in enemies:
		if e.commander is EnemyTankCommander:
			e.commander.RADIO_ENABLED = true
	super()
