extends Control

@onready var player: CharacterBody2D = $"../CharacterBody2D"
@onready var label: Label = $Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.health_changed.connect(on_helath_change)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func on_helath_change(health: int):
	label.text = str(health)
	
