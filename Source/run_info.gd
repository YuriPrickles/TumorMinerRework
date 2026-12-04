class_name RunInfo
extends Resource

var depth: int = 1
var max_health:int = 100
var health: int = 100
var build: Build = Build.new()
var vanquishes: int = 0
var parts_dropped: int = 0
var rocks_broken: int = 0
class Build:
	var capacity: int = 16
	var parts: Array[Part]
	
	func gain_part(part:Part) -> void:
		parts.append(part)
	
	func get_current_capacity() -> int:
		var total = 0
		for part in parts:
			total += part.points
		return total
	func can_fit_capacity(points:int) -> bool:
		var total = 0
		for part in parts:
			total += part.points
		return total + points <= capacity
