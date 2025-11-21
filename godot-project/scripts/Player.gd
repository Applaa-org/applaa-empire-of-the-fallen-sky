extends CharacterBody2D
class_name Player

# Core Stats
@export var max_health: float = 150.0
@export var current_health: float = 150.0
@export var speed: float = 200.0
@export var jump_velocity: float = -400.0
@export var attack_power: float = 25.0
@export var defense: float = 10.0

# RPG Elements
@export var level: int = 1
@export var experience: int = 0
@export var experience_to_next_level: int = 100
@export var score: int = 0

# Abilities
@export var cosmic_strike_cooldown: float = 2.0
@export var phase_dash_cooldown: float = 3.0
var cosmic_strike_ready: bool = true
var phase_dash_ready: bool = true

# State
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var is_dashing: bool = false
var dash_direction: Vector2 = Vector2.ZERO
var dash_duration: float = 0.3
var dash_timer: float = 0.0

# References
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var health_bar: ProgressBar = $UI/HealthBar
@onready var level_label: Label = $UI/LevelLabel
@onready var ability_cooldowns: Node = $AbilityCooldowns

signal health_changed(new_health: float)
signal level_up(new_level: int)
signal score_changed(new_score: int)
signal player_died

func _ready():
	current_health = max_health
	update_health_bar()
	update_level_display()

func _physics_process(delta):
	# Handle gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Handle dash
	if is_dashing:
		velocity = dash_direction * speed * 2.5
		dash_timer -= delta
		if dash_timer <= 0:
			is_dashing = false
	else:
		# Handle jump
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = jump_velocity
		
		# Handle movement
		var direction = Input.get_axis("ui_left", "ui_right")
		if direction:
			velocity.x = direction * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
		
		# Handle abilities
		handle_abilities(delta)
	
	move_and_slide()
	
	# Handle collisions
	handle_collisions()

func handle_abilities(delta: float):
	# Cosmic Strike (Spacebar)
	if Input.is_action_just_pressed("cosmic_strike") and cosmic_strike_ready:
		perform_cosmic_strike()
		cosmic_strike_ready = false
		$AbilityCooldowns/CosmicStrikeTimer.start(cosmic_strike_cooldown)
	
	# Phase Dash (Left Shift)
	if Input.is_action_just_pressed("phase_dash") and phase_dash_ready:
		perform_phase_dash()
		phase_dash_ready = false
		$AbilityCooldowns/PhaseDashTimer.start(phase_dash_cooldown)

func perform_cosmic_strike():
	# Create cosmic strike effect
	var strike_area = Area2D.new()
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 80.0
	collision.shape = shape
	strike_area.add_child(collision)
	strike_area.position = position
	get_parent().add_child(strike_area)
	
	# Deal damage to enemies in range
	for body in strike_area.get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(attack_power * 2.0)
			score += 50
			score_changed.emit(score)
	
	# Visual effect
	create_cosmic_strike_effect()
	
	# Clean up
	await get_tree().create_timer(0.5).timeout
	strike_area.queue_free()

func perform_phase_dash():
	is_dashing = true
	dash_timer = dash_duration
	
	# Determine dash direction
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_dir.length() > 0:
		dash_direction = input_dir.normalized()
	else:
		# Dash in facing direction
		dash_direction = Vector2.RIGHT if sprite.flip_h == false else Vector2.LEFT
	
	# Create dash effect
	create_phase_dash_effect()

func handle_collisions():
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		if collider.has_method("deal_damage"):
			take_damage(collider.deal_damage())

func take_damage(damage: float):
	var actual_damage = max(0, damage - defense)
	current_health -= actual_damage
	health_changed.emit(current_health)
	update_health_bar()
	
	# Flash effect
	modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE
	
	if current_health <= 0:
		player_died.emit()

func heal(amount: float):
	current_health = min(max_health, current_health + amount)
	health_changed.emit(current_health)
	update_health_bar()

func gain_experience(exp_amount: int):
	experience += exp_amount
	score += exp_amount * 10
	score_changed.emit(score)
	
	# Check for level up
	while experience >= experience_to_next_level:
		level_up()

func level_up():
	experience -= experience_to_next_level
	level += 1
	experience_to_next_level = int(experience_to_next_level * 1.5)
	
	# Increase stats
	max_health += 20
	current_health = max_health
	attack_power += 5
	defense += 2
	speed += 10
	
	level_up.emit(level)
	update_level_display()
	update_health_bar()
	
	# Level up effect
	create_level_up_effect()

func update_health_bar():
	if health_bar:
		health_bar.value = (current_health / max_health) * 100

func update_level_display():
	if level_label:
		level_label.text = "Lv. %d" % level

# Visual Effects
func create_cosmic_strike_effect():
	var effect = preload("res://scenes/effects/CosmicStrikeEffect.tscn").instantiate()
	effect.position = position
	get_parent().add_child(effect)

func create_phase_dash_effect():
	var effect = preload("res://scenes/effects/PhaseDashEffect.tscn").instantiate()
	effect.position = position
	get_parent().add_child(effect)

func create_level_up_effect():
	var effect = preload("res://scenes/effects/LevelUpEffect.tscn").instantiate()
	effect.position = position
	get_parent().add_child(effect)

# Cooldown Handlers
func _on_cosmic_strike_timer_timeout():
	cosmic_strike_ready = true

func _on_phase_dash_timer_timeout():
	phase_dash_ready = true