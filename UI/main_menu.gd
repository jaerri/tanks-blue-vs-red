extends Control

@export var VERSION_FILE: StringName = "res://.VERSION"

func _ready():
	%PlayButton.pressed.connect(_on_play_pressed)
	%InstructionsButton.pressed.connect(_on_instructions_pressed)
	%QuitButton.pressed.connect(_on_quit_pressed)
	%CreditsButton.pressed.connect(_on_credits_pressed)
	%VersionLabel.text = "version %s" % _get_version_text()

func _get_version_text() -> String:
	if FileAccess.file_exists(VERSION_FILE):
		return FileAccess.get_file_as_string(VERSION_FILE).strip_edges()
	return "dev"

func _on_credits_pressed():
	%Credits.visible = true

func _on_play_pressed():
	%LevelSelector.visible = true

func _on_instructions_pressed():
	%InstructionsMenu.visible = true

func _on_quit_pressed():
	get_tree().quit()
	
