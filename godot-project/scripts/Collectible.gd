extends Area2D
class_name Collectible

@export var type: String = "health"  # health, experience, power
@export var value: float = 30.0
@export var float_amplitude: float = 10.0
@export var float_speed: float = 2.0

# Visual
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var glow_effect: Node2D = $GlowEffect

var start_position: Vector2
var time_elapsed: float = 0.0

signal collected(collectible: Collectible)

func _ready():
	start_position = position
	setup_visual()

func _process(delta):
	# Floating animation
	time_elapsed += delta
	var float_offset = sin(time_elapsed * float_speed) * float_amplitude
	position.y = start_position.y + float_offset
	
	# Rotation animation
	rotation += delta * 1.0

func setup_visual():
	match type:
		"health":
			if sprite:
				sprite.modulate = Color.RED
		"experience":
			if sprite:
				sprite.modulate = Color.CYAN
		"power":
			if sprite:
				sprite.modulate = Color.YELLOW

func _on_body_entered(body):
	if body is Player:
		# Apply effect to player
		apply_effect(body)
		
		# Emit signal
		collected.emit(self)
		
		# Create collection effect
		create_collection_effect()
		
		# Remove collectible
		queue_free()

func apply_effect(player: Player):
	match type:
		"health":
			player.heal(value)
		"experience":
			player.gain_experience(int(value))
		"power":
			player.attack_power += value

func create_collection_effect():
	var effect = preload("res://scenes/effects/CollectionEffect.tscn").instantiate()
	effect.position = position
	effect.type = type
	get_parent().add_child(effect)