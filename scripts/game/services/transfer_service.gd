class_name TransferService
extends RefCounted

const OFFER_VALIDITY_DAYS = 7
const MAX_SQUAD_SIZE = 35
const MIN_SQUAD_SIZE = 16

var _enums = null

func _get_enums():
	if _enums == null:
		_enums = load("res://scripts/game/enums.gd")
	return _enums

func make_offer(buyer, seller, player, offer, window_open = true):
	var Enums = _get_enums()
	if not window_open:
		return {"outcome": "rejected", "message": "Transfer window is closed", "counter_offer": null, "fee": 0.0}
	if buyer.Id == seller.Id:
		return {"outcome": "rejected", "message": "Cannot buy from yourself", "counter_offer": null, "fee": 0.0}
	if player.ClubId != seller.Id:
		return {"outcome": "rejected", "message": "Player does not belong to seller", "counter_offer": null, "fee": 0.0}
	if player.InjuryDaysRemaining > 14:
		return {"outcome": "rejected", "message": "Player is injured and cannot be transferred", "counter_offer": null, "fee": 0.0}
	if buyer.PlayerIds.size() >= MAX_SQUAD_SIZE:
		return {"outcome": "rejected", "message": "Buyer squad is full", "counter_offer": null, "fee": 0.0}
	if seller.PlayerIds.size() <= MIN_SQUAD_SIZE:
		return {"outcome": "rejected", "message": "Seller would have too few players", "counter_offer": null, "fee": 0.0}
	if buyer.Budget < offer.get("fee", 0.0):
		return {"outcome": "budget_insufficient", "message": "Buyer cannot afford the fee", "counter_offer": null, "fee": 0.0}
	var evaluation = _evaluate_offer(seller, player, offer)
	if evaluation == "rejected":
		return {"outcome": "rejected", "message": "Offer rejected by club", "counter_offer": null, "fee": offer.get("fee", 0.0)}
	if evaluation == "counter":
		var counter = _generate_counter_offer(seller, player, offer)
		if buyer.Budget < counter.get("fee", 0.0):
			return {"outcome": "budget_insufficient", "message": "Cannot afford counter offer", "counter_offer": counter, "fee": counter.get("fee", 0.0)}
		return {"outcome": "counter", "message": "Counter offer generated", "counter_offer": counter, "fee": counter.get("fee", 0.0)}
	if not player_willing_to_join(player, buyer, seller, offer):
		return {"outcome": "player_rejected", "message": "Player rejected the move", "counter_offer": null, "fee": offer.get("fee", 0.0)}
	return {"outcome": "accepted", "message": "Offer accepted", "counter_offer": null, "fee": offer.get("fee", 0.0)}

func complete_transfer(offer, buyer, seller, player, current_date, context = null) -> bool:
	if buyer == null or seller == null or player == null:
		return false
	if buyer.Id == seller.Id:
		return false
	if player.ClubId != seller.Id or not seller.PlayerIds.has(player.Id):
		return false
	var Enums = _get_enums()
	var fee = maxf(0.0, offer.get("fee", 0.0))
	if buyer.Budget < fee:
		return false
	if buyer.PlayerIds.size() >= MAX_SQUAD_SIZE and not buyer.PlayerIds.has(player.Id):
		return false
	if seller.PlayerIds.size() <= MIN_SQUAD_SIZE:
		return false
	var wage = maxf(0.0, offer.get("wage", player.Wage))
	var contract_years = clampi(int(offer.get("contract_years", 3)), 1, 5)

	buyer.Budget -= fee
	buyer.Balance -= fee
	seller.Budget += fee
	seller.Balance += fee
	var idx = seller.PlayerIds.find(player.Id)
	if idx >= 0:
		seller.PlayerIds.remove_at(idx)
	if buyer.PlayerIds.find(player.Id) < 0:
		buyer.PlayerIds.append(player.Id)
	player.transfer_to(buyer.Id)
	player.Wage = wage

	var transfer = _make_transfer(player, seller.Id, buyer.Id, fee, wage, contract_years, Enums.TransferStatus.Completed)
	transfer.FromClubName = seller.Name
	transfer.ToClubName = buyer.Name

	var contract = _make_contract(player, buyer.Id, wage, contract_years, current_date, Enums.ContractType.Permanent)
	player.ContractId = contract.id
	player.ContractEnd = contract.end_date.duplicate()

	if context != null:
		context.add_transfer(transfer)
		context.add_contract(contract)
		if fee > 0:
			context.add_finance(_make_finance(buyer.Id, Enums.FinanceType.TransferExpense, -fee, "Compra de " + player.display_name(), current_date))
			context.add_finance(_make_finance(seller.Id, Enums.FinanceType.TransferIncome, fee, "Venda de " + player.display_name(), current_date))
	return true

