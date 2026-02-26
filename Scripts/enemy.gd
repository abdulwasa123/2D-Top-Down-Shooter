#extends CharacterBody2D
#
#@export var speed = 200
#@export var projectile_scene: PackedScene
#
#@onready var gun_marker = $Body/Gun/Marker2D
#@onready var raycast = $Right
#@onready var shoot_timer = $Timer
#
#var player_ref = null
#var direction = 1
#
## Called when the node enters the scene tree for the first time.
#func _ready():
	#$Body/ExhaustAnimation.play("default")
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _physics_process(delta):
	#if player_ref != null:
		###velocity.x = 0
		#follow_player()
	#
	#if shoot_timer.is_stopped():
			#shoot()
	#else:
		#velocity.x = direction * speed
		#check_wall()
	#
	#move_and_slide()
#
#func follow_player():
	## Check where player is relative to enemy
	#var player_direction_x = player_ref.global_position.x - global_position.x
	#var player_direction_y = player_ref.global_position.y - global_position.y
#
	#if player_direction_x > 0 and direction == -1:
		#flip() # Player is to the right, but we face left -> FLIP!
	#elif player_direction_x < 0 and direction == 1:
		#flip() # Player is to the left, but we face right -> FLIP!
	#elif player_direction_y > 0 and direction == -1:
		#flip_y() # Player is up, but we face down -> FLIP!
	#elif player_direction_y < 0 and direction == 1:
		#flip_y() # Player is down, but we face up -> FLIP!
#
#func check_wall():
	#var found_wall = is_on_wall()
	#var found_ledge = not raycast.is_colliding()
	#if found_wall or found_ledge:
		#flip()
#
#func flip():
	#direction = direction * -1
#
#func flip_y():
	#direction = direction * 1
	#velocity.y = direction * speed
#
#func shoot():
	#if projectile_scene == null:
		#return
		#
	#var bullet = projectile_scene.instantiate()
	#bullet.global_position = gun_marker.global_position
	#
	## Calculate aim
	#var aim = (player_ref.global_position - global_position).normalized()
	##
	#if "direction" in bullet:
		#bullet.direction = aim
		#
	#get_parent().add_child(bullet)
	#shoot_timer.start(1.5)
#
#func Die(damage_amount):
	#Global.EnemyHealth -= damage_amount
	#if Global.EnemyHealth <= 0:
		#get_tree().get_first_node_in_group("explosive_animation").visible = true
		#
		#$Body.visible = false
		#$Burnt.visible = true
		#
		#get_tree().get_first_node_in_group("explosive_animation").play("default")
		#
		#await get_tree().get_first_node_in_group("explosive_animation").animation_finished
		#get_tree().get_first_node_in_group("explosive_animation").queue_free()
		#
		#get_tree().get_first_node_in_group("Enemy").queue_free()
		#
		#updatePlayerKillCount()
#
## kill count needs fixing	
#func updatePlayerKillCount():
	#Global.killCount += 1
	#get_tree().get_first_node_in_group("Kills").text = ("KILLS: " + str(Global.killCount))
#
#func _on_detect_area_body_entered(body):
	#if body.name == "Player":
		#player_ref = body
#
#func _on_detect_area_body_exited(body):
	#if body == player_ref:
		#player_ref = null

extends CharacterBody2D

@export var speed = 100
@export var enemy_projectile_scene: PackedScene

@onready var gun_marker = $Body/Gun/Marker2D
@onready var shoot_timer = $Timer
@onready var body = $Body

var player_ref = null
var current_health = 0
var can_shoot = true

func _ready():
	# Set this specific enemy's health to what you set in global.gd
	current_health = Global.EnemyHealth
	
	if has_node("Body/ExhaustAnimation"):
		$Body/ExhaustAnimation.play("default")
		
	# Connect the timer signal via code to ensure it works properly
	if not shoot_timer.timeout.is_connected(_on_timer_timeout):
		shoot_timer.timeout.connect(_on_timer_timeout)

func _physics_process(delta):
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
	var direction_to_player = (player_ref.global_position - global_position).normalized()
	velocity = direction_to_player * speed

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
	shoot_timer.start(1)
		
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
	# AGGRO MECHANIC: If shot from far away, find the player and attack!
	if player_ref == null:
		# Looks for a node named "Player" in the same scene
		var found_player = get_parent().get_node_or_null("Player")
		if found_player:
			player_ref = found_player

	# Take damage from this enemy's personal health pool
	current_health -= damage_amount
	
	if current_health <= 0:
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
			await explosion.animation_finished
			explosion.visible = false # Hide it so the next enemy can reuse it! (Do not queue_free this)
		
		updatePlayerKillCount()
		queue_free() # Delete THIS enemy only

func updatePlayerKillCount():
	Global.killCount += 1
	var kills_label = get_tree().get_first_node_in_group("Kills")
	if kills_label:
		kills_label.text = "KILLS: " + str(Global.killCount)

func _on_detect_area_body_entered(body):
	print("Something entered the area: ", body.name) # Tells us what crossed the boundary
	if body.name == "Player":
		print("SUCCESS: Player detected by enemy!")
		player_ref = body

func _on_detect_area_body_exited(body):
	# If the player runs away, the enemy stops chasing. 
	if body == player_ref:
		player_ref = null
