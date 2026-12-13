class_name HealthComponant
extends Node

@export var player: CharacterBody2D
@export var max_health : int = 1
var current_health : int
var alive : bool = true


func _ready() -> void:
	current_health = max_health
	
	
func heal(heal : int) -> void:
	current_health += heal
	if current_health > max_health:
		current_health = max_health
	player.health_changed.emit(current_health)


func damage(damage : int) -> void:
	current_health -= damage
	if current_health <= 0:
		alive = false 
	player.health_changed.emit(current_health)
