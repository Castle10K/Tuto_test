extends Resource
class_name CharacterStats

class Ability:
	
	func _init(min: float, max: float) -> void:
		pass
	var ability_score: int = 25:
		set(value):
			ability_score = clamp(value, 0, 100)

var level := 1
var xp := 0

var strength
var speed = Ability.new(0, 100)
var endurance
var agility
