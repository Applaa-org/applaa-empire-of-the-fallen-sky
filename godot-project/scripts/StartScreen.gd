extends Control

@onready var start_button: Button = $VBoxContainer/StartButton
@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var instructions_label: Label = $VBoxContainer/InstructionsLabel

func _ready():
	# Connect button signal
	if start_button:
		start_button.pressed.connect(_on_start_button_pressed)
	
	# Set up instructions
	if instructions_label:
		instructions_label.text = """
		How to Play:
		• Use ARROW KEYS or WASD to move
		• Press SPACEBAR to jump
		• Press SPACEBAR (in air) for Cosmic Strike
		• Press LEFT SHIFT for Phase Dash
		• Defeat all enemies to unlock the goal
		• Reach the goal to complete the level
		• Collect health potions and experience orbs
		• Level up to increase your power
		"""

func _on_start_button_pressed():
	# Hide start screen
	visible = false
	
	# Signal main game to start
	var main = get_tree().current_scene
	if main.has_method("_on_start_button_pressed"):
		main._on_start_button_pressed()