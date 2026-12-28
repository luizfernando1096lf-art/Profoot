class_name Club
extends RefCounted

var Id: String
var Name: String
var ShortName: String
var FullName: String
var Country: String = ""
var Reputation: int
var FanBase: int = 0
var StadiumName: String = ""
var StadiumCapacity: int
var PrimaryColor: String = "#FFFFFF"
var SecondaryColor: String = "#000000"
var Budget: float = 0.0
var Balance: float = 0.0
var LeagueId: String = ""
var PlayerIds: Array = []
var StaffIds: Array = []
var YouthPlayerIds: Array = []
var ActiveSponsors: Array = []
var Points: int = 0
var GoalsFor: int = 0
var GoalsAgainst: int = 0
var Wins: int = 0
var Draws: int = 0
var Losses: int = 0
var LeaguePosition: int = 0
var PreviousSeasonPosition: int = 0
var FormHistory: Array = []
var StadiumGeneralLevel: int = 0
var StadiumVipLevel: int = 0
var StadiumSuiteLevel: int = 0
var StadiumParkingLevel: int = 0

const UPGRADE_MAX_LEVEL = 5

func get_stadium_total_seats() -> int:
	return StadiumCapacity + StadiumGeneralLevel * 2000 + StadiumVipLevel * 200 + StadiumSuiteLevel * 20

func get_stadium_upgrade_cost(upgrade_type: String) -> float:
	match upgrade_type:
		"general":
			if StadiumGeneralLevel >= UPGRADE_MAX_LEVEL: return -1
			return 200000.0 + StadiumGeneralLevel * 150000.0
		"vip":
			if StadiumVipLevel >= UPGRADE_MAX_LEVEL: return -1
			return 500000.0 + StadiumVipLevel * 300000.0
		"suite":
			if StadiumSuiteLevel >= UPGRADE_MAX_LEVEL: return -1
			return 1000000.0 + StadiumSuiteLevel * 600000.0
		"parking":
			if StadiumParkingLevel >= UPGRADE_MAX_LEVEL: return -1
			return 150000.0 + StadiumParkingLevel * 100000.0
	return -1

func apply_stadium_upgrade(upgrade_type: String) -> bool:
	var cost = get_stadium_upgrade_cost(upgrade_type)
	if cost < 0 or Budget < cost:
		return false
	match upgrade_type:
		"general": StadiumGeneralLevel += 1
		"vip": StadiumVipLevel += 1
		"suite": StadiumSuiteLevel += 1
		"parking": StadiumParkingLevel += 1
	Budget -= cost
	Balance -= cost * 0.5
	return true

func get_momentum() -> float:
	if FormHistory.size() == 0:
		return 0.0
	var total = 0.0
	for r in FormHistory:
		if r == "W": total += 1.0
		elif r == "D": total += 0.0
		elif r == "L": total -= 1.0
	return total / float(FormHistory.size())

func record_match_result(result: String):
	FormHistory.append(result)
	if FormHistory.size() > 5:
		FormHistory.pop_front()

func _init(id: String, name: String, short_name: String, reputation: int, stadium_capacity: int):
	assert(id != "", "Club id must be non-empty")
	assert(name != "", "Club name must be non-empty")
	assert(reputation >= 1 and reputation <= 100, "Reputation must be between 1 and 100")
	assert(stadium_capacity > 0, "Stadium capacity must be positive")
	Id = id
	Name = name
	ShortName = short_name
	FullName = name
	Reputation = reputation
	StadiumCapacity = stadium_capacity
	FanBase = maxi(1000, reputation * 2000)

func display_name() -> String:
	return Name

func goal_difference() -> int:
	return GoalsFor - GoalsAgainst

func played() -> int:
	return Wins + Draws + Losses

func adjust_budget(amount: float):
	Budget += amount

func adjust_balance(amount: float):
	Balance += amount

func can_afford(amount: float) -> bool:
	return Budget >= amount

func add_player(player_id: String) -> bool:
	if PlayerIds.has(player_id):
		return false
	PlayerIds.append(player_id)
	return true

func remove_player(player_id: String) -> bool:
	if !PlayerIds.has(player_id):
		return false
	PlayerIds.erase(player_id)
	return true

func has_player(player_id: String) -> bool:
	return PlayerIds.has(player_id)

func add_staff(staff_id: String):
	if !StaffIds.has(staff_id):
		StaffIds.append(staff_id)

func remove_staff(staff_id: String):
	StaffIds.erase(staff_id)

func reset_season_stats():
	Points = 0
	GoalsFor = 0
	GoalsAgainst = 0
	Wins = 0
	Draws = 0
	Losses = 0
	LeaguePosition = 0

func record_win(gf: int, ga: int):
	Wins += 1
	Points += 3
	GoalsFor += gf
	GoalsAgainst += ga

func record_draw(gf: int, ga: int):
	Draws += 1
	Points += 1
	GoalsFor += gf
	GoalsAgainst += ga

func record_loss(gf: int, ga: int):
	Losses += 1
	GoalsFor += gf
	GoalsAgainst += ga

func apply_prize_money(amount: float):
	Balance += amount

func pay_wages(weekly_wages: float):
	Balance -= weekly_wages

func squad_size() -> int:
	return PlayerIds.size()

func clone():
	var c = get_script().new(Id, Name, ShortName, Reputation, StadiumCapacity)
	c.FullName = FullName
	c.Country = Country
	c.FanBase = FanBase
	c.StadiumName = StadiumName
	c.PrimaryColor = PrimaryColor
	c.SecondaryColor = SecondaryColor
	c.Budget = Budget
	c.Balance = Balance
	c.LeagueId = LeagueId
	c.PreviousSeasonPosition = PreviousSeasonPosition
	c.FormHistory = FormHistory.duplicate()
	c.PlayerIds = PlayerIds.duplicate()
	c.StaffIds = StaffIds.duplicate()
	c.YouthPlayerIds = YouthPlayerIds.duplicate()
	c.ActiveSponsors = ActiveSponsors.duplicate()
	c.Points = Points
	c.GoalsFor = GoalsFor
	c.GoalsAgainst = GoalsAgainst
	c.Wins = Wins
	c.Draws = Draws
	c.Losses = Losses
	c.LeaguePosition = LeaguePosition
	c.StadiumGeneralLevel = StadiumGeneralLevel
	c.StadiumVipLevel = StadiumVipLevel
	c.StadiumSuiteLevel = StadiumSuiteLevel
	c.StadiumParkingLevel = StadiumParkingLevel
	return c

func _to_string() -> String:
	return "[Club: id=%s, name=%s, rep=%d]" % [Id, Name, Reputation]
