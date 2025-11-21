extends CharacterBody2D
class_name Enemy

# Enemy Stats
@export var max_health: float = 100.0
@export var current_health: float = 100.0
@export var speed: float = 100.0
@export var damage: float = 20.0
@export var experience_value: int = 25

# AI Behavior
@export var behavior_type: String = "patrol"  # patrol, chase, shoot, custom
@export var patrol_distance: float = 100.0
@export var detection_range: float = 150.0
@export var attack_range: float = 50.0

# State
var patrol_start_position: Vector2
var patrol_direction: int = 1
var current_state: String = "patrol"
var player_reference: Player
var can_attack: bool = true
var attack_cooldown: float = 2.0

# References
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var health_bar: ProgressBar = $HealthBar
@onready var detection_area: Area2D = $DetectionArea

signal enemy_died(enemy: Enemy)
signal dealt_damage(damage: float)

func _ready():
	patrol_start_position = position
	current_health = max_health
	update_health_bar()
	
	# Connect detection area
	if detection_area:
		detection_area.body_entered.connect(_on_player_detected)
		detection_area.body_exited.connect(_on_player_lost)

func _physics_process(delta):
	match current_state:
		"patrol":
			patrol_behavior(delta)
		"chase":
			chase_behavior(delta)
		"attack":
			attack_behavior(delta)
		"shoot":
			shoot_behavior(delta)
		"custom":
			custom_behavior(delta)

func patrol_behavior(delta: float):
	# Move back and forth
	velocity.x = speed * patrol_direction
	
	# Check if reached patrol limit
	if abs(position.x - patrol_start_position.x) >= patrol_distance:
		patrol_direction *= -1
		sprite.flip_h = patrol_direction < 0
	
	move_and_slide()

func chase_behavior(delta: float):
	if not player_reference:
		current_state = "patrol"
		return
	
	# Move towards player
	var direction = (player_reference.position - position).normalized()
	velocity = direction * speed
	
	# Check if in attack range
	if position.distance_to(player_reference.position) <= attack_range:
		current_state = "attack"
	
	# Check if lost player
	if position.distance_to(player_reference.position) > detection_range:
		current_state = "patrol"
	
	move_and_slide()

func attack_behavior(delta: float):
	if not player_reference:
		current_state = "patrol"
		return
	
	# Stop moving
	velocity = Vector2.ZERO
	
	# Face player
	if player_reference.position.x < position.x:
		sprite.flip_h = true
	else:
		sprite.flip_h = false
	
	# Attack if ready
	if can_attack and position.distance_to(player_reference.position) <= attack_range:
		perform_attack()
		can_attack = false
		$AttackCooldown.start(attack_cooldown)
	
	# Check if player moved out of range
	if position.distance_to(player_reference.position) > attack_range:
		current_state = "chase"

func shoot_behavior(delta: float):
	if not player_reference:
		current_state = "patrol"
		return
	
	# Stop and face player
	velocity = Vector2.ZERO
	if player_reference.position.x < position.x:
		sprite.flip_h = true
	else:
		sprite.flip_h = false
	
	# Shoot if ready
	if can_attack and position.distance_to(player_reference.position) <= detection_range:
		perform_shoot()
		can_attack = false
		$AttackCooldown.start(attack_cooldown)

func custom_behavior(delta: float):
	# Custom behavior for special enemies
	# This can be overridden in specific enemy types
	patrol_behavior(delta)

func perform_attack():
	if player_reference:
		player_reference.take_damage(damage)
		dealt_damage.emit(damage)
		create_attack_effect()

func perform_shoot():
	if player_reference:
		var projectile = preload("res://scenes/enemies/EnemyProjectile.tscn").instantiate()
		projectile.position = position
		projectile.direction = (player_reference.position - position).normalized()
		projectile.damage = damage
		get_parent().add_child(projectile)
		create_shoot_effect()

func take_damage(damage: float):
	current_health -= damage
	update_health_bar()
	
	# Flash effect
	modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE
	
	if current_health <= 0:
		die()

func die():
	enemy_died.emit(self)
	
	# Give experience to player
	if player_reference:
		player_reference.gain_experience(experience_value)
	
	# Death effect
	create_death_effect()
	
	# Remove enemy
	queue_free()

func update_health_bar():
	if health_bar:
		health_bar.value = (current_health / max_health) * 100

# Detection Handlers
func _on_player_detected(body):
	if body is Player:
		player_reference = body
		if behavior_type == "chase" or behavior_type == "attack" or behavior_type == "shoot":
			current_state = "chase"

func _on_player_lost(body):
	if body is Player:
		player_reference = null
		current_state = "patrol"

func _on_attack_cooldown_timeout():
	can_attack = true

# Visual Effects
func create_attack_effect():
	var effect = preload("res://scenes/effects/AttackEffect.tscn").instantiate()
	effect.position = position
	get_parent().add_child(effect)

func create_shoot_effect():
	var effect = preload("res://scenes/effects/ShootEffect.tscn").instantiate()
	effect.position = position
	get_parent().add_child(effect)

func create_death_effect():
	var effect = preload("res://scenes/effects/DeathEffect.tscn").instantiate()
	effect.position = position
	get_parent().add_child(effect)