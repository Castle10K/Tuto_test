extends CharacterBody3D
class_name Enemy

@onready var rig: Node3D = $Rig

@onready var health_component: HealthComponent = $HealthComponent
@export var max_health: float = 20.0
#패배시 충돌 컨트롤
@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D
#플레이어 탐지용 ShapeCast3D
@onready var player_detector: ShapeCast3D = $Rig/PlayerDetector
#플레이어 딜링용 ShapeCast3D
@onready var area_attack: ShapeCast3D = $Rig/AreaAttack

@onready var player: Player = get_tree().get_first_node_in_group("Player")



func _ready() -> void:
	var active_mesh = rig.villager_meshes.pick_random()
	rig.set_active_mesh(active_mesh)
	
	health_component.update_max_health(max_health)
	

func _physics_process(_delta: float) -> void:
	if rig.is_idle():
		check_for_attacks() # 콜라이더 체크하는 함수

func check_for_attacks() -> void:
	for collider_id in player_detector.get_collision_count():
		var collider = player_detector.get_collider(collider_id)
		if collider is Player:
			rig.travel("Overhead")
		

func _on_health_component_defeat() -> void:
	player.stats.level_up()
	rig.travel("Defeat")
	collision_shape_3d.disabled = true
	set_physics_process(false)
	
	

func _on_rig_heavy_attack() -> void:
	area_attack.deal_damage(20.0)
