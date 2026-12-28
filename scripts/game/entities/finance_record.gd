class_name FinanceRecord
extends RefCounted

var id: String
var club_id: String
var type: int
var amount: float
var date: Dictionary
var description: String

func _init(p_id: String, p_club_id: String, p_type: int, p_amount: float, p_date: Dictionary, p_description: String):
	assert(p_id != "", "FinanceRecord id must be non-empty")
	assert(p_club_id != "", "Club id must be non-empty")
	id = p_id
	club_id = p_club_id
	type = p_type
	amount = p_amount
	date = p_date.duplicate()
	description = p_description

func _to_string() -> String:
	return "[FinanceRecord: club=%s, type=%d, amount=%.1f, desc=%s]" % [club_id, type, amount, description]
