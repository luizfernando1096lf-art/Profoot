class_name SponsorService
extends RefCounted

const MASTER = 0
const SECONDARY = 1

var _all_sponsors: Array = []

func _init():
	_build_sponsor_db()

func all_sponsors() -> Array:
	return _all_sponsors

func get_sponsor(id: String):
	for s in _all_sponsors:
		if s.Id == id:
			return s
	return null

func generate_offers(club, season_year: int) -> Array:
	if club == null:
		return []
	var rep = club.Reputation
	var pos = _estimate_club_quality(club)
	var max_master_count = 1
	var max_secondary = 4
	var current_masters = 0
	var current_secondary = 0
	for d in club.ActiveSponsors:
		if typeof(d) != TYPE_OBJECT or d == null:
			continue
		if !d.Active:
			continue
		if d.is_expired(season_year):
			continue
		if d.Category == MASTER:
			current_masters += 1
		else:
			current_secondary += 1
	var offers = []
	var available_master = max_master_count - current_masters
	var available_secondary = max_secondary - current_secondary
	var pool = _all_sponsors.duplicate()
	pool.sort_custom(func(a, b): return b.Reputation - a.Reputation)
	for s in pool:
		if offers.size() >= 8:
			break
		var eligible = false
		if s.Category == MASTER and available_master > 0:
			eligible = true
		elif s.Category != MASTER and available_secondary > 0:
			eligible = true
		if !eligible:
			continue
		var rep_gap = s.Reputation - rep
		if rep_gap > 20:
			continue
		var roll = randi() % 100
		if rep_gap <= -20:
			if roll < 80:
				eligible = false
		elif rep_gap <= -10:
			if roll < 40:
				eligible = false
		elif rep_gap <= 0:
			if roll < 25:
				eligible = false
		elif rep_gap <= 10:
			if roll < 50:
				eligible = false
		else:
			if roll < 70:
				eligible = false
		if !eligible:
			continue
		var value = _calculate_offer_value(s, rep, pos)
		offers.append({
			"sponsor": s,
			"monthly_value": value,
			"annual_value": value * 12.0,
			"duration": 2 + randi() % 2,
			"is_master": s.Category == MASTER
		})
	offers.sort_custom(func(a, b): return b.monthly_value - a.monthly_value)
	return offers.slice(0, 6)

func accept_offer(club, offer, season_year: int) -> SponsorshipDeal:
	var sponsor = offer.sponsor
	var year = maxi(season_year, 2026)
	var new_id = "sponsor_" + club.Id + "_" + sponsor.Id + "_" + str(year)
	var deal = SponsorshipDeal.new(
		new_id, club.Id, sponsor.Id, sponsor.Name,
		sponsor.Industry, sponsor.Category,
		offer.monthly_value, year, offer.duration
	)
	if sponsor.Category == MASTER:
		for d in club.ActiveSponsors:
			if typeof(d) != TYPE_OBJECT or d == null:
				continue
			if d.Category == MASTER and d.Active:
				d.Active = false
	club.ActiveSponsors.append(deal)
	return deal

func cancel_deal(club, deal_id: String):
	for i in range(club.ActiveSponsors.size()):
		var d = club.ActiveSponsors[i]
		if typeof(d) != TYPE_OBJECT or d == null:
			continue
		if d.Id == deal_id:
			d.Active = false
			return true
	return false

func expire_deals(club, current_season_year: int):
	for d in club.ActiveSponsors:
		if typeof(d) != TYPE_OBJECT or d == null:
			continue
		if d.Active and d.is_expired(current_season_year):
			d.Active = false

func get_active_sponsors(club) -> Array:
	var result = []
	for d in club.ActiveSponsors:
		if typeof(d) != TYPE_OBJECT or d == null:
			continue
		if d.Active:
			result.append(d)
	return result

func get_sponsor_annual_revenue(club) -> float:
	var total = 0.0
	for d in club.ActiveSponsors:
		if typeof(d) != TYPE_OBJECT or d == null:
			continue
		if d.Active:
			total += d.annual_value()
	return total

