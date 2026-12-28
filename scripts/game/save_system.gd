class_name SaveSystem
extends RefCounted

const SAVE_DIR = "user://saves"
const SAVE_PREFIX = "slot_"
const SAVE_EXT = ".json"

const ENTITY_TYPES = {
	"Player": "res://scripts/game/entities/player.gd",
	"Club": "res://scripts/game/entities/club.gd",
	"League": "res://scripts/game/entities/league.gd",
	"Competition": "res://scripts/game/entities/competition.gd",
	"Season": "res://scripts/game/entities/season.gd",
	"Match": "res://scripts/game/entities/match.gd",
	"Transfer": "res://scripts/game/entities/transfer.gd",
	"Contract": "res://scripts/game/entities/contract.gd",
	"FinanceRecord": "res://scripts/game/entities/finance_record.gd",
	"MatchEvent": "res://scripts/game/entities/match_event.gd",
	"StaffMember": "res://scripts/game/entities/staff.gd",
	"SponsorshipDeal": "res://scripts/game/entities/sponsorship_deal.gd",
	"SponsorData": "res://scripts/game/entities/sponsor_data.gd",
	"MatchResultDetail": "res://scripts/game/services/match_result_detail.gd",
	"MatchStatistics": "res://scripts/game/services/match_statistics.gd",
	"MatchEventDetail": "res://scripts/game/services/match_event_detail.gd",
	"PlayerPerformance": "res://scripts/game/services/player_performance.gd"
}

func save_game(context, slot = 0, save_name = ""):
	var dir = DirAccess.open(SAVE_DIR)
	if dir == null:
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	# Evita depender do autoload GameManager (permite salvar/testar o
	# SaveSystem isoladamente). O estado necessario esta em cup_state.
	var club_name = ""
	var round = 0
	if context != null:
		var state = context.cup_state if context.cup_state != null else {}
		var player_club = context.get_club(state.get("player_club_id", ""))
		if player_club != null:
			club_name = player_club.Name
		var season = context.get_season(state.get("current_season_id", ""))
		if season != null:
			round = season.CurrentRound
	var meta = {
		"timestamp": Time.get_unix_time_from_system(),
		"version": 1,
		"slot": slot,
		"save_name": save_name,
		"club_name": club_name,
		"round": round,
	}
	var data = {
		"meta": meta,
		"players": _serialize_array(context.players),
		"clubs": _serialize_array(context.clubs),
		"leagues": _serialize_array(context.leagues),
		"competitions": _serialize_array(context.competitions),
		"seasons": _serialize_array(context.seasons),
		"matches": _serialize_array(context.matches),
		"transfers": _serialize_array(context.transfers),
		"contracts": _serialize_array(context.contracts),
		"finances": _serialize_array(context.finances),
		"staff_members": _serialize_array(context.staff_members),
		"champion_history": context.champion_history,
		"cup_state": context.cup_state.duplicate(),
		"cup_groups_data": context.cup_groups_data.duplicate()
	}
	var path = _slot_path(slot)
	var json_string = JSON.stringify(data, "\t")
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(json_string)
	file.close()
	return true

func load_game(slot = 0):
	var path = _slot_path(slot)
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var json_string = file.get_as_text()
	file.close()
	var json = JSON.new()
	var error = json.parse(json_string)
	if error != OK:
		return null
	var data = json.data
	if typeof(data) != TYPE_DICTIONARY:
		return null
	var ctx = _create_context()
	if data.has("players"):
		ctx.players = _deserialize_array(data.players)
	if data.has("clubs"):
		ctx.clubs = _deserialize_array(data.clubs)
	if data.has("leagues"):
		ctx.leagues = _deserialize_array(data.leagues)
	if data.has("competitions"):
		ctx.competitions = _deserialize_array(data.competitions)
	if data.has("seasons"):
		ctx.seasons = _deserialize_array(data.seasons)
	if data.has("matches"):
		ctx.matches = _deserialize_array(data.matches)
	if data.has("transfers"):
		ctx.transfers = _deserialize_array(data.transfers)
	if data.has("contracts"):
		ctx.contracts = _deserialize_array(data.contracts)
	if data.has("finances"):
		ctx.finances = _deserialize_array(data.finances)
	if data.has("staff_members"):
		ctx.staff_members = _deserialize_array(data.staff_members)
	if data.has("champion_history"):
		ctx.champion_history = data.champion_history.duplicate()
	if data.has("cup_state"):
		ctx.cup_state = data.cup_state.duplicate()
	if data.has("cup_groups_data"):
		ctx.cup_groups_data = data.cup_groups_data.duplicate()
	_sanitize_context(ctx)
	return ctx

func _sanitize_context(ctx):
	# Saves antigos gravavam arrays de RefCounted como strings
	# (ex.: "<RefCounted#...>"). Descarta entradas invalidas para nao
	# quebrar patrocinadores/financas depois do load.
	for club in ctx.clubs:
		var valid_sponsors = []
		if typeof(club.ActiveSponsors) == TYPE_ARRAY:
			for sponsor in club.ActiveSponsors:
				if typeof(sponsor) == TYPE_OBJECT and sponsor != null:
					valid_sponsors.append(sponsor)
		club.ActiveSponsors = valid_sponsors
		if club.FanBase <= 0:
			club.FanBase = maxi(1000, club.Reputation * 2000)
	for m in ctx.matches:
		var valid_events = []
		if typeof(m.Events) == TYPE_ARRAY:
			for event in m.Events:
				if typeof(event) == TYPE_OBJECT and event != null:
					valid_events.append(event)
		m.Events = valid_events

func slot_exists(slot: int) -> bool:
	return FileAccess.file_exists(_slot_path(slot))

