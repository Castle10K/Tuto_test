extends Node3D

signal heavy_attack

#애니메이션 제어
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback : AnimationNodeStateMachinePlayback = animation_tree["parameters/playback"]
#랜덤하게 메쉬 보이기 컨트롤
@onready var skeleton_3d: Skeleton3D = $CharacterRig/GameRig/Skeleton3D
@onready var villager_meshes: Array[MeshInstance3D] = [ # 이렇게 배열로 묶을수도 있다 !
	$CharacterRig/GameRig/Skeleton3D/Villager_01,
	$CharacterRig/GameRig/Skeleton3D/Villager_02
]

var anim_param : String = "parameters/MoveSpace/blend_position"
var lerp_anim_value : float = -1.0
var anim_trans_speed : float =  10.0

func _physics_process(delta: float) -> void:
	animation_tree[anim_param] = move_toward(animation_tree[anim_param], lerp_anim_value, delta * anim_trans_speed)
	

func move_animation(direction: Vector3) -> void:
	if direction.is_zero_approx():
		lerp_anim_value = -1.0
	else:
		lerp_anim_value = 1.0

func travel(animation_name: String) -> void:
	playback.travel(animation_name)

func is_idle() -> bool:
	return playback.get_current_node() == "MoveSpace"

func is_slashing() -> bool:
	return playback.get_current_node() == "Slash"

func is_overhead() -> bool:
	return playback.get_current_node() in ["Overhead", "OverheadRecover"]
	
func is_dashing() -> bool:
	return playback.get_current_node() == "Dash"

func set_active_mesh(active_mesh: MeshInstance3D) -> void:
	for child in skeleton_3d.get_children():
		child.visible = false
	active_mesh.visible = true


func _on_animation_tree_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Overhead":
		heavy_attack.emit()