func sign_free_agent(club, player, wage, contract_years, current_date, context = null, signing_fee = 0.0) -> bool:
	if club == null or player == null or player.ClubId != "":
		return false
	if club.PlayerIds.size() >= MAX_SQUAD_SIZE:
		return false
	var Enums = _get_enums()
	signing_fee = maxf(0.0, signing_fee)
	if club.Budget < signing_fee:
		return false
	wage = maxf(0.0, wage)
	contract_years = clampi(contract_years, 1, 5)

	club.Budget -= signing_fee
	club.Balance -= signing_fee
	player.transfer_to(club.Id)
	club.add_player(player.Id)
	player.Wage = wage

	var contract = _make_contract(player, club.Id, wage, contract_years, current_date, Enums.ContractType.Permanent)
	player.ContractId = contract.id
	player.ContractEnd = contract.end_date.duplicate()

	if context != null:
		var transfer = _make_transfer(player, "", club.Id, 0.0, wage, contract_years, Enums.TransferStatus.Completed)
		transfer.FromClubName = "Agente Livre"
		transfer.ToClubName = club.Name
		context.add_transfer(transfer)
		context.add_contract(contract)
		if signing_fee > 0:
			context.add_finance(_make_finance(club.Id, Enums.FinanceType.TransferExpense, -signing_fee, "Luvas por " + player.display_name(), current_date))
	return true

func release_player(club, player, fee, current_date, context = null, buyer_name = "Mercado") -> bool:
	if club == null or player == null or player.ClubId != club.Id:
		return false
	if club.PlayerIds.size() <= MIN_SQUAD_SIZE:
		return false
	var Enums = _get_enums()
	fee = maxf(0.0, fee)
	club.Budget += fee
	club.Balance += fee
	club.remove_player(player.Id)
	player.ClubId = ""
	player.ContractId = ""
	player.ContractEnd = null

	if context != null:
		var transfer = _make_transfer(player, club.Id, "", fee, player.Wage, 0, Enums.TransferStatus.Completed)
		transfer.FromClubName = club.Name
		transfer.ToClubName = buyer_name
		context.add_transfer(transfer)
		if fee > 0:
			context.add_finance(_make_finance(club.Id, Enums.FinanceType.TransferIncome, fee, "Venda de " + player.display_name(), current_date))
	return true

func renew_contract(club, player, new_wage, contract_years, current_date, context = null, agent_fee = 0.0) -> bool:
	if club == null or player == null or player.ClubId != club.Id:
		return false
	var Enums = _get_enums()
	agent_fee = maxf(0.0, agent_fee)
	if club.Budget < agent_fee:
		return false
	new_wage = maxf(0.0, new_wage)
	contract_years = clampi(contract_years, 1, 5)

	var start_date = current_date
	if player.ContractEnd != null and _date_to_days(player.ContractEnd) >= _date_to_days(current_date):
		start_date = player.ContractEnd
	club.Budget -= agent_fee
	club.Balance -= agent_fee
	player.Wage = new_wage
	var contract = _make_contract(player, club.Id, new_wage, contract_years, start_date, Enums.ContractType.Permanent)
	player.ContractId = contract.id
	player.ContractEnd = contract.end_date.duplicate()
	if context != null:
		context.add_contract(contract)
		if agent_fee > 0:
			context.add_finance(_make_finance(club.Id, Enums.FinanceType.StaffSalary, -agent_fee, "Renovacao de " + player.display_name(), current_date))
	return true

