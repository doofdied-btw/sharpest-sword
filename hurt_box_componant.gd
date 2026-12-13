class_name HurtBoxComponant
extends Area2D

@export var Health_Companant :HealthComponant



func damage(damage: int):
	Health_Companant.damage(damage)
	