func get_save_info(slot):
	var path = _slot_path(slot)
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"exists": false, "slot": slot}
	var json_string = file.get_as_text()
	file.close()
	var json = JSON.new()
	var error = json.parse(json_string)
	if error != OK:
		return {"exists": false, "slot": slot}
	var data = json.data
	if typeof(data) != TYPE_DICTIONARY or not data.has("meta"):
		return {"exists": false, "slot": slot}
	var meta = data["meta"]
	meta["exists"] = true
	meta["slot"] = slot
	meta["player_count"] = data.get("players", []).size()
	meta["club_count"] = data.get("clubs", []).size()
	if not meta.has("save_name"):
		meta["save_name"] = "Jogo " + str(slot)
	if not meta.has("club_name"):
		meta["club_name"] = "Desconhecido"
	if not meta.has("round"):
		meta["round"] = 0
	if not meta.has("timestamp"):
		meta["timestamp"] = 0
	return meta

func list_saves() -> Array:
	var result = []
	var dir = DirAccess.open(SAVE_DIR)
	if dir == null:
		return result
	dir.list_dir_begin()
	var fname = dir.get_next()
	while fname != "":
		if fname.ends_with(SAVE_EXT) and fname.begins_with(SAVE_PREFIX):
			var slot_str = fname.trim_prefix(SAVE_PREFIX).trim_suffix(SAVE_EXT)
			var slot = int(slot_str)
			var info = get_save_info(slot)
			result.append(info)
		fname = dir.get_next()
	dir.list_dir_end()
	result.sort_custom(func(a, b): return a.get("timestamp", 0) > b.get("timestamp", 0))
	return result

func _serialize_array(arr):
	var result = []
	for item in arr:
		result.append(_serialize_value(item))
	return result

func _serialize_value(value):
	if value == null:
		return null
	var value_type = typeof(value)
	if value_type == TYPE_ARRAY:
		return _serialize_array(value)
	if value_type == TYPE_DICTIONARY:
		var copy = {}
		for key in value:
			copy[key] = _serialize_value(value[key])
		return copy
	if value_type == TYPE_OBJECT:
		# Objetos sem tipo mapeado nao podem ser reconstruidos no load.
		if _get_type_name(value) != "":
			return _entity_to_dict(value)
		return null
	return value

func _deserialize_array(arr):
	var result = []
	for item in arr:
		result.append(_deserialize_value(item))
	return result

func _deserialize_value(value):
	if typeof(value) == TYPE_DICTIONARY:
		if value.has("__type"):
			return _dict_to_entity(value)
		var copy = {}
		for key in value:
			copy[key] = _deserialize_value(value[key])
		return copy
	if typeof(value) == TYPE_ARRAY:
		return _deserialize_array(value)
	return value

func _entity_to_dict(entity):
	var d = {}
	d["__type"] = _get_type_name(entity)
	var props = entity.get_property_list()
	for prop in props:
		var name = prop["name"]
		if name == "script" or name.begins_with("__"):
			continue
		if prop["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE == 0:
			continue
		d[name] = _serialize_value(entity[name])
	return d

func _dict_to_entity(d):
	var type_name = d.get("__type", "")
	if not ENTITY_TYPES.has(type_name):
		return null
	var path = ENTITY_TYPES[type_name]
	var ScriptClass = load(path)
	if ScriptClass == null:
		return null
	var entity = null
	match type_name:
		"Player":
			entity = ScriptClass.new("", "", 20, 0, 1, 1, 1, 1, 1, 1, 1)
		"Club":
			entity = ScriptClass.new("_", "_", "_", 1, 1)
		"League":
			entity = ScriptClass.new("_", "_", "_", 1, 0, 0)
		"Competition":
			entity = ScriptClass.new("_", "_", "_", 1, 0)
		"Season":
			entity = ScriptClass.new("_", "_", 2000, 1)
		"Match":
			entity = ScriptClass.new("_", "_", "_", 0, "_", "__")
		"Transfer":
			entity = ScriptClass.new("_", "_", "_", "_", 0.0, 0.0, 0)
		"MatchEvent":
			entity = ScriptClass.new(0, "_", 0, "_")
		"Contract":
			entity = ScriptClass.new("_", "_", "_", 0, {"year": 2000, "month": 1, "day": 1}, {"year": 2000, "month": 1, "day": 1}, 0.0, 0.0)
		"FinanceRecord":
			entity = ScriptClass.new("_", "_", 0, 0.0, {"year": 2000, "month": 1, "day": 1}, "")
		"StaffMember":
			entity = ScriptClass.new("", "", 0, 50, 1000.0)
		"SponsorshipDeal":
			entity = ScriptClass.new("", "", "", "", "", 0, 0.0, 2000, 2)
		"SponsorData":
			entity = ScriptClass.new("", "", "", 50, 0, 10000.0)
		"MatchResultDetail":
			entity = ScriptClass.new("_", "_")
		"MatchStatistics":
			entity = ScriptClass.new("_", "_")
		"MatchEventDetail":
			entity = ScriptClass.new(1, 0, "_", "_", "")
		"PlayerPerformance":
			entity = ScriptClass.new()
		_:
			entity = ScriptClass.new()
	if entity == null:
		return null
	for key in d:
		if key == "__type":
			continue
		entity[key] = _deserialize_value(d[key])
	return entity

func _get_type_name(entity):
	var script_path = ""
	var s = entity.get_script()
	if s != null:
		script_path = s.resource_path
	for type_name in ENTITY_TYPES:
		if ENTITY_TYPES[type_name] == script_path:
			return type_name
	return ""

func _create_context():
	var ContextClass = load("res://scripts/game/game_data_context.gd")
	return ContextClass.new()

func _slot_path(slot):
	return SAVE_DIR + "/" + SAVE_PREFIX + str(slot) + SAVE_EXT
