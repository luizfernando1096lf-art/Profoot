class_name Transfer
extends RefCounted

var Id: String
var PlayerId: String
var FromClubId: String
var ToClubId: String
var FromClubName: String
var ToClubName: String
var PlayerName: String
var PlayerAge: int
var PlayerPosition: int
var PlayerOverall: int
var Fee: float = 0.0
var PlayerWage: float = 0.0
var ContractYears: int = 0
var Status: int = 0

func _init(id: String, player_id: String, from_club_id: String, to_club_id: String, fee: float, player_wage: float, contract_years: int):
	Id = id
	PlayerId = player_id
	FromClubId = from_club_id
	ToClubId = to_club_id
	Fee = fee
	PlayerWage = player_wage
	ContractYears = contract_years