func get_market_wage(player, club) -> float:
	if player == null or club == null:
		return 0.0
	return _estimate_wage(player, club)


func calculate_minimum_fee(player, seller):
	var Enums = _get_enums()
	var market_value = player.overall() * 10000.0
	var age_factor = 1.0
	if player.Age <= 21:
		age_factor = 1.5
	elif player.Age <= 25:
		age_factor = 1.3
	elif player.Age <= 28:
		age_factor = 1.0
	elif player.Age <= 31:
		age_factor = 0.7
	else:
		age_factor = 0.4
	var potential_factor = 1.0 + float(player.Potential - player.overall()) / 100.0
	var contract_length = 3
	var contract_factor = 1.0 + float(contract_length) * 0.1
	var form_factor = 0.7 + float(player.Form) / 100.0 * 0.6
	var role_factor = 1.0
	if player.Position == Enums.PlayerPosition.Goalkeeper:
		role_factor = 0.9
	elif player.Position == Enums.PlayerPosition.Forward:
		role_factor = 1.2
	var club_factor = 0.8 + float(seller.Reputation) / 100.0
	var result = market_value * age_factor * potential_factor * contract_factor * form_factor * role_factor * club_factor
	result = ceil(result / 1000.0) * 1000.0
	return result

func player_willing_to_join(player, target_club, current_club, offer):
	var score = 50.0
	var rep_diff = target_club.Reputation - current_club.Reputation
	score += float(rep_diff) * 0.3
	var wage_increase = offer.get("wage", player.Wage) - player.Wage
	if player.Wage > 0.0:
		if wage_increase > 0:
			score += mini(float(wage_increase) / player.Wage * 10.0, 20.0)
		else:
			score += maxf(float(wage_increase) / player.Wage * 5.0, -20.0)
	elif wage_increase > 0:
		# Jogador sem salario definido (ex.: agente livre): qualquer proposta
		# positiva conta como melhoria.
		score += 10.0
	score += float(player.Morale - 50) * 0.2
	if player.Age >= 30:
		score += 10.0
	if target_club.Reputation >= 80 and current_club.Reputation < 80:
		score += 15.0
	elif target_club.Reputation < current_club.Reputation:
		score -= 15.0
	return score >= 50.0

func find_transfer_targets(club, available_players, squad, all_clubs):
	var Enums = _get_enums()
	var suggestions = []
	var positions = [Enums.PlayerPosition.Goalkeeper, Enums.PlayerPosition.Defender, Enums.PlayerPosition.Midfielder, Enums.PlayerPosition.Forward]
	var squad_counts = {0: 0, 1: 0, 2: 0, 3: 0}
	for p in squad:
		squad_counts[p.Position] = squad_counts.get(p.Position, 0) + 1
	var targets_per_position = {0: 2, 1: 6, 2: 6, 3: 4}
	for pos in positions:
		var current = squad_counts.get(pos, 0)
		var target_count = targets_per_position.get(pos, 4)
		if current >= target_count:
			continue
		var shortage = target_count - current
		var added_for_position = 0
		for player in available_players:
			if player.Position != pos:
				continue
			if player.ClubId == club.Id:
				continue
			if player.overall() < 50:
				continue
			var estimated_fee = _estimate_fee(player, club)
			var estimated_wage = _estimate_wage(player, club)
			if estimated_fee > club.Budget:
				continue
			suggestions.append({
				"player": player,
				"position": pos,
				"priority": shortage,
				"estimated_fee": estimated_fee,
				"estimated_wage": estimated_wage,
				"overall": player.overall()
			})
			added_for_position += 1
			if added_for_position >= 5 * shortage:
				break
	suggestions.sort_custom(func(a, b): return a["priority"] > b["priority"])
	return suggestions.slice(0, 20)

