class_name BrazilianClubs
extends RefCounted

const SERIE_A = [
	{"name": "Flamengo", "short": "FLA", "reputation": 90, "capacity": 78000, "primary": "#CC0000", "secondary": "#000000"},
	{"name": "Palmeiras", "short": "PAL", "reputation": 88, "capacity": 43700, "primary": "#006437", "secondary": "#FFFFFF"},
	{"name": "Santos", "short": "SAN", "reputation": 85, "capacity": 21600, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "S\u00e3o Paulo", "short": "SAO", "reputation": 84, "capacity": 67000, "primary": "#CC0000", "secondary": "#000000"},
	{"name": "Corinthians", "short": "COR", "reputation": 86, "capacity": 49000, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "Gr\u00eamio", "short": "GRE", "reputation": 83, "capacity": 55600, "primary": "#0066CC", "secondary": "#FFFFFF"},
	{"name": "Internacional", "short": "INT", "reputation": 82, "capacity": 50900, "primary": "#CC0000", "secondary": "#FFFFFF"},
	{"name": "Cruzeiro", "short": "CRU", "reputation": 80, "capacity": 62000, "primary": "#0000CC", "secondary": "#FFFFFF"},
	{"name": "Atl\u00e9tico-MG", "short": "CAM", "reputation": 81, "capacity": 46000, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "Fluminense", "short": "FLU", "reputation": 78, "capacity": 22000, "primary": "#800000", "secondary": "#FFFFFF"},
	{"name": "Botafogo", "short": "BOT", "reputation": 76, "capacity": 18000, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "Vasco da Gama", "short": "VAS", "reputation": 77, "capacity": 21000, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "Bahia", "short": "BAH", "reputation": 74, "capacity": 48000, "primary": "#0000CC", "secondary": "#FFFFFF"},
	{"name": "Sport Recife", "short": "SPO", "reputation": 72, "capacity": 33000, "primary": "#CC0000", "secondary": "#000000"},
	{"name": "Fortaleza", "short": "FOR", "reputation": 73, "capacity": 63000, "primary": "#0000CC", "secondary": "#FFFFFF"},
	{"name": "Cear\u00e1", "short": "CEA", "reputation": 71, "capacity": 63000, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "Athletico-PR", "short": "CAP", "reputation": 75, "capacity": 43000, "primary": "#CC0000", "secondary": "#000000"},
	{"name": "Coritiba", "short": "CFC", "reputation": 70, "capacity": 40000, "primary": "#006600", "secondary": "#FFFFFF"},
	{"name": "Goi\u00e1s", "short": "GOI", "reputation": 68, "capacity": 15000, "primary": "#006600", "secondary": "#FFFFFF"},
	{"name": "Cuiab\u00e1", "short": "CUI", "reputation": 65, "capacity": 44000, "primary": "#006600", "secondary": "#FFFFFF"},
]

const SERIE_B = [
	{"name": "Ava\u00ed", "short": "AVA", "reputation": 62, "capacity": 20000, "primary": "#0066CC", "secondary": "#FFFFFF"},
	{"name": "Chapecoense", "short": "CHA", "reputation": 64, "capacity": 20000, "primary": "#006600", "secondary": "#FFFFFF"},
	{"name": "Am\u00e9rica-MG", "short": "AME", "reputation": 63, "capacity": 16000, "primary": "#006600", "secondary": "#FFFFFF"},
	{"name": "Vit\u00f3ria", "short": "VIT", "reputation": 66, "capacity": 35000, "primary": "#CC0000", "secondary": "#000000"},
	{"name": "CRB", "short": "CRB", "reputation": 60, "capacity": 19000, "primary": "#CC0000", "secondary": "#FFFFFF"},
	{"name": "Santa Cruz", "short": "STA", "reputation": 61, "capacity": 60000, "primary": "#CC0000", "secondary": "#FFFFFF"},
	{"name": "N\u00e1utico", "short": "NAU", "reputation": 59, "capacity": 22000, "primary": "#CC0000", "secondary": "#FFFFFF"},
	{"name": "Ponte Preta", "short": "PON", "reputation": 62, "capacity": 20000, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "Guarani", "short": "GUA", "reputation": 60, "capacity": 18000, "primary": "#006600", "secondary": "#FFFFFF"},
	{"name": "Vila Nova", "short": "VIL", "reputation": 58, "capacity": 12000, "primary": "#CC0000", "secondary": "#FFFFFF"},
	{"name": "Brusque", "short": "BRU", "reputation": 55, "capacity": 5000, "primary": "#006600", "secondary": "#FFFFFF"},
	{"name": "Sampaio Corr\u00eaa", "short": "SAM", "reputation": 57, "capacity": 15000, "primary": "#006600", "secondary": "#FFFFFF"},
	{"name": "Remo", "short": "REM", "reputation": 58, "capacity": 14000, "primary": "#0000CC", "secondary": "#FFFFFF"},
	{"name": "Paysandu", "short": "PAY", "reputation": 59, "capacity": 16000, "primary": "#0000CC", "secondary": "#FFFFFF"},
	{"name": "ABC", "short": "ABC", "reputation": 56, "capacity": 18000, "primary": "#FFFFFF", "secondary": "#000000"},
	{"name": "Botafogo-PB", "short": "BTP", "reputation": 55, "capacity": 8000, "primary": "#CC0000", "secondary": "#FFFFFF"},
	{"name": "Volta Redonda", "short": "VOL", "reputation": 56, "capacity": 12000, "primary": "#FF6600", "secondary": "#FFFFFF"},
	{"name": "Londrina", "short": "LON", "reputation": 60, "capacity": 10000, "primary": "#0000CC", "secondary": "#FFFFFF"},
	{"name": "Oper\u00e1rio", "short": "OPE", "reputation": 57, "capacity": 8000, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "Novorizontino", "short": "NOV", "reputation": 58, "capacity": 12000, "primary": "#FF6600", "secondary": "#FFFFFF"},
]

