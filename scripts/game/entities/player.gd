class_name Player
extends RefCounted

const GameEnums = preload("res://scripts/game/enums.gd")

var Id: String
var Name: String
var Age: int
var Position: int
var Nationality: String = ""
var Pace: int
var Shooting: int
var Passing: int
var Dribbling: int
var Defending: int
var Physical: int
var Potential: int
var Morale: int = 50
var Form: int = 50
var Condition: int = 100
var Injury: int = 0
var InjuryDaysRemaining: int = 0
var SuspensionMatches: int = 0
var MinutesPlayedThisSeason: int = 0
var Personality: int = 0
var ClubId: String = ""
var ContractId: String = ""
var ContractEnd = null
var Wage: float = 0.0

var GoalsThisSeason: int = 0
var AssistsThisSeason: int = 0
var AppearancesThisSeason: int = 0
var YellowCardsThisSeason: int = 0
var RedCardsThisSeason: int = 0
var TotalGoals: int = 0
var TotalAssists: int = 0
var TotalAppearances: int = 0
var IsStar: bool = false

func _init(id: String, name: String, age: int, position: int, pace: int, shooting: int, passing: int, dribbling: int, defending: int, physical: int, potential: int):
	assert(age >= 15 and age <= 50, "Age must be between 15 and 50")
	Id = id
	Name = name
	Age = age
	Position = position
	Pace = clampi(pace, 1, 99)
	Shooting = clampi(shooting, 1, 99)
	Passing = clampi(passing, 1, 99)
	Dribbling = clampi(dribbling, 1, 99)
	Defending = clampi(defending, 1, 99)
	Physical = clampi(physical, 1, 99)
	Potential = clampi(potential, 1, 99)

func overall() -> int:
	return int((Pace + Shooting + Passing + Dribbling + Defending + Physical) / 6.0)

func display_name() -> String:
	return Name + "*" if IsStar else Name

func market_value() -> float:
	var base = 10000.0 * pow(overall() / 10.0, 3.5)
	var age_factor = 1.0
	if Age < 21:
		age_factor = 0.7 + 0.3 * (Age - 15) / 6.0
	elif Age <= 27:
		age_factor = 1.0
	elif Age <= 30:
		age_factor = 0.85
	elif Age <= 33:
		age_factor = 0.65
	else:
		age_factor = 0.4
	var potential_factor = 0.5 + 0.5 * (Potential / 99.0)
	var form_factor = 0.8 + 0.4 * (Form / 100.0)
	var value = base * age_factor * potential_factor * form_factor
	return round(value / 1000.0) * 1000.0

func age_one_year():
	Age += 1
	if Age < 23:
		apply_growth(3)
	elif Age <= 27:
		apply_growth(2)
	elif Age <= 31:
		pass
	elif Age <= 34:
		apply_growth(-1)
	else:
		apply_growth(-3)

func apply_growth(amount: int):
	if amount > 0:
		match Position:
			GameEnums.PlayerPosition.Defender:
				Defending = clampi(Defending + amount, 1, 99)
				Physical = clampi(Physical + maxi(0, amount - 1), 1, 99)
				Pace = clampi(Pace + maxi(0, amount - 2), 1, 99)
			GameEnums.PlayerPosition.Midfielder:
				Passing = clampi(Passing + amount, 1, 99)
				Dribbling = clampi(Dribbling + maxi(0, amount - 1), 1, 99)
				Shooting = clampi(Shooting + maxi(0, amount - 2), 1, 99)
			GameEnums.PlayerPosition.Forward:
				Shooting = clampi(Shooting + amount, 1, 99)
				Dribbling = clampi(Dribbling + maxi(0, amount - 1), 1, 99)
				Pace = clampi(Pace + maxi(0, amount - 2), 1, 99)
			_:
				Passing = clampi(Passing + amount, 1, 99)
				Shooting = clampi(Shooting + maxi(0, amount - 1), 1, 99)
				Defending = clampi(Defending + maxi(0, amount - 2), 1, 99)
	elif amount < 0:
		var dec = abs(amount)
		match Position:
			GameEnums.PlayerPosition.Defender:
				Defending = maxi(1, Defending - dec)
				Physical = maxi(1, Physical - maxi(0, dec - 1))
				Pace = maxi(1, Pace - maxi(0, dec - 2))
			GameEnums.PlayerPosition.Midfielder:
				Passing = maxi(1, Passing - dec)
				Dribbling = maxi(1, Dribbling - maxi(0, dec - 1))
				Shooting = maxi(1, Shooting - maxi(0, dec - 2))
			GameEnums.PlayerPosition.Forward:
				Shooting = maxi(1, Shooting - dec)
				Dribbling = maxi(1, Dribbling - maxi(0, dec - 1))
				Pace = maxi(1, Pace - maxi(0, dec - 2))
			_:
				Passing = maxi(1, Passing - dec)
				Shooting = maxi(1, Shooting - maxi(0, dec - 1))
				Defending = maxi(1, Defending - maxi(0, dec - 2))

