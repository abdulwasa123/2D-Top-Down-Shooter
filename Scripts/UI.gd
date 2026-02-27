extends CanvasLayer

@onready var lives = $Lives
@onready var time_label = $Time
@onready var kills_label = $Kills

var time_elapsed = 0.0

# Called when the node enters the scene tree for the first time.
func _ready():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	lives.text = ("LIVES: " + str(Global.PlayerLives))
	
	time_elapsed += delta
	var minutes = floor(time_elapsed / 60)
	var seconds  = int(time_elapsed) % 60
	time_label.text = ("TIME: " + "%02d:%02d" % [minutes, seconds])
	
	kills_label.text = ("KILLS: " + str(Global.killCount))