const SERIE_C = [
	{"name": "Tombense", "short": "TOM", "reputation": 50, "capacity": 6000, "primary": "#CC0000", "secondary": "#FFFFFF"},
	{"name": "Confian\u00e7a", "short": "CON", "reputation": 52, "capacity": 15000, "primary": "#0000CC", "secondary": "#FFFFFF"},
	{"name": "Ituano", "short": "ITU", "reputation": 51, "capacity": 18000, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "Botafogo-SP", "short": "BTS", "reputation": 53, "capacity": 18000, "primary": "#CC0000", "secondary": "#FFFFFF"},
	{"name": "Figueirense", "short": "FIG", "reputation": 58, "capacity": 19000, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "Crici\u00fama", "short": "CRI", "reputation": 56, "capacity": 17000, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "Juventude", "short": "JUV", "reputation": 60, "capacity": 20000, "primary": "#006600", "secondary": "#FFFFFF"},
	{"name": "Ypiranga-RS", "short": "YPI", "reputation": 48, "capacity": 5000, "primary": "#CC0000", "secondary": "#FFFFFF"},
	{"name": "Floresta", "short": "FLO", "reputation": 47, "capacity": 5000, "primary": "#006600", "secondary": "#FFFFFF"},
	{"name": "Manaus", "short": "MAN", "reputation": 49, "capacity": 10000, "primary": "#0000CC", "secondary": "#FFFFFF"},
	{"name": "S\u00e3o Jos\u00e9-RS", "short": "SJO", "reputation": 48, "capacity": 5000, "primary": "#0000CC", "secondary": "#FFFFFF"},
	{"name": "Aparecidense", "short": "APA", "reputation": 45, "capacity": 5000, "primary": "#006600", "secondary": "#FFFFFF"},
	{"name": "Ferrovi\u00e1rio", "short": "FER", "reputation": 49, "capacity": 7000, "primary": "#CC0000", "secondary": "#FFFFFF"},
	{"name": "Altos", "short": "ALT", "reputation": 46, "capacity": 5000, "primary": "#CC0000", "secondary": "#FFFFFF"},
	{"name": "Campinense", "short": "CMP", "reputation": 47, "capacity": 8000, "primary": "#000000", "secondary": "#FFFFFF"},
	{"name": "Treze", "short": "TRE", "reputation": 46, "capacity": 7000, "primary": "#FFFFFF", "secondary": "#000000"},
	{"name": "Caxias", "short": "CAX", "reputation": 52, "capacity": 20000, "primary": "#006600", "secondary": "#FFFFFF"},
	{"name": "Brasil de Pelotas", "short": "BRA", "reputation": 55, "capacity": 12000, "primary": "#0066CC", "secondary": "#FFFFFF"},
	{"name": "S\u00e3o Bernardo", "short": "SBE", "reputation": 47, "capacity": 8000, "primary": "#0066CC", "secondary": "#FFFFFF"},
	{"name": "Athletic Club-MG", "short": "ACM", "reputation": 45, "capacity": 5000, "primary": "#000000", "secondary": "#FFFFFF"},
]

static func get_club_data(division: int) -> Array:
	match division:
		0: return SERIE_A
		1: return SERIE_B
		2: return SERIE_C
		_: return SERIE_C

static func get_league_name(division: int) -> String:
	match division:
		0: return "Campeonato Brasileiro S\u00e9rie A"
		1: return "Campeonato Brasileiro S\u00e9rie B"
		2: return "Campeonato Brasileiro S\u00e9rie C"
		_: return "Campeonato Brasileiro"

static func get_league_tier(division: int) -> int:
	return division + 1
