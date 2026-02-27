extends Area2D

var speed = 600
var direction = Vector2.ZERO

func _ready():
	$AnimatedSprite2D.play("default")
	
func _physics_process(delta):
	position += direction * speed * delta

func _on_body_entered(body):
	if body.has_method("Die"):
		body.Die(1)
		queue_free()
	
	# If we hit a Wall (we hit something that is not the enemy)
	elif body.name != "Enemy":
		queue_free() # Delete the bullet
