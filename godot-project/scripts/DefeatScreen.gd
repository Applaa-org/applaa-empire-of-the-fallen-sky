extends Control

@onready var restart_button: Button = $VBoxContainer/RestartButton
@onready var main_menu_button: Button = $VBoxContainer/MainMenuButton
@onready var final_score_label: Label = $VBoxContainer/FinalScoreLabel
@onready var defeat_message: Label = $VBoxContainer/DefeatMessage

func _ready():
	# Connect button signals
	if restart_button:
		restart_button.pressed.connect(_on_restart_button_pressed)
	if main_menu_button:
		main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	
	# Set defeat message
	if defeat_message:
		defeat_message.text = "Defeat! The empire has fallen..."

func _on_restart_button_pressed():
	# Restart game
	var main = get_tree().current_scene
	if main.has_method("restart_game"):
		main.restart_game()

func _on_main_menu_button_pressed():
	# Return to start screen
	var main = get_tree().current_scene
	if main.has_method("go_to_main_menu"):
		main.go_to_main_menu()
	else:
		# If no main menu, restart
		_on_restart_button_pressed()