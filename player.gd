extends CharacterBody2D

@onready var jump_buffer_timer: Timer = $JumpBuffer
@onready var coyote_timer: Timer = $Coyote
@onready var dash_timer: Timer = $Dash
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite: Sprite2D = $AnimatedSprite2D/Sprite2D
@onready var marker: Marker2D = $AnimatedSprite2D/Marker2D


signal health_changed(health : int)


const PORTAL = preload("uid://154emyb2w7d")

enum State { IDLE, RUN, JUMP, DASH, FALL }

@export var move_speed := 250.0
@export var jump_velocity := -400.0
@export var gravity := 980.0
@export var dash_speed := 500.0

@export var jump_gravity: float = 1.0
@export var fall_gravity : float = 1.5
@export var ground_friction : float = 1.0

var dir : int
var facing_dir: float = 1
var dashed = false
var state: State = State.IDLE
var last_dir: float = 0.0

func _physics_process(delta: float) -> void:
	dir = Input.get_axis("left","right") 
	facing_dir = dir if dir !=0 else facing_dir
	animated_sprite.scale.x = facing_dir
	
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer.start()
	if is_on_floor() and dash_timer.is_stopped() :
		dashed = false
	update_state()
	handle_current_state(delta)

	move_and_slide()



func change_state(new_state: State) -> void:
	if state == new_state:
		return
	print(state,new_state)
	state = new_state

	
	if new_state == State.JUMP:
		velocity.y = jump_velocity
	if new_state == State.DASH:
		dash_timer.start()
		dashed = true


func update_state():
	match state:
		State.IDLE:
			if not is_on_floor():
				coyote_timer.start()
				change_state(State.FALL)
			elif can_jump():
				change_state(State.JUMP)
			elif Input.get_axis("left","right") != 0:
				change_state(State.RUN)
			elif not dashed and Input.is_action_just_pressed("dash"):
				change_state(State.DASH)

		State.RUN:
			if not is_on_floor():
				coyote_timer.start()
				change_state(State.FALL)
			elif can_jump():
				change_state(State.JUMP)
			elif Input.get_axis("left","right") == 0:
				change_state(State.IDLE)
			elif not dashed and Input.is_action_just_pressed("dash"):
				change_state(State.DASH)


		State.JUMP:
			if velocity.y >= 0:
				change_state(State.FALL)
			elif not dashed and Input.is_action_just_pressed("dash"):
				change_state(State.DASH)

		State.FALL:
			if can_jump():
				change_state(State.JUMP)
			if is_on_floor():
				change_state(State.RUN)
			elif not dashed and Input.is_action_just_pressed("dash"):
				change_state(State.DASH)
		State.DASH:
			if dash_timer.is_stopped():
				change_state(State.FALL)


func handle_current_state(delta : float) -> void:
	match state:
		State.IDLE:
			can_attack()
			animated_sprite.play("Idle")
			velocity.x = 0

		State.RUN:
			can_attack()
			animated_sprite.play("Run")
			handle_horizontal_movement(0.2)

		State.JUMP:
			can_attack()
			animated_sprite.play("Jump")
			handle_horizontal_movement(1)
			apply_gravity(jump_gravity,delta)
			if Input.is_action_just_released("jump"):
				velocity.y *= 0.2

		State.FALL:
			can_attack()
			animated_sprite.play("Fall")
			apply_gravity(fall_gravity, delta)
			velocity.x = Input.get_axis("left","right") * move_speed
		
		State.DASH:
			animated_sprite.play("Dash")
			velocity.y = 0.0
			if not dash_timer.is_stopped():
				velocity.x = dash_speed * facing_dir


func apply_gravity(strength : float, deltatime : float) -> void:
	velocity.y += gravity * strength * deltatime


func can_jump() -> bool:
	return not jump_buffer_timer.is_stopped() and (is_on_floor() or not coyote_timer.is_stopped())


func handle_horizontal_movement(friction:float):
	if dir:
		velocity.x = move_toward(velocity.x,move_speed * dir,move_speed * 0.5)
	else:
		velocity.x = move_toward(velocity.x,0.0,move_speed * friction)
	

func can_attack():
	if not animation_player.is_playing() and Input.is_key_pressed(KEY_H):
		animation_player.play("Attack")


func spawn_portal():
	var portal = PORTAL.instantiate()
	get_tree().current_scene.add_child(portal)
	portal.global_position = marker.global_position
	
