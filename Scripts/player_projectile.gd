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
		get_tree().get_first_node_in_group("HitAnimation").play("default")
		queue_free()
	
	# If we hit a Wall or Floor (and it's not the Player who shot us)
	elif body.name != "Player": 
		queue_free() # Delete the bullet
