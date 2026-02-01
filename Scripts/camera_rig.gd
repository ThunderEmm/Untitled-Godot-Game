## This is camera_rig.gd, which is attached to Player > Mesh > SpringArm3D.

extends SpringArm3D

@onready var camera := $"3PCam"
@onready var camera_InitRot : Vector3 = camera.rotation
@onready var SpringArm_InitRot := rotation
@onready var player : CharacterBody3D = get_parent().get_parent()
@onready var view : bool = player.view
@onready var paused : bool = player.paused

@export var turn_rate := 140

var last_view_state := true  # Start assuming first-person

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	view = player.view
	paused = player.paused

	# Handle view switch
	if not paused and not view and last_view_state:
		# Reset spring arm to default position behind the player
		rotation = Vector3(deg_to_rad(-12.9), deg_to_rad(180), 0.0)
		camera.rotation = Vector3.ZERO

	# Controller-based camera rotation
	if not view and not paused:
		var look_input := Input.get_vector("view_left", "view_right", "view_up", "view_down")
		look_input = turn_rate * look_input * delta
		rotation_degrees.x += look_input.y
		rotation_degrees.y += look_input.x
		rotation.x = clamp(rotation.x, deg_to_rad(-60), deg_to_rad(60))

	last_view_state = view

func _physics_process(delta: float) -> void:
	pass

	
