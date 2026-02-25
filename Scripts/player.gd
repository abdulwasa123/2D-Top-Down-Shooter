extends CharacterBody2D

@export var speed = 300
@export var projectile_scene: PackedScene

@onready var mouth = $GunMarker

# Called when the node enters the scene tree for the first time.
func _ready():
	pass

func get_input():
	# GET MOUSE TO LOOK AT CURSOR 
	look_at(get_global_mouse_position())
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
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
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
