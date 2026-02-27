extends Area2D

var speed = 500
var direction = Vector2.ZERO

func _ready():
	print("3. Bullet has entered the game world!")
	if has_node("EnemyProjectileAnimatedSprite"):
		$EnemyProjectileAnimatedSprite.play("default")
	
func _physics_process(delta):
	position += direction * speed * delta

func _on_body_entered(body):
	print("4. Bullet just collided with: ", body.name) # Tells us what it hit!
	# 1. Did we hit the player?
	if body.has_method("kill_player"):
		body.kill_player(1)
		queue_free()
	
	# 2. If we hit a wall/floor (and the body is NOT an enemy)
	elif not body.has_method("Die"): 
		queue_free()