func get_sponsor_monthly_revenue(club) -> float:
	var total = 0.0
	for d in club.ActiveSponsors:
		if typeof(d) != TYPE_OBJECT or d == null:
			continue
		if d.Active:
			total += d.MonthlyValue
	return total

func record_sponsor_revenue(club, season_year: int) -> float:
	return get_sponsor_annual_revenue(club)

func _calculate_offer_value(sponsor, club_rep: int, club_quality: float) -> float:
	var rep_factor = 0.5 + float(sponsor.Reputation) / 100.0 * 0.5
	var club_factor = 0.5 + float(club_rep) / 100.0 * 0.5
	var quality_factor = 0.8 + club_quality * 0.4
	var base = sponsor.BaseMonthly
	var value = base * rep_factor * club_factor * quality_factor
	var rounded = ceil(value / 500.0) * 500.0
	if sponsor.Category == MASTER:
		rounded = maxf(rounded, 50000.0)
	else:
		rounded = maxf(rounded, 2000.0)
	return rounded

func _estimate_club_quality(club) -> float:
	var quality = float(club.Reputation) / 100.0
	var pos = club.LeaguePosition
	if pos > 0 and pos <= 20:
		quality -= float(pos - 1) / 40.0
	return clamp(quality, 0.0, 1.0)

