class_name ShellData
extends Resource

@export var shell: PackedScene
@export var FLIGHT_SPEED: float
@export var MIN_RANGE: float
@export var MAX_RANGE: float
@export var RELOAD_SEC: float
@export_group("Kinetic Damage")
@export var KINETIC_DAMAGE_CURVE: Curve
@export var MIN_KINETIC_DAMAGE: float
@export var MAX_KINETIC_DAMAGE: float
@export_group("Explosive Damage")
@export var EXPLOSIVE_DAMAGE: float
@export var EXPLOSIVE_RANGE: float

@export_group("Dispersion")
@export var BASE_DISPERSION := 10.0
@export var ACCURACY_SPEED_FACTOR := 40.0
@export var ACCURACY_STEER_FACTOR := 30.0
@export var ACCURACY_RANGE_FACTOR := 15.0
@export var ACCURACY_AIM_FACTOR := 15.0
@export var ACCURACY_RECOVERY_RATE := 15.0
@export var MAX_DISPERSION := 80.0


	
