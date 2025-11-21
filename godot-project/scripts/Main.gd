extends Node2D

# Game State
var current_level: int = 1
var game_score: int = 0
var enemies_defeated: int = 0
var game_won: bool = false
var game_over: bool = false

# Scene References
@onready var player: Player = $Player
@onready var ui_layer: CanvasLayer = $UILayer
@onready var score_label: Label = $UILayer/GameUI/ScoreLabel
@onready var enemies_label: Label = $UILayer/GameUI/EnemiesLabel
@onready var start_screen: Control = $UILayer/StartScreen
@onready var victory_screen: Control = $UILayer/VictoryScreen
@onready var defeat_screen: Control = $UILayer/DefeatScreen

# Level Elements
var enemies: Array[Enemy] = []
var collectibles: Array[Node] = []
var level_goal: Node2D

func _ready():
	# Hide game screens initially
	if victory_screen:
		victory_screen.visible = false
	if defeat_screen:
		defeat_screen.visible = false
	
	# Connect player signals
	if player:
		player.health_changed.connect(_on_player_health_changed)
		player.score_changed.connect(_on_score_changed)
		player.player_died.connect(_on_player_died)
	
	# Initialize level
	setup_level()

func _process(delta):
	# Check win condition
	if not game_won and not game_over:
		check_win_condition()
	
	# Handle restart input
	if game_over or game_won:
		if Input.is_action_just_pressed("ui_accept"):
			restart_game()

func setup_level():
	# Spawn enemies
	spawn_enemies()
	
	# Spawn collectibles
	spawn_collectibles()
	
	# Create level goal
	create_level_goal()
	
	# Update UI
	update_ui()

func spawn_enemies():
	# Clear existing enemies
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	enemies.clear()
	
	# Spawn enemies based on level
	var enemy_data = get_enemy_data_for_level(current_level)
	
	for data in enemy_data:
		var enemy_scene = preload("res://scenes/enemies/Enemy.tscn").instantiate()
		enemy_scene.position = data.position
		enemy_scene.max_health = data.health
		enemy_scene.current_health = data.health
		enemy_scene.speed = data.speed
		enemy_scene.damage = data.damage
		enemy_scene.behavior_type = data.behavior
		enemy_scene.experience_value = data.experience
		
		add_child(enemy_scene)
		enemies.append(enemy_scene)
		
		# Connect enemy signals
		enemy_scene.enemy_died.connect(_on_enemy_died)

func spawn_collectibles():
	# Clear existing collectibles
	for collectible in collectibles:
		if is_instance_valid(collectible):
			collectible.queue_free()
	collectibles.clear()
	
	# Spawn health potions and experience orbs
	var collectible_data = get_collectible_data_for_level(current_level)
	
	for data in collectible_data:
		var collectible_scene = preload("res://scenes/collectibles/Collectible.tscn").instantiate()
		collectible_scene.position = data.position
		collectible_scene.type = data.type
		collectible_scene.value = data.value
		
		add_child(collectible_scene)
		collectibles.append(collectible_scene)
		
		# Connect collectible signals
		collectible_scene.collected.connect(_on_collectible_collected)

func create_level_goal():
	# Remove existing goal
	if level_goal and is_instance_valid(level_goal):
		level_goal.queue_free()
	
	# Create level goal/exit
	level_goal = preload("res://scenes/LevelGoal.tscn").instantiate()
	level_goal.position = Vector2(1200, 400)
	add_child(level_goal)
	
	# Connect goal signal
	level_goal.goal_reached.connect(_on_level_goal_reached)

