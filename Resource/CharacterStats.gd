extends Resource
class_name CharacterStats

class Ability:
	
	var min_modifier: float
	var max_modifier: float
	
	var ability_score: int = 25: # 어디서 값을 받아올까 ? 어떤식으로 작동할까?
		# 레벨업을 할수록 이 값을 높임으로서 최종 목표값에 점점 가까워지게 설계함.
		set(value):
			ability_score = clamp(value, 0, 100)
	
	func _init(min: float, max: float) -> void:
		min_modifier = min
		max_modifier = max
	
	func percentile_lerp(min_bound: float, max_bound: float) -> float:
		return lerp(min_bound, max_bound, ability_score / 100.0) 
	
	func get_modifier() -> float: # 빠른 접근을 위한 함수. min_bound / max_bound를 입력할 필요가 없음.
		return percentile_lerp(min_modifier, max_modifier)
	
	func increase() -> void:
		ability_score += randi_range(2, 5)
	
var level := 1
var xp := 0

#공격력 보너스
var strength := Ability.new(2.0, 12.0)
#이속 보너스
var speed := Ability.new(3.0, 7.0)
#체력 보너스
var endurance := Ability.new(5.0, 25.0)
#크리티컬 확률 보너스
var agility := Ability.new(0.05, 0.25)

func get_base_speed() -> float:
	return speed.get_modifier()

func get_damage_modifier() -> float:
	return strength.get_modifier()

func get_crit_chance() -> float:
	return agility.get_modifier()

func level_up() -> void:
	level += 1
	strength.increase()
	speed.increase()
	endurance.increase()
	agility.increase()
	printt(
		strength.ability_score,
		speed.ability_score,
		endurance.ability_score,
		agility.ability_score
		)
	
