class_name PlayerGenerator
extends RefCounted

static var POSITION_STAT_WEIGHTS = [
	[0.55, 0.45, 0.80, 0.55, 1.35, 1.30],
	[1.15, 0.65, 0.85, 0.75, 1.35, 1.25],
	[0.95, 0.95, 1.30, 1.15, 0.85, 0.80],
	[1.30, 1.30, 0.85, 1.15, 0.55, 0.85]
]

static var STAT_NOISE = [
	[6, 5, 8, 6, 10, 10],
	[8, 6, 7, 6, 10, 9],
	[8, 8, 10, 9, 6, 6],
	[9, 10, 6, 9, 5, 7]
]

static var AGE_RANGE_BY_POSITION = [
	[20, 36],
	[18, 34],
	[17, 35],
	[17, 33]
]

var _NameDB = null
var _PlayerClass = null
var _Enums = null

func _get_name_db():
	if _NameDB == null:
		_NameDB = load("res://scripts/game/services/player_name_database.gd")
	return _NameDB

func _get_player_class():
	if _PlayerClass == null:
		_PlayerClass = load("res://scripts/game/entities/player.gd")
	return _PlayerClass

func _get_enums():
	if _Enums == null:
		_Enums = load("res://scripts/game/enums.gd")
	return _Enums

func generate(profile):
	var NameDB = _get_name_db()
	var PlayerClass = _get_player_class()
	var nationality = profile.nationality
	if nationality == "":
		nationality = NameDB.random_nationality()
	var name = NameDB.generate_full_name(nationality)
	var position = profile.position
	if position == -1:
		position = NameDB.random_position()
	var age = _generate_age(position, profile.min_age, profile.max_age)
	var target_overall = _generate_target_overall(profile.quality_level)
	var stats = _generate_stats(target_overall, position)
	var potential = _generate_potential(age, target_overall, profile.quality_level)

	var player = PlayerClass.new(
		_generate_id(),
		name, age, position,
		stats["pace"], stats["shooting"], stats["passing"], stats["dribbling"], stats["defending"], stats["physical"],
		potential
	)
	player.Nationality = nationality
	player.ClubId = profile.club_id
	player.Wage = _calculate_wage(target_overall, profile.quality_level)
	player.Morale = 65
	player.Form = 60 + int(round(_gaussian(0.0, 10.0)))
	player.Condition = 85 + int(round(randf() * 15.0))
	player.Injury = 0

	player.apply_morale_change(0)
	player.apply_form_change(0)
	player.IsStar = player.overall() >= 62

	return player

func generate_batch(profile, count: int) -> Array:
	var players: Array = []
	for i in range(count):
		players.append(generate(profile))
	return players

func generate_squad(profile, squad_size: int = 22) -> Array:
	var players: Array = []
	var Enums = _get_enums()

	var gk_count = maxi(2, int(round(squad_size * 0.12)))
	var def_count = maxi(5, int(round(squad_size * 0.34)))
	var mid_count = maxi(5, int(round(squad_size * 0.32)))
	var fwd_count = squad_size - gk_count - def_count - mid_count

	var gk_profile = profile.duplicate()
	gk_profile.position = 0
	var def_profile = profile.duplicate()
	def_profile.position = 1
	var mid_profile = profile.duplicate()
	mid_profile.position = 2
	var fwd_profile = profile.duplicate()
	fwd_profile.position = 3

	for i in range(gk_count):
		var p = gk_profile.duplicate()
		p.quality_level = _offset_quality(profile.quality_level, -0.03 + i * 0.01)
		players.append(generate(p))

	for i in range(def_count):
		var p = def_profile.duplicate()
		p.quality_level = _offset_quality(profile.quality_level, -0.02 + i * 0.005)
		players.append(generate(p))

	for i in range(mid_count):
		var p = mid_profile.duplicate()
		p.quality_level = _offset_quality(profile.quality_level, -0.02 + i * 0.005)
		players.append(generate(p))

	for i in range(fwd_count):
		var p = fwd_profile.duplicate()
		p.quality_level = _offset_quality(profile.quality_level, -0.02 + i * 0.005)
		players.append(generate(p))

	return players

func generate_youth_academy(profile, count: int) -> Array:
	var youth = profile.duplicate()
	youth.min_age = 15
	youth.max_age = 19
	youth.quality_level = profile.quality_level * 0.7
	return generate_batch(youth, count)

