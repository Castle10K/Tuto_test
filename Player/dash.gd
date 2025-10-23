extends Node3D
#인강 보기 전 - 쿨타임을 어떻게 설정할까 ? 당장 떠오르는건 boolean flag를 설정해서 컨트롤 하는건데
#좀더 효율적인 방법이 있을까 ? --> 타이머가 흐르고 있을땐 return, 흐르지 않을땐 통과하여 함수 실행
@export var player: Player

@onready var timer: Timer = $Timer
@export var speed_multiplier: float = 3.0

@onready var gpu_particles_3d: GPUParticles3D = $GPUParticles3D



var direction := Vector3.ZERO
var dash_duration := 0.1
var time_remaining := 0.0

func _unhandled_input(event: InputEvent) -> void:
	if not timer.is_stopped():
		return
	if not player.is_physics_processing():
		return
	
	if event.is_action_pressed("dash"):
		direction = player.get_movement_direction()
		
		if not direction.is_zero_approx():
			player.rig.travel("Dash")
			gpu_particles_3d.emitting = true
			timer.start(1.0)
			time_remaining = dash_duration

func _physics_process(delta: float) -> void:
	if direction.is_zero_approx():
		return
	player.velocity = direction * player.SPEED * speed_multiplier
	time_remaining -= delta
	if time_remaining <= 0:
		direction = Vector3.ZERO # 왜 direction을 0으로 세팅하는가 ?
		gpu_particles_3d.emitting = false
