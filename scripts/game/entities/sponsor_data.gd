class_name SponsorData
extends RefCounted

var Id: String
var Name: String
var Industry: String
var Reputation: int
var Category: int
var BaseMonthly: float

func _init(id: String, name: String, industry: String, rep: int, cat: int, base: float):
	Id = id
	Name = name
	Industry = industry
	Reputation = clampi(rep, 1, 100)
	Category = cat
	BaseMonthly = base
