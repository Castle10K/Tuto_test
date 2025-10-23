extends CharacterBody3D
class_name Player
# 카메라 회전 -> 캐릭터 direction 회전 Mv -> 캐릭터 쳐다보기 targetM looking_at -> 애니메이션 순으로 구현

const SPEED = 5.0
const JUMP_VELOCITY = 9.0
const DECAY := 8.0

#카메라 회전 제어
@onready var horizontal_pivot: Node3D = $HorizontalPivot
@onready var vertical_pivot: Node3D = $HorizontalPivot/VerticalPivot

var mouse_sensitive: float = 0.0030
var look_vector: Vector2 = Vector2.ZERO

#캐릭터 회전 제어
@onready var rig_pivot: Node3D = $RigPivot
var animation_decay = 10.0

#캐릭터 애니메이션 제어
@onready var rig: Node3D = $RigPivot/Rig # 애니메이션 참조용
#캐릭터 공격(Slash)시 방향 설정
var _attack_direction: Vector3 = Vector3.ZERO
var _attack_move_speed: float = 3.0

#캐릭터 공격 제어
@onready var attack_cast: RayCast3D = %AttackCast

#체력 설정, 패배설정
@onready var health_component: HealthComponent = $HealthComponent
@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D
#광역 피해 설정
@onready var area_attack: ShapeCast3D = $RigPivot/AreaAttack

#캐릭터 스탯 제어
@export_category("RPG Stats")
@export var stats: CharacterStats

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	health_component.update_max_health(30.0)
	
	print(stats.get_base_speed())
	
func _physics_process(delta: float) -> void:
	
	mouse_camera_rotate() # 마우스 움직임에 따른 카메라 회전

	var direction = get_movement_direction() # input 벡터를 마우스 움직임으로 인해 회전한 horizontal_pivot의 basis에 맞게 회전
	rig.move_animation(direction)
	handle_idle_physics_frame(delta, direction)
	handle_slashing_physics_frame(delta)
	handle_overhead_physics_frame()
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta * 2.0
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			look_vector = -event.relative
	if rig.is_idle():
		if event.is_action_pressed("click"):
			slash_attack()
		if event.is_action_pressed("right_click"):
			rig.travel("Overhead")

func get_movement_direction() -> Vector3:
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var input_vector = Vector3(input_dir.x, 0, input_dir.y).normalized()
	var direction = horizontal_pivot.global_transform.basis * input_vector # 회전 적용된 행렬을 벡터에 곱하면 벡터를 회전함. 선형변환임
	#이 선형 변환을 나중에 blendspace2d 애니메이션 만드는데도 사용할수 있지 않을까 ?
	return direction

func mouse_camera_rotate() -> void:
	horizontal_pivot.rotate_y(look_vector.x * mouse_sensitive)
	vertical_pivot.rotate_x(look_vector.y * mouse_sensitive)
	
	#각도 제한. 
	vertical_pivot.rotation.x = clampf(
		vertical_pivot.rotation.x,
		deg_to_rad(-60),
		deg_to_rad(10)
	)
	
	look_vector = Vector2.ZERO
	
func looking_toward_direction(direction: Vector3, delta: float) -> void:
	var target_transform = rig_pivot.global_transform.looking_at(
		rig_pivot.global_position + direction,
		Vector3.UP,
		true
	)
	rig_pivot.global_transform = rig_pivot.global_transform.interpolate_with(
		target_transform, 1.0 - exp(-animation_decay * delta)
	)
#
func slash_attack() -> void:
	rig.travel("Slash")
	#이동중일때 방향과 이동중이지 않을때 방향을 생각한것인 듯 하다. 이동중일땐 direction 방향을 공격방향으로 설정하면 되지만,
	#이동중이 아닐때는 direction이 Vector3.ZERO가 되어버리니, 현재 회전되어 있는 rig의 basis를 가져오는 것이다.
	_attack_direction = get_movement_direction()
	if _attack_direction.is_zero_approx():
		_attack_direction = rig.global_basis * Vector3(0, 0, 1) # 전진벡터에 looking at으로 회전한 rig의 basis를 곱해 회전시킴
	attack_cast.clear_exceptions() # 공격이 시작하는 순간 초기화가 제일 안정적이므로 여기에 배치함.


#유휴 상태일때 
func handle_idle_physics_frame(delta: float, direction: Vector3) -> void:
	if not rig.is_idle() and not rig.is_dashing(): # is_idle 상태 아니면 감쇠함수 적용이 안되니까 예외적용을 위해 and조건을 붙임.
		return
	
	velocity.x = exponential_decay(
		velocity.x,
		direction.x * SPEED,
		DECAY,
		delta
	)
	velocity.z = exponential_decay(
		velocity.z,
		direction.z * SPEED,
		DECAY,
		delta
	)
	
	if direction:
		looking_toward_direction(direction, delta)
	


func handle_slashing_physics_frame(delta: float) -> void:
	if not rig.is_slashing():
		return
	velocity.x = _attack_direction.x * _attack_move_speed
	velocity.z = _attack_direction.z * _attack_move_speed
	looking_toward_direction(_attack_direction, delta)
	attack_cast.deal_damage() # 왜 slash_attack 함수에서 호출하지 않은걸까 ? 왜 이 함수에서 호출하지 ?
	# 알았다. 매 프레임에서 레이 상호작용을 검출하기 위해서 physics 프로세스 일부인 handle_slashing ~ 함수에서 호출한게 첫번째 이유다.
	# slash_attack의 경우 input쪽에서 호출되기 때문에 매 프레임 검출한다는것을 보장할수 없다. 이전 프레임 정보를 불러올수도 있음.
	# 두번째는 '이동 이후 공격 시' 라는 타이밍을 정확한 타이밍에 잡기 위해서다. physics_process 함수에서 handle_slashing~ 함수의 위치를 보면 알 수 있다.

func handle_overhead_physics_frame() -> void:
	if not rig.is_overhead():
		return
	velocity.x = 0.0
	velocity.z = 0.0

func _on_health_component_defeat() -> void:
	rig.travel("Defeat")
	collision_shape_3d.disabled = true
	set_physics_process(false)
	

func _on_rig_heavy_attack() -> void:
	area_attack.deal_damage(50.0)

func exponential_decay(a: float, b: float, decay: float, delta: float) -> float:
	return b + (a - b) * exp(-decay * delta)
	
