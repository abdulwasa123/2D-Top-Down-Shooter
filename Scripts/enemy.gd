extends CharacterBody2D

@export var speed = 100
@export var enemy_projectile_scene: PackedScene

@onready var gun_marker = $Body/Gun/Marker2D
@onready var shoot_timer = $Timer

var player_ref = null
var current_health = 0
var can_shoot = true
var is_dead = false

func _ready():
	# Set this specific enemy's health to what you set in global.gd
	current_health = Global.EnemyHealth
	
	if has_node("Body/ExhaustAnimation"):
		$Body/ExhaustAnimation.play("default")
		
	# Connect the timer signal via code to ensure it works properly
	if not shoot_timer.timeout.is_connected(_on_timer_timeout):
		shoot_timer.timeout.connect(_on_timer_timeout)

func _physics_process(_delta):
	if player_ref != null:
		follow_player()
		
		# Shoot if the cooldown is finished
		if can_shoot:
			shoot()
	else:
		# IDLE STATE: Player is out of range, stand still.
		velocity = Vector2.ZERO
	
	move_and_slide()

func follow_player():
	var distance_to_player = global_position.distance_to(player_ref.global_position)
	# If the enemy is further than 200 pixels away, keep walking toward player
	if distance_to_player > 200:
		var direction_to_player = (player_ref.global_position - global_position).normalized()
		velocity = direction_to_player * speed
	else:
		# If they are closer than 200 pixels, stop walking!
		velocity = Vector2.ZERO
		
	# Flip the enemy's visual body to face the player
	#if direction_to_player.x > 0:
		#body.scale.x = 1
	#elif direction_to_player.x < 0:
		#body.scale.x = -1

func shoot():
	print("Attempting to shoot...")
	
	if enemy_projectile_scene == null:
		print("ERROR: projectile_scene is missing!")
		return
		
	if player_ref == null:
		print("ERROR: player_ref is null! Enemy can't see the player.")
		return
		
	can_shoot = false 
	shoot_timer.start(2)
		
	var bullet = enemy_projectile_scene.instantiate()
	print("SUCCESS: Bullet instantiated!")
	
	bullet.global_position = gun_marker.global_position
	var aim = (player_ref.global_position - gun_marker.global_position).normalized()
	bullet.direction = aim
	bullet.rotation = aim.angle()
	$Body/Gun.rotation = aim.angle()
		
	get_parent().add_child(bullet)

func _on_timer_timeout():
	# Timer finished! Enemy can shoot again.
	can_shoot = true

func Die(damage_amount):
	if is_dead:
		return
	# AGGRO MECHANIC: If shot from far away, find the player and attack!
	if player_ref == null:
		# Looks for a node named "Player" in the same scene
		var found_player = get_parent().get_node_or_null("Player")
		if found_player:
			player_ref = found_player

	$Body/HitAnimation.play("default")
		
	# Take damage from this enemy's personal health pool
	current_health -= damage_amount
	
	if current_health <= 0:
		is_dead = true
		# Stop enemy from moving or absorbing more bullets while dying
		set_physics_process(false)
		$DetectArea/CollisionShape2D.set_deferred("disabled", true) 
		
		$Body.visible = false
		if has_node("Burnt"):
			$Burnt.visible = true
		
		# Find the explosion animation in the scene
		var explosion = get_tree().get_first_node_in_group("explosive_animation")
		if explosion:
			explosion.global_position = global_position # Move explosion to this dying enemy
			explosion.visible = true
			explosion.play("default")
			$ExplosionSound.play()
			await explosion.animation_finished
			explosion.visible = false # Hide it so the next enemy can reuse it! (Do not queue_free this)
		
		updatePlayerKillCount()
		queue_free() # Delete THIS enemy only

func updatePlayerKillCount():
	Global.killCount += 1

func _on_detect_area_body_entered(body):
	print("Something entered the area: ", body.name) # Tells us what crossed the boundary
	if body.name == "Player":
		print("SUCCESS: Player detected by enemy!")
		player_ref = body

func _on_detect_area_body_exited(body):
	# If the player runs away, the enemy stops chasing. 
	if body == player_ref:
		player_ref = null
