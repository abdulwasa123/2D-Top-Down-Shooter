extends CharacterBody2D

@export var speed = 200
@export var projectile_scene: PackedScene
@onready var gun_marker = $Body/Gun/Marker2D
@onready var raycast = $Right
@onready var shoot_timer = $Timer

var player_ref = null
var direction = 1

# Called when the node enters the scene tree for the first time.
func _ready():
	$Body/ExhaustAnimation.play("default")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	if player_ref != null:
		##velocity.x = 0
		follow_player()
	else:
		velocity.x = direction * speed
		check_wall()
	
	move_and_slide()

func follow_player():
	# Check where player is relative to enemy
	var player_direction_x = player_ref.global_position.x - global_position.x
	var player_direction_y = player_ref.global_position.y - global_position.y

	if player_direction_x > 0 and direction == -1:
		flip() # Player is to the right, but we face left -> FLIP!
	elif player_direction_x < 0 and direction == 1:
		flip() # Player is to the left, but we face right -> FLIP!
	elif player_direction_y > 0 and direction == -1:
		flip_y() # Player is up, but we face down -> FLIP!
	elif player_direction_y < 0 and direction == 1:
		flip_y() # Player is down, but we face up -> FLIP!

func check_wall():
	var found_wall = is_on_wall()
	var found_ledge = not raycast.is_colliding()
	if found_wall or found_ledge:
		flip()

func flip():
	direction = direction * -1

func flip_y():
	direction = direction * 1
	velocity.y = direction * speed

func shoot():
	if projectile_scene == null:
		return
		
	var bullet = projectile_scene.instantiate()
	bullet.global_position = gun_marker.global_position
	
	# Calculate aim
	var aim = (player_ref.global_position - global_position).normalized()
	
	if "direction" in bullet:
		bullet.direction = aim
		
	get_parent().add_child(bullet)
	shoot_timer.start(1.5)

func Die(damage_amount):
	Global.EnemyHealth -= damage_amount
	if Global.EnemyHealth <= 0:
		get_tree().get_first_node_in_group("explosive_animation").visible = true
		
		$Body.visible = false
		$Burnt.visible = true
		
		get_tree().get_first_node_in_group("explosive_animation").play("default")
		
		await get_tree().get_first_node_in_group("explosive_animation").animation_finished
		get_tree().get_first_node_in_group("explosive_animation").queue_free()
		
		get_tree().get_first_node_in_group("Enemy").queue_free()
		
		updatePlayerKillCount()

# kill count needs fixing	
func updatePlayerKillCount():
	Global.killCount += 1
	get_tree().get_first_node_in_group("Kills").text = ("KILLS: " + str(Global.killCount))

func _on_detect_area_body_entered(body):
	if body.name == "Player":
		player_ref = body

func _on_detect_area_body_exited(body):
	if body == player_ref:
		player_ref = null
