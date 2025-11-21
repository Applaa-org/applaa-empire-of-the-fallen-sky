extends Control

@onready var restart_button: Button = $VBoxContainer/RestartButton
@onready var next_level_button: Button = $VBoxContainer/NextLevelButton
@onready var main_menu_button: Button = $VBoxContainer/MainMenuButton
@onready var final_score_label: Label = $VBoxContainer/FinalScoreLabel
@onready var victory_message: Label = $VBoxContainer/VictoryMessage

func _ready():
	# Connect button signals
	if restart_button:
		restart_button.pressed.connect(_on_restart_button_pressed)
	if next_level_button:
		next_level_button.pressed.connect(_on_next_level_button_pressed)
	if main_menu_button:
		main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	
	# Set victory message
	if victory_message:
		victory_message.text = "Victory! You have cleared the level!"

func _on_restart_button_pressed():
	# Restart current level
	var main = get_tree().current_scene
	if main.has_method("restart_game"):
		main.restart_game()

func _on_next_level_button_pressed():
	# Go to next level (if implemented)
	var main = get_tree().current_scene
	if main.has_method("next_level"):
		main.next_level()
	else:
		# If no next level, restart
		_on_restart_button_pressed()

func _on_main_menu_button_pressed():
	# Return to start screen
	var main = get_tree().current_scene
	if main.has_method("go_to_main_menu"):
		main.go_to_main_menu()
	else:
		# If no main menu, restart
		_on_restart_button_pressed()