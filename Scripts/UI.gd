extends CanvasLayer

@onready var lives = $Lives
@onready var time_label = $Time

var time_elapsed = 0.0

# Called when the node enters the scene tree for the first time.
func _ready():
	lives.text = ("LIVES: " + str(Global.PlayerLives))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	time_elapsed += delta

	var minutes = floor(time_elapsed / 60)
	var seconds  = int(time_elapsed) % 60
	
	time_label.text = ("TIME: " + "%02d:%02d" % [minutes, seconds])
