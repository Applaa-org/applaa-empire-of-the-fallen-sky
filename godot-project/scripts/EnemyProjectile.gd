extends Area2D
class_name EnemyProjectile

@export var speed: float = 300.0
@export var damage: float = 20.0
@export var lifetime: float = 3.0

var direction: Vector2 = Vector2.RIGHT
var time_alive: float = 0.0

# Visual
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready():
	# Set up visual
	if sprite:
		sprite.modulate = Color.ORANGE

func _process(delta):
	# Move projectile
	position += direction * speed * delta
	
	# Update lifetime
	time_alive += delta
	if time_alive >= lifetime:
		queue_free()
	
	# Rotate projectile
	rotation += delta * 5.0

func _on_body_entered(body):
	if body is Player:
		# Deal damage to player
		body.take_damage(damage)
		
		# Create hit effect
		create_hit_effect()
		
		# Remove projectile
		queue_free()
	elif body is StaticBody2D:
		# Hit wall or obstacle
		create_hit_effect()
		queue_free()

func create_hit_effect():
	var effect = preload("res://scenes/effects/ProjectileHitEffect.tscn").instantiate()
	effect.position = position
	get_parent().add_child(effect)