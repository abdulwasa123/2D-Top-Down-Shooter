extends CanvasLayer

@onready var lives = $Lives

# Called when the node enters the scene tree for the first time.
func _ready():
	lives.text = ("LIVES: " + str(Global.PlayerLives))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
