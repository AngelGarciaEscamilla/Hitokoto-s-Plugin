extends Node3D

var animation_state : InterpolationState

@export var activate : bool = true
@export var ray_length: float = 2.0
@export var interpolation : float = 7.5
@export var collision_mask: int = 1
@export var steps_normal : int = 5
@export var user : Node3D 

@export var rays : Array[RayCast3D] = []

var _initial_y : float = 0.0

func _ready() -> void:
	_initial_y = global_position.y
	if !user && (get_parent().get_parent() is Node3D):
		user = get_parent().get_parent()
	if !user:return
	call_deferred("find_state_anim")


func find_state_anim() -> void:
	for i in user.get_children():
		if i is InterpolationState:
			animation_state = i
			break

func _process(delta: float) -> void:
	if !user || !activate:
		return
	if !user.is_on_floor():
		return
	var target_ray : RayCast3D = null
	var target_y : float = INF
	for ray in rays:
		if ray.is_colliding():
			var hit_point = ray.get_collision_point()
			if hit_point.y < target_y:
				target_y = hit_point.y
				target_ray = ray

	var desired_y : float = target_y if target_ray else _initial_y

	global_position.y = lerp(
		global_position.y,
		desired_y,
		interpolation * delta
	)
	position.y = clamp(position.y, -1.5, 1.5)

func _physics_process(delta: float) -> void:
	if animation_state && "except" in animation_state:
		animation_state.except = is_on_floor_follower()


func is_on_floor_follower() -> bool:
	var rays_ = get_tree().get_nodes_in_group("sole")
	for ray in rays_:
		if ray.is_colliding() && user.is_ancestor_of(ray):
			return true
	return false
