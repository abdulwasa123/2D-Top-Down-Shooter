extends CharacterBody2D

@export var speed = 300
@export var projectile_scene: PackedScene

@onready var mouth = $GunMarker

var is_hurt = false
# Called when the node enters the scene tree for the first time.
func _ready():
	pass

func get_input():
	# GET MOUSE TO LOOK AT CURSOR 
	look_at(get_global_mouse_position())
	
	# Only allow moving and changing animations if we are NOT hurt
	if not is_hurt:
		
		# GET W-A-S-D KEYBOARD INPUT
		var input_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		velocity = input_direction * speed
		
		# PLAY RUN ANIMATION IF KEYBOARD INPUT
		if input_direction:
			$PlayerAnimation.play("Run")
		# ELSE (if not moving) PLAY IDLE ANIMATION
		else:
			$PlayerAnimation.play("Idle")
		
		var left_click = Input.is_action_just_pressed("left_click")
		
		if left_click:
			shoot()
			$PlayerAnimation.play("Shoot")
			$ShootSound.play()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta):
	get_input()
	move_and_slide()
	
func shoot():
	if projectile_scene == null:
		return

	var bullet = projectile_scene.instantiate()
	bullet.global_position = mouth.global_position
	
	# Calculate the direction from the players center to the mouse cursor
	bullet.direction = (get_global_mouse_position() - global_position).normalized()
	
	# Rotate the bullet to match the angle of the direction vector
	bullet.rotation = bullet.direction.angle()
	
	get_parent().add_child(bullet)

func kill_player(damage_amount):
	Global.PlayerLives -= damage_amount
	if Global.PlayerLives <= 0:
		$BloodAnimation.visible = true
		$BloodAnimation.play("default")
		await $BloodAnimation.animation_finished
		get_tree().paused = true
		get_tree().get_first_node_in_group("GameOverScreen").visible = true
		
		# when dead default the lives to zero so it wont count negative 
		# if enemy continues shooting when death animaton is playing
		Global.PlayerLives = 0
		
	else:
		start_hurt_sequence()

func start_hurt_sequence():
	is_hurt = true
	velocity.x = 0 # Stop the player from sliding while hurt
	$PlayerAnimation.play("Hit") # Play the Hit Animation
	
	# Wait for the animation to finish playing
	await $PlayerAnimation.animation_finished
	
	# Now that it's done, let the player move again
	is_hurt = false

func _on_button_pressed():
	get_tree().paused = false
	Global.PlayerLives = 10
	Global.killCount = 0
	get_tree().reload_current_scene()
