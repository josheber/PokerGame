class_name HandEvaluator

static func evaluate_hand(cards: Array) -> String:
	# -------------------------------------
	#Count how many times each rank appears
	# -------------------------------------
	var rank_counts = {}

	for card in cards:
		if rank_counts.has(card.rank):
			rank_counts[card.rank] += 1
		else:
			rank_counts[card.rank] = 1

	# -----------------------------------------
	# Extract and sort ranks
	# -----------------------------------------
	var ranks = []
	for card in cards:
		ranks.append(card.rank)

	ranks.sort()

	# -----------------------------------------
	# Check for Flush
	# -----------------------------------------
	var is_flush = true
	var first_suit = cards[0].suit

	for card in cards:
		if card.suit != first_suit:
			is_flush = false
			break

	# -----------------------------------------
	# Check for Straight
	# -----------------------------------------
	var is_straight = true

	for i in range(1, ranks.size()):
		if ranks[i] != ranks[i - 1] + 1:
			is_straight = false
			break

	# Special Case: Ace-low straight (A,2,3,4,5)
	# After sorting, this looks like: [2,3,4,5,14]
	if ranks == [2, 3, 4, 5, 14]:
		is_straight = true

	# -----------------------------------------
	# Analyze duplicate patterns
	# -----------------------------------------
	var pairs = 0
	var three_of_kind = false
	var four_of_kind = false

	for count in rank_counts.values():
		if count == 4:
			four_of_kind = true
		elif count == 3:
			three_of_kind = true
		elif count == 2:
			pairs += 1

	# -----------------------------------------
	# Evaluate in Correct Poker Priority
	# -----------------------------------------

	# 1. Straight Flush
	if is_straight and is_flush:
		return "Straight Flush"

	# 2. Four of a Kind
	if four_of_kind:
		return "Four of a Kind"

	# 3. Full House (3 + 2)
	if three_of_kind and pairs == 1:
		return "Full House"

	# 4. Flush
	if is_flush:
		return "Flush"

	# 5. Straight
	if is_straight:
		return "Straight"

	# 6. Three of a Kind
	if three_of_kind:
		return "Three of a Kind"

	# 7. Two Pair
	if pairs == 2:
		return "Two Pair"

	# 8. One Pair
	if pairs == 1:
		return "Pair"

	# 9. High Card
	return "High Card"
