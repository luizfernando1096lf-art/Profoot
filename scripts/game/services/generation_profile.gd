class_name GenerationProfile
extends RefCounted

var quality_level: float = 0.5
var nationality: String = ""
var min_age: int = -1
var max_age: int = -1
var position: int = -1
var club_id: String = ""

func _init():
	pass

func duplicate():
	var p = get_script().new()
	p.quality_level = quality_level
	p.nationality = nationality
	p.min_age = min_age
	p.max_age = max_age
	p.position = position
	p.club_id = club_id
	return p
