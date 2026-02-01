## This is player.gd attached to the root node of the instanciable scene, which is a PlayerCharacter3D node.

#extends CharacterBody3D
#
#
#const SPEED = 5.0
#const JUMP_VELOCITY = 4.5
#
#
#func _physics_process(delta: float) -> void:
	## Add the gravity.
	#if not is_on_floor():
		#velocity += get_gravity() * delta
#
	## Handle jump.
	#if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		#velocity.y = JUMP_VELOCITY
#
	## Get the input direction and handle the movement/deceleration.
	## As good practice, you should replace UI actions with custom gameplay actions.
	#var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	#var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	#if direction:
		#velocity.x = direction.x * SPEED
		#velocity.z = direction.z * SPEED
	#else:
		#velocity.x = move_toward(velocity.x, 0, SPEED)
		#velocity.z = move_toward(velocity.z, 0, SPEED)
#
	#move_and_slide()


####################################################################################################


extends CharacterBody3D

@export var speed := 5.0
@export var jump_velocity := 4.5
@export var camera_sensetivity := 0.01
@export var controller_sensitivity := 0.01

@onready var player_model := $Mesh
@onready var neck := $Mesh/Neck
@onready var neck_InitRot: Vector3 = neck.rotation
@onready var camera1 := $"Mesh/Neck/1PCam"
@onready var camera1_InitRot: Vector3 = camera1.rotation
@onready var camera3 := $"Mesh/SpringArm3D/3PCam"
@onready var spring_arm := $Mesh/SpringArm3D
@onready var turn_rate : int = spring_arm.turn_rate

# false = third person, true = first person
var view := false
var paused := false
var cached_delta := 0.0

func _ready() -> void:
	camera1.current = false

func _process(delta: float) -> void:
	cached_delta = delta

	if view and not paused and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		var look_input := Input.get_vector("view_left", "view_right", "view_up", "view_down")

		if look_input.length() > 0.05:
			player_model.rotate_y(-look_input.x * controller_sensitivity)
			camera1.rotate_x(-look_input.y * controller_sensitivity)
			camera1.rotation.x = clamp(camera1.rotation.x, deg_to_rad(-60), deg_to_rad(60))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		paused = not paused

	if paused and event is InputEventMouseButton:
		paused = false

	if paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return

	elif view:
		if event.is_action_pressed("toggle_view") and not paused:
			view = not view

		camera3.current = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		player_model.visible = false

		if event is InputEventMouseButton:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			if event is InputEventMouseMotion:
				player_model.rotate_y(-event.relative.x * camera_sensetivity)
				camera1.rotate_x(-event.relative.y * camera_sensetivity)
				camera1.rotation.x = clamp(camera1.rotation.x, deg_to_rad(-60), deg_to_rad(60))

	elif not view:
		if event.is_action_pressed("toggle_view") and not paused:
			view = not view

		# ✅ FIX: clear first-person yaw so third-person owns rotation again
		player_model.rotation.y = 0.0

		neck.rotation = neck_InitRot
		camera1.rotation = camera1_InitRot

		camera1.current = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		player_model.visible = true

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("action_jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	if not paused:
		var direction : Vector3

		if view:
			direction = (player_model.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		else:
			direction = (camera3.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

		if direction:
			if view:
				velocity.x = direction.x * -speed
				velocity.z = direction.z * -speed
			else:
				velocity.x = direction.x * speed
				velocity.z = direction.z * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)

		move_and_slide()
		turn_to(direction)

func turn_to(direction: Vector3) -> void:
	if not view and direction != Vector3.ZERO:
		var yaw := atan2(direction.x, direction.z)

		var previous_yaw := rotation.y
		rotation.y = yaw

		# Counter-rotate spring arm so camera does not spin
		spring_arm.rotation.y -= (yaw - previous_yaw)
