extends CharacterBody2D

# Called when the node enters the scene tree for the first time.
func _ready():
	$Body/ExhaustAnimation.play("default")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func Die(damage_amount):
	Global.EnemyHealth -= damage_amount
	if Global.EnemyHealth <= 0:
		get_tree().get_first_node_in_group("explosive_animation").visible = true
		get_tree().get_first_node_in_group("Enemy").queue_free()
		get_tree().get_first_node_in_group("explosive_animation").play("default")
		
		await get_tree().get_first_node_in_group("explosive_animation").animation_finished
		get_tree().get_first_node_in_group("explosive_animation").queue_free()
