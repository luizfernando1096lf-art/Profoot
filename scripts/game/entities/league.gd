class_name League
extends RefCounted

var Id: String
var Name: String
var Country: String
var Tier: int
var ClubIds: Array = []
var PromotionSpots: int
var RelegationSpots: int
var PointsForWin: int = 3
var PointsForDraw: int = 1

func _init(id: String, name: String, country: String, tier: int, promotion_spots: int, relegation_spots: int):
	Id = id
	Name = name
	Country = country
	Tier = tier
	PromotionSpots = promotion_spots
	RelegationSpots = relegation_spots
