extends Node2D

@export var enemy_scene: PackedScene

# --- NEW DIFFICULTY VARIABLES ---
# The absolute fastest it can spawn (e.g., half a second)
@export var min_spawn_rate: float = 0.5 

# How much time we shave off the clock every single spawn
@export var difficulty_step: float = 0.05 

@onready var spawn_timer = $SpawnTimer
@onready var spawn_points = $SpawnPoints

func _ready():
	if not spawn_timer.timeout.is_connected(_on_timer_timeout):
		spawn_timer.timeout.connect(_on_timer_timeout)

func _on_timer_timeout():
	if enemy_scene == null:
		return
		
	# 1. --- SPAWN THE ENEMY ---
	var markers = spawn_points.get_children()
	var random_marker = markers.pick_random()
	
	var new_enemy = enemy_scene.instantiate()
	
	var random_x = randf_range(-60, 60)
	var random_y = randf_range(-60, 60)
	var random_offset = Vector2(random_x, random_y)
	
	new_enemy.global_position = random_marker.global_position + random_offset
	
	get_tree().current_scene.add_child(new_enemy)
	
	
	# 2. --- INCREASE THE DIFFICULTY ---
	# Check if our current wait time is still larger than our minimum allowed time
	if spawn_timer.wait_time > min_spawn_rate:
		# Shave off a tiny bit of time for the next cycle
		spawn_timer.wait_time -= difficulty_step
		
		# Optional: Print it to the console so you can watch it get faster!
		# print("Next enemy arriving in: ", spawn_timer.wait_time, " seconds")
