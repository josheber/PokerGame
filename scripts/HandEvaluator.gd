class_name HandEvaluator

# --------------------------------------------------
# HAND RANK VALUES
# --------------------------------------------------
const HAND_RANKS = {
	"High Card": 0,
	"Pair": 1,
	"Two Pair": 2,
	"Three of a Kind": 3,
	"Straight": 4,
	"Flush": 5,
	"Full House": 6,
	"Four of a Kind": 7,
	"Straight Flush": 8
}

# --------------------------------------------------
# MAIN FUNCTION
# --------------------------------------------------
static func evaluate_hand(cards: Array) -> Dictionary:
	# -------------------------
	# Count ranks
	# -------------------------
	var rank_counts = {}

	for card in cards:
		if rank_counts.has(card.rank):
			rank_counts[card.rank] += 1
		else:
			rank_counts[card.rank] = 1

	# -------------------------
	# Get sorted ranks
	# -------------------------
	var ranks = []
	for card in cards:
		ranks.append(card.rank)

	ranks.sort()

	# -------------------------
	# Check flush
	# -------------------------
	var is_flush = true
	var first_suit = cards[0].suit

	for card in cards:
		if card.suit != first_suit:
			is_flush = false
			break

	# -------------------------
	# Check straight
	# -------------------------
	var is_straight = true

	for i in range(1, ranks.size()):
		if ranks[i] != ranks[i - 1] + 1:
			is_straight = false
			break

	# Ace-low straight (A,2,3,4,5)
	if ranks == [2, 3, 4, 5, 14]:
		is_straight = true

	# -------------------------
	# Count patterns
	# -------------------------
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

	# -------------------------
	# Determine hand (priority order)
	# -------------------------
	if is_straight and is_flush:
		return make_result("Straight Flush")

	if four_of_kind:
		return make_result("Four of a Kind")

	if three_of_kind and pairs == 1:
		return make_result("Full House")

	if is_flush:
		return make_result("Flush")

	if is_straight:
		return make_result("Straight")

	if three_of_kind:
		return make_result("Three of a Kind")

	if pairs == 2:
		return make_result("Two Pair")

	if pairs == 1:
		return make_result("Pair")

	return make_result("High Card")


# --------------------------------------------------
# HELPER: CREATE RESULT OBJECT
# --------------------------------------------------
static func make_result(name: String) -> Dictionary:
	return {
		"name": name,
		"rank_value": HAND_RANKS[name]
	}