func _evaluate_offer(seller, player, offer):
	var min_fee = calculate_minimum_fee(player, seller)
	var offered_fee = offer.get("fee", 0.0)
	if offered_fee >= min_fee * 1.2:
		return "accepted"
	var flexibility = _calculate_seller_flexibility(seller, player)
	var acceptable_min = min_fee * (1.0 - flexibility * 0.3)
	if offered_fee >= acceptable_min:
		return "accepted"
	if offered_fee >= min_fee * 0.6:
		return "counter"
	return "rejected"

func _generate_counter_offer(seller, player, original_offer):
	var min_fee = calculate_minimum_fee(player, seller)
	var flexibility = _calculate_seller_flexibility(seller, player)
	var counter_fee = min_fee * (1.0 + (1.0 - flexibility) * 0.2)
	counter_fee = ceil(counter_fee / 1000.0) * 1000.0
	var counter_wage = original_offer.get("wage", player.Wage) * 1.05
	counter_wage = ceil(counter_wage / 100.0) * 100.0
	return {"fee": counter_fee, "wage": counter_wage, "contract_years": original_offer.get("contract_years", 3)}

func _calculate_seller_flexibility(seller, player):
	var flexibility = 0.5
	if seller.Reputation >= 70:
		flexibility += 0.15
	if player.overall() >= 85:
		flexibility -= 0.1
	if seller.PlayerIds.size() <= MIN_SQUAD_SIZE + 2:
		flexibility -= 0.2
	if player.Age >= 30:
		flexibility += 0.15
	return clamp(flexibility, 0.1, 0.9)

func _estimate_fee(player, buyer):
	var base = player.overall() * 8000.0
	var age_mult = 1.0
	if player.Age <= 21:
		age_mult = 1.4
	elif player.Age <= 25:
		age_mult = 1.2
	elif player.Age <= 28:
		age_mult = 1.0
	elif player.Age <= 31:
		age_mult = 0.7
	else:
		age_mult = 0.4
	var potential_mult = 1.0 + float(player.Potential - player.overall()) / 100.0
	var result = base * age_mult * potential_mult
	return ceil(result / 1000.0) * 1000.0

func _estimate_wage(player, buyer):
	var base = player.overall() * 150.0
	var rep_mult = 0.5 + float(buyer.Reputation) / 100.0
	var result = base * rep_mult
	return ceil(result / 100.0) * 100.0

func _generate_id():
	var hex = "0123456789abcdef"
	var id = ""
	for i in range(36):
		if i == 8 or i == 13 or i == 18 or i == 23:
			id += "-"
		else:
			id += hex[randi() % hex.length()]
	return id

func _add_years(date, years):
	var result = date.duplicate()
	result["year"] = result.get("year", 0) + years
	return result

func _date_to_days(date: Dictionary) -> int:
	return date.get("year", 0) * 365 + date.get("month", 1) * 30 + date.get("day", 1)

func _make_transfer(player, from_club_id: String, to_club_id: String, fee: float, wage: float, contract_years: int, status: int):
	var TransferClass = load("res://scripts/game/entities/transfer.gd")
	var transfer = TransferClass.new(_generate_id(), player.Id, from_club_id, to_club_id, fee, wage, contract_years)
	transfer.PlayerName = player.display_name()
	transfer.PlayerAge = player.Age
	transfer.PlayerPosition = player.Position
	transfer.PlayerOverall = player.overall()
	transfer.Status = status
	return transfer

func _make_contract(player, club_id: String, wage: float, years: int, start_date, contract_type: int):
	var ContractClass = load("res://scripts/game/entities/contract.gd")
	return ContractClass.new(
		_generate_id(),
		player.Id,
		club_id,
		contract_type,
		start_date,
		_add_years(start_date, years),
		wage,
		0.0,
		0.0
	)

func _make_finance(club_id: String, finance_type: int, amount: float, description: String, date):
	var FinanceClass = load("res://scripts/game/entities/finance_record.gd")
	return FinanceClass.new(_generate_id(), club_id, finance_type, amount, date, description)
