class_name SponsorshipDeal
extends RefCounted

var Id: String
var ClubId: String
var SponsorId: String
var SponsorName: String
var Industry: String
var Category: int
var MonthlyValue: float
var StartSeason: int
var DurationYears: int
var Active: bool = true

func _init(id: String, club_id: String, sponsor_id: String, name: String, industry: String, cat: int, value: float, start: int, years: int):
	Id = id
	ClubId = club_id
	SponsorId = sponsor_id
	SponsorName = name
	Industry = industry
	Category = cat
	MonthlyValue = value
	StartSeason = start
	DurationYears = years

func annual_value() -> float:
	return MonthlyValue * 12.0

func end_season() -> int:
	return StartSeason + DurationYears

func is_expired(current_season_year: int) -> bool:
	return current_season_year >= end_season()