func apply_morale_change(delta: int):
	Morale = clampi(Morale + delta, 0, 100)

func apply_form_change(delta: int):
	Form = clampi(Form + delta, 0, 100)

func set_injury(status: int, duration: int = 0):
	Injury = status
	if status == GameEnums.InjuryStatus.Fit:
		InjuryDaysRemaining = 0
		return
	if duration > 0:
		InjuryDaysRemaining = duration
	else:
		match status:
			GameEnums.InjuryStatus.Minor:
				InjuryDaysRemaining = 3 + randi() % 5
				Condition = mini(60, Condition)
			GameEnums.InjuryStatus.Moderate:
				InjuryDaysRemaining = 7 + randi() % 15
				Condition = mini(40, Condition)
			GameEnums.InjuryStatus.Severe:
				InjuryDaysRemaining = 21 + randi() % 70
				Condition = mini(20, Condition)

func transfer_to(new_club_id: String):
	ClubId = new_club_id
	Morale = clampi(Morale + 10, 0, 100)

func record_match(goals: int, assists: int, yellow: int, red: int, minutes: int):
	GoalsThisSeason += goals
	AssistsThisSeason += assists
	AppearancesThisSeason += 1
	YellowCardsThisSeason += yellow
	RedCardsThisSeason += red
	MinutesPlayedThisSeason += minutes
	TotalGoals += goals
	TotalAssists += assists
	TotalAppearances += 1
	Condition = clampi(Condition - maxi(0, 5 - minutes / 30), 0, 100)
	if red > 0:
		Condition = maxi(0, Condition - 10)
		# Cartao vermelho gera suspensao automatica para a proxima partida.
		SuspensionMatches = maxi(SuspensionMatches, 1)

func rest():
	Condition = clampi(Condition + 25, 0, 100)

func reset_season_stats():
	GoalsThisSeason = 0
	AssistsThisSeason = 0
	AppearancesThisSeason = 0
	YellowCardsThisSeason = 0
	RedCardsThisSeason = 0
	MinutesPlayedThisSeason = 0
	SuspensionMatches = 0

func is_contract_expired(current_date) -> bool:
	if ContractEnd == null:
		return false
	var cd = current_date
	var days = cd["year"] * 365 + cd["month"] * 30 + cd["day"]
	var end_days = ContractEnd["year"] * 365 + ContractEnd["month"] * 30 + ContractEnd["day"]
	return days > end_days

func clone():
	var p = get_script().new(Id, Name, Age, Position, Pace, Shooting, Passing, Dribbling, Defending, Physical, Potential)
	p.Nationality = Nationality
	p.Morale = Morale
	p.Form = Form
	p.Condition = Condition
	p.Injury = Injury
	p.InjuryDaysRemaining = InjuryDaysRemaining
	p.MinutesPlayedThisSeason = MinutesPlayedThisSeason
	p.Personality = Personality
	p.ClubId = ClubId
	p.ContractId = ContractId
	p.Wage = Wage
	p.GoalsThisSeason = GoalsThisSeason
	p.AssistsThisSeason = AssistsThisSeason
	p.AppearancesThisSeason = AppearancesThisSeason
	p.YellowCardsThisSeason = YellowCardsThisSeason
	p.RedCardsThisSeason = RedCardsThisSeason
	p.TotalGoals = TotalGoals
	p.TotalAssists = TotalAssists
	p.TotalAppearances = TotalAppearances
	p.IsStar = IsStar
	if ContractEnd != null:
		p.ContractEnd = ContractEnd.duplicate()
	return p

func _to_string() -> String:
	return "[Player: id=%s, name=%s, pos=%d, ovr=%d]" % [Id, Name, Position, overall()]