func _build_sponsor_db():
	var Enums = load("res://scripts/game/enums.gd")
	var data = [
		["ValeDoAco", "Vale do Aco Mineracao", "Mineracao", 92, MASTER, 120000],
		["PetroBrasil", "PetroBrasil", "Energia", 95, MASTER, 150000],
		["BancoNacional", "Banco Nacional", "Financeiro", 93, MASTER, 140000],
		["TechVision", "TechVision Telecom", "Telecomunicacoes", 88, MASTER, 110000],
		["AutoMais", "AutoMais Motors", "Automotivo", 85, MASTER, 100000],
		["BrasilFoods", "Brasil Foods", "Alimentos", 82, MASTER, 95000],
		["SaudeViva", "SaudeViva Planos", "Saude", 80, MASTER, 90000],
		["EnergiaBR", "EnergiaBR", "Energia", 78, MASTER, 85000],
		["TelecomBR", "TelecomBR", "Telecomunicacoes", 76, MASTER, 80000],
		["SuperMercadoBR", "SuperMercadoBR", "Varejo", 74, MASTER, 75000],
		["ConstrutoraNova", "Construtora Nova Era", "Construcao", 72, MASTER, 70000],
		["BebidasNacionais", "Bebidas Nacionais", "Bebidas", 88, MASTER, 115000],
		["SeguroTotal", "Seguro Total", "Seguros", 70, MASTER, 65000],
		["EducaBrasil", "EducaBrasil", "Educacao", 68, MASTER, 60000],
		["LogisticaBR", "LogisticaBR", "Logistica", 66, MASTER, 55000],
		["QuimicaNacional", "Quimica Nacional", "Quimica", 64, MASTER, 50000],
		["AguiaSeguros", "Aguia Seguros", "Seguros", 71, MASTER, 68000],
		["BancoDoPovo", "Banco do Povo", "Financeiro", 83, MASTER, 98000],
		["SorveteKilata", "Sorvete Kilata", "Alimentos", 55, SECONDARY, 8000],
		["PadariaPaoQuente", "Padaria Pao Quente", "Alimentos", 25, SECONDARY, 2000],
		["AcougueBoiGordo", "Acougue Boi Gordo", "Alimentos", 30, SECONDARY, 2500],
		["PizzariaBella", "Pizzaria Bella Italia", "Alimentos", 35, SECONDARY, 3000],
		["RestauranteSabor", "Restaurante Sabor Caseiro", "Alimentos", 40, SECONDARY, 3500],
		["CafeteriaCoffee", "Cafeteria Coffee Break", "Alimentos", 28, SECONDARY, 2200],
		["HamburgueriaKing", "Hamburgueria King", "Alimentos", 45, SECONDARY, 4500],
		["ChurrascariaGaucha", "Churrascaria Gaucha", "Alimentos", 50, SECONDARY, 5500],
		["SushiBar", "Sushi Bar Oriental", "Alimentos", 38, SECONDARY, 3200],
		["LanchoneteRapida", "Lanchonete Rapida", "Alimentos", 32, SECONDARY, 2800],
		["SorveteriaGelada", "Sorveteria Gelada", "Alimentos", 22, SECONDARY, 1800],
		["ConfeitariaDoce", "Confeitaria Doce Vida", "Alimentos", 27, SECONDARY, 2100],
		["MercadinhoAmigo", "Mercadinho Amigo", "Varejo", 42, SECONDARY, 4000],
		["LojaTech", "Loja Tech Popular", "Tecnologia", 48, SECONDARY, 5000],
		["PapelariaEscrita", "Papelaria Escrita Fina", "Varejo", 20, SECONDARY, 1500],
		["FarmarciaPopular", "Farmacia Popular", "Saude", 52, SECONDARY, 6000],
		["OticaVisao", "Otica Visao Clara", "Saude", 33, SECONDARY, 3000],
		["ClinicaDental", "Clinica Dental Sorriso", "Saude", 44, SECONDARY, 4200],
		["AcademiaCorpo", "Academia Corpo Perfeito", "Esportes", 55, SECONDARY, 7000],
		["LojaEsportiva", "Loja Esportiva Total", "Esportes", 58, SECONDARY, 8000],
		["BikeShop", "Bike Shop Ciclovia", "Esportes", 36, SECONDARY, 3500],
		["PiscinaClub", "Piscina Club Aquatico", "Esportes", 30, SECONDARY, 2800],
		["ArtesMarciais", "CT Artes Marciais", "Esportes", 25, SECONDARY, 2200],
		["TimeFutebolSociety", "Arena Society FC", "Esportes", 34, SECONDARY, 3200],
		["LojaSurf", "Loja Surf Wave", "Esportes", 28, SECONDARY, 2500],
		["AutoMecanica", "Auto Mecanica Rapid", "Automotivo", 38, SECONDARY, 3800],
		["OficinaPneus", "Oficina Pneus Novo", "Automotivo", 35, SECONDARY, 3200],
		["LavaRapido", "Lava Rapido Jet", "Automotivo", 30, SECONDARY, 2500],
		["AutoPecas", "Auto Pecas Brasil", "Automotivo", 42, SECONDARY, 4000],
		["ConcessionariaTop", "Concessionaria Top Car", "Automotivo", 55, SECONDARY, 6500],
		["EscolaAutomacao", "Escola Automacao", "Educacao", 32, SECONDARY, 3000],
		["CursinhoPreVest", "Cursinho Pre-Vestibular", "Educacao", 38, SECONDARY, 3500],
		["EscolaIdiomas", "Escola de Idiomas Global", "Educacao", 42, SECONDARY, 4000],
		["CursoOnline", "Curso Online Educa", "Educacao", 36, SECONDARY, 3200],
		["UniversidadePrivada", "Universidade Privada", "Educacao", 58, SECONDARY, 7500],
		["TechSolutions", "TechSolutions Software", "Tecnologia", 60, SECONDARY, 9000],
		["GameStudio", "Game Studio Brasil", "Tecnologia", 45, SECONDARY, 5000],
		["AppDev", "AppDev Mobile", "Tecnologia", 40, SECONDARY, 4200],
		["HostProvedor", "Host Provedor", "Tecnologia", 35, SECONDARY, 3500],
		["SoftwareGestao", "Software Gestao Total", "Tecnologia", 50, SECONDARY, 5500],
		["EcommerceShop", "Ecommerce Shop BR", "Tecnologia", 48, SECONDARY, 5200],
		["InternetFibra", "Internet Fibra Rapida", "Telecomunicacoes", 52, SECONDARY, 6000],
		["TelefoniaMovel", "Telefonia Movel", "Telecomunicacoes", 48, SECONDARY, 5500],
		["RadioFM", "Radio FM Esportes", "Midia", 44, SECONDARY, 4500],
		["TVLocal", "TV Local Cidade", "Midia", 50, SECONDARY, 5500],
		["JornalCidade", "Jornal da Cidade", "Midia", 38, SECONDARY, 3500],
		["PortalNoticias", "Portal de Noticias Online", "Midia", 42, SECONDARY, 4000],
		["RevistaEsportiva", "Revista Esportiva", "Midia", 46, SECONDARY, 4800],
		["ImobiliariaCasa", "Imobiliaria Casa Nova", "Imobiliario", 32, SECONDARY, 3000],
		["ConstrutoraPlus", "Construtora Plus", "Construcao", 40, SECONDARY, 4000],
		["ArquitetaStudio", "Arquiteta Studio", "Construcao", 28, SECONDARY, 2500],
		["DecoracaoLar", "Decoracao Lar Feliz", "Varejo", 25, SECONDARY, 2200],
		["MoveisPlanejados", "Moveis Planejados", "Varejo", 35, SECONDARY, 3500],
		["Eletrodomesticos", "EletroDomesticos BR", "Varejo", 45, SECONDARY, 4800],
		["ModaEsportiva", "Moda Esportiva Ativa", "Vestuario", 50, SECONDARY, 5500],
		["CalcadosCorrida", "Calcados de Corrida", "Vestuario", 38, SECONDARY, 3800],
		["RoupasCasual", "Roupas Casual Wear", "Vestuario", 32, SECONDARY, 3000],
		["JeansFactory", "Jeans Factory", "Vestuario", 35, SECONDARY, 3200],
		["ModaFeminina", "Moda Feminina Chique", "Vestuario", 30, SECONDARY, 2800],
		["TransportadoraRapida", "Transportadora Rapida", "Logistica", 42, SECONDARY, 4200],
		["EntregasExpress", "Entregas Express", "Logistica", 38, SECONDARY, 3800],
		["MudasMuda", "Mudas Muda Tudo", "Logistica", 25, SECONDARY, 2000],
		["FretadoCity", "Fretado City", "Transporte", 30, SECONDARY, 2800],
		["TaxiSeguro", "Taxi Seguro", "Transporte", 28, SECONDARY, 2500],
		["VanEscolar", "Van Escolar", "Transporte", 22, SECONDARY, 1800],
		["PostoGasolina", "Posto Gasolina Amigo", "Energia", 40, SECONDARY, 4000],
		["SolarEnergia", "Solar Energia Limpa", "Energia", 48, SECONDARY, 5000],
		["AguaMineral", "Agua Mineral Pura", "Bebidas", 45, SECONDARY, 4500],
		["CervejaArtesanal", "Cerveja Artesanal", "Bebidas", 50, SECONDARY, 5500],
		["Refrigerantes", "Refrigerantes Gase", "Bebidas", 42, SECONDARY, 4000],
		["SucosNaturais", "Sucos Naturais Vida", "Bebidas", 35, SECONDARY, 3200],
		["VinhoImportado", "Vinho Importado Selecao", "Bebidas", 30, SECONDARY, 2800],
		["HotelTurismo", "Hotel Turismo BR", "Hotelaria", 48, SECONDARY, 5000],
		["PousadaVila", "Pousada Vila Verde", "Hotelaria", 30, SECONDARY, 2800],
		["AgenciaViagem", "Agencia Viagem Total", "Turismo", 42, SECONDARY, 4000],
		["ParqueAquatico", "Parque Aquatico Ondas", "Entretenimento", 38, SECONDARY, 3800],
		["CinemaCidade", "Cinema Cidade", "Entretenimento", 35, SECONDARY, 3200],
		["BolicheDiversao", "Boliche Diversao", "Entretenimento", 25, SECONDARY, 2200],
		["ParqueDiversoes", "Parque de Diversoes", "Entretenimento", 40, SECONDARY, 4000],
		["CartaoCredito", "Cartao Credito Popular", "Financeiro", 55, SECONDARY, 7000],
		["FintechBR", "FintechBR Pagamentos", "Financeiro", 50, SECONDARY, 6000],
		["InvestimentosFundo", "Investimentos Fundo BR", "Financeiro", 52, SECONDARY, 6500],
		["BancoRegional", "Banco Regional", "Financeiro", 58, SECONDARY, 8000],
	]
	for d in data:
		var s = SponsorData.new(d[0], d[1], d[2], d[3], d[4], d[5])
		_all_sponsors.append(s)