func get_enemy_data_for_level(level_num: int) -> Array:
	var enemy_data = []
	
	match level_num:
		1:
			enemy_data = [
				{"position": Vector2(400, 400), "health": 50, "speed": 80, "damage": 15, "behavior": "patrol", "experience": 25},
				{"position": Vector2(600, 350), "health": 75, "speed": 100, "damage": 20, "behavior": "chase", "experience": 35},
				{"position": Vector2(800, 400), "health": 60, "speed": 90, "damage": 18, "behavior": "shoot", "experience": 30}
			]
		2:
			enemy_data = [
				{"position": Vector2(300, 400), "health": 100, "speed": 120, "damage": 25, "behavior": "chase", "experience": 50},
				{"position": Vector2(500, 300), "health": 80, "speed": 110, "damage": 22, "behavior": "shoot", "experience": 40},
				{"position": Vector2(700, 400), "health": 90, "speed": 100, "damage": 20, "behavior": "patrol", "experience": 45},
				{"position": Vector2(900, 350), "health": 120, "speed": 130, "damage": 30, "behavior": "custom", "experience": 60}
			]
		_:
			# Default level
			enemy_data = [
				{"position": Vector2(400, 400), "health": 150, "speed": 150, "damage": 35, "behavior": "chase", "experience": 75},
				{"position": Vector2(600, 350), "health": 100, "speed": 120, "damage": 25, "behavior": "shoot", "experience": 50},
				{"position": Vector2(800, 400), "health": 125, "speed": 140, "damage": 30, "behavior": "custom", "experience": 65}
			]
	
	return enemy_data

func get_collectible_data_for_level(level_num: int) -> Array:
	var collectible_data = []
	
	# Health potions
	collectible_data.append({"position": Vector2(200, 400), "type": "health", "value": 30})
	collectible_data.append({"position": Vector2(1000, 350), "type": "health", "value": 30})
	
	# Experience orbs
	collectible_data.append({"position": Vector2(350, 300), "type": "experience", "value": 50})
	collectible_data.append({"position": Vector2(650, 300), "type": "experience", "value": 50})
	collectible_data.append({"position": Vector2(850, 300), "type": "experience", "value": 50})
	
	return collectible_data

func check_win_condition():
	# Win if all enemies defeated and player reached goal
	var alive_enemies = enemies.filter(func(enemy): return is_instance_valid(enemy) and enemy.current_health > 0)
	
	if alive_enemies.size() == 0 and level_goal:
		# Enable goal when all enemies defeated
		level_goal.set_active(true)

func update_ui():
	if score_label:
		score_label.text = "Score: %d" % game_score
	if enemies_label:
		var alive_enemies = enemies.filter(func(enemy): return is_instance_valid(enemy) and enemy.current_health > 0)
		enemies_label.text = "Enemies: %d/%d" % [alive_enemies.size(), enemies.size()]

# Signal Handlers
func _on_player_health_changed(new_health: float):
	pass

func _on_score_changed(new_score: int):
	game_score = new_score
	update_ui()

func _on_player_died():
	game_over = true
	if defeat_screen:
		defeat_screen.visible = true
		# Update defeat screen with final score
		var final_score_label = defeat_screen.get_node_or_null("FinalScoreLabel")
		if final_score_label:
			final_score_label.text = "Final Score: %d" % game_score

func _on_enemy_died(enemy: Enemy):
	enemies_defeated += 1
	game_score += 100
	update_ui()

func _on_collectible_collected(collectible):
	match collectible.type:
		"health":
			if player:
				player.heal(collectible.value)
		"experience":
			if player:
				player.gain_experience(collectible.value)
		"power":
			if player:
				player.attack_power += collectible.value

func _on_level_goal_reached():
	game_won = true
	if victory_screen:
		victory_screen.visible = true
		# Update victory screen with final score
		var final_score_label = victory_screen.get_node_or_null("FinalScoreLabel")
		if final_score_label:
			final_score_label.text = "Final Score: %d" % game_score

func _on_start_button_pressed():
	if start_screen:
		start_screen.visible = false
	# Start game music
	play_music("exploration")

func _on_restart_button_pressed():
	restart_game()

func restart_game():
	# Reset game state
	game_won = false
	game_over = false
	game_score = 0
	enemies_defeated = 0
	current_level = 1
	
	# Hide screens
	if victory_screen:
		victory_screen.visible = false
	if defeat_screen:
		defeat_screen.visible = false
	
	# Reset player
	if player:
		player.position = Vector2(100, 400)
		player.current_health = player.max_health
		player.level = 1
		player.experience = 0
		player.score = 0
		player.update_health_bar()
		player.update_level_display()
	
	# Reset level
	setup_level()

func play_music(track_name: String):
	# Play appropriate music based on game state
	pass