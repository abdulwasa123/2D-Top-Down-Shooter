extends CanvasLayer

# Called when the node enters the scene tree for the first time.
func _ready():
	$MainMenuMusic.play()
	$Sprite2D/AnimatedSprite2D.play("default")

func _on_start_button_pressed():
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_quit_button_pressed():
	get_tree().quit()
