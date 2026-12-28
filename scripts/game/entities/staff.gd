class_name StaffMember
extends RefCounted

var Id: String
var Name: String
var Role: int
var Age: int = 30
var Nationality: String = ""
var Wage: float = 1000.0
var Ability: int = 50
var Morale: int = 50
var ClubId: String = ""
var ContractEnd = null

func _init(id: String, name: String, role: int, ability: int, wage: float):
	Id = id
	Name = name
	Role = role
	Ability = clampi(ability, 1, 99)
	Wage = maxf(wage, 500.0)

func get_role_name() -> String:
	var names = ["Tecnico", "Assistente", "Olheiro", "Fisioterapeuta", "Preparador Fisico"]
	return names[Role] if Role >= 0 and Role < names.size() else "?"