func _generate_target_overall(quality_level: float) -> int:
	quality_level = clamp(quality_level, 0.0, 1.0)
	var mean = 5.0 + quality_level * 60.0
	var stddev = 3.0 + (1.0 - quality_level) * 5.0
	var raw = _gaussian(mean, stddev)
	return clampi(int(round(raw)), 1, 99)

func _generate_stats(target_overall: int, position: int) -> Dictionary:
	var weights = POSITION_STAT_WEIGHTS[position]
	var noise = STAT_NOISE[position]
	var raw = []
	var total_weight = 0.0
	for i in range(6):
		total_weight += weights[i]
		var n = _gaussian(0.0, float(noise[i]))
		raw.append(target_overall * weights[i] + n)
	var avg = 0.0
	for v in raw:
		avg += v
	avg /= raw.size()
	var correction = float(target_overall) - avg
	for i in range(raw.size()):
		raw[i] += correction
	return {
		"pace": _clamp_stat(int(round(raw[0]))),
		"shooting": _clamp_stat(int(round(raw[1]))),
		"passing": _clamp_stat(int(round(raw[2]))),
		"dribbling": _clamp_stat(int(round(raw[3]))),
		"defending": _clamp_stat(int(round(raw[4]))),
		"physical": _clamp_stat(int(round(raw[5])))
	}

func _generate_potential(age: int, target_overall: int, quality_level: float) -> int:
	var base_potential = target_overall
	if age <= 21:
		var growth = int(round(5.0 + randf() * 20.0 * quality_level))
		base_potential += growth
		if randf() < 0.02 * quality_level:
			base_potential += int(round(10.0 + randf() * 15.0))
	elif age <= 25:
		base_potential += int(round(randf() * 12.0 * quality_level))
	elif age <= 28:
		base_potential += int(round(randf() * 6.0 * quality_level))
	elif age <= 31:
		base_potential -= int(round(randf() * 5.0))
	else:
		base_potential -= int(round(3.0 + randf() * 10.0))
	var raw = base_potential + _gaussian(0.0, 3.0)
	return clampi(int(round(raw)), target_overall, 99)

func _generate_age(position: int, min_age: int, max_age: int) -> int:
	var pos_range = AGE_RANGE_BY_POSITION[position]
	var effective_min = maxi(pos_range[0], 15)
	var effective_max = mini(pos_range[1], 45)
	if min_age != -1:
		effective_min = maxi(effective_min, min_age)
	if max_age != -1:
		effective_max = mini(effective_max, max_age)
	if effective_min > effective_max:
		effective_min = effective_max
	var mean = 22.0 + float(effective_max - effective_min) * 0.3
	var stddev = float(effective_max - effective_min) / 4.0
	var raw_age = int(round(_gaussian(mean, stddev)))
	return clampi(raw_age, effective_min, effective_max)

func _gaussian(mean: float, stddev: float) -> float:
	var u1 = 1.0 - randf()
	var u2 = 1.0 - randf()
	var normal = sqrt(-2.0 * log(u1)) * sin(2.0 * PI * u2)
	return mean + stddev * normal

func _calculate_wage(overall: int, quality_level: float) -> float:
	var base_wage = overall * 200.0
	var quality_multiplier = 0.3 + quality_level * 2.5
	var age_multiplier = 0.6
	if overall >= 90:
		age_multiplier = 3.0
	elif overall >= 85:
		age_multiplier = 2.0
	elif overall >= 80:
		age_multiplier = 1.5
	elif overall >= 75:
		age_multiplier = 1.2
	elif overall >= 70:
		age_multiplier = 1.0
	var raw = base_wage * quality_multiplier * age_multiplier
	return round(raw / 100.0) * 100.0

func _offset_quality(base_quality: float, offset: float) -> float:
	return clamp(base_quality + offset, 0.01, 1.0)

func _clamp_stat(value: int) -> int:
	return clampi(value, 1, 99)

func _generate_id() -> String:
	var hex = "0123456789abcdef"
	var id = ""
	for i in range(36):
		if i == 8 or i == 13 or i == 18 or i == 23:
			id += "-"
		else:
			id += hex[randi() % hex.length()]
	return id
