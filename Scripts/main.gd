extends Node2D

@onready var game_background_music = $GameBackgroundMusic

# Called when the node enters the scene tree for the first time.
func _ready():
	game_background_music.play()
