extends Area2D
class_name LevelGoal

@export var is_active: bool = false

# Visual
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var portal_effect: Node2D = $PortalEffect

signal goal_reached()

func _ready():
	update_visual()

func _process(delta):
	# Portal animation
	if is_active and portal_effect:
		portal_effect.rotation += delta * 2.0

func set_active(active: bool):
	is_active = active
	update_visual()

func update_visual():
	if sprite:
		if is_active:
			sprite.modulate = Color.GREEN
			sprite.visible = true
		else:
			sprite.modulate = Color.GRAY
			sprite.visible = true

func _on_body_entered(body):
	if body is Player and is_active:
		# Player reached the goal
		goal_reached.emit()
		
		# Create victory effect
		create_victory_effect()

func create_victory_effect():
	var effect = preload("res://scenes/effects/VictoryEffect.tscn").instantiate()
	effect.position = position
	get_parent().add_child(effect)