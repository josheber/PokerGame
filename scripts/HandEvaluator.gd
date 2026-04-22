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
	var rank_counts = {}

	# Count ranks
	for card in cards:
		rank_counts[card.rank] = rank_counts.get(card.rank, 0) + 1

	# Collect ranks
	var ranks = []
	for card in cards:
		ranks.append(card.rank)

	ranks.sort()

	# --------------------------------------------------
	# Check Flush
	# --------------------------------------------------
	var is_flush = true
	var first_suit = cards[0].suit

	for card in cards:
		if card.suit != first_suit:
			is_flush = false
			break

	# --------------------------------------------------
	# Check Straight
	# --------------------------------------------------
	var is_straight = true

	for i in range(1, ranks.size()):
		if ranks[i] != ranks[i - 1] + 1:
			is_straight = false
			break

	# Ace-low straight (A,2,3,4,5)
	if ranks == [2, 3, 4, 5, 14]:
		is_straight = true

	# --------------------------------------------------
	# Sort ranks by frequency, then value
	# --------------------------------------------------
	var sorted_ranks = rank_counts.keys()

	sorted_ranks.sort_custom(func(a, b):
		if rank_counts[a] == rank_counts[b]:
			return b - a
		return rank_counts[b] - rank_counts[a]
	)

	# --------------------------------------------------
	# Count patterns
	# --------------------------------------------------
	var pairs = 0
	var three = false
	var four = false

	for count in rank_counts.values():
		if count == 4:
			four = true
		elif count == 3:
			three = true
		elif count == 2:
			pairs += 1

	# --------------------------------------------------
	# HAND DETECTION (with tiebreakers)
	# --------------------------------------------------

	# Straight Flush
	if is_straight and is_flush:
		return make_result("Straight Flush", [ranks.max()])

	# Four of a Kind
	if four:
		return make_result("Four of a Kind", sorted_ranks)

	# Full House
	if three and pairs == 1:
		return make_result("Full House", sorted_ranks)

	# Flush
	if is_flush:
		var sorted_desc = ranks.duplicate()
		sorted_desc.reverse()
		return make_result("Flush", sorted_desc)

	# Straight
	if is_straight:
		return make_result("Straight", [ranks.max()])

	# Three of a Kind
	if three:
		return make_result("Three of a Kind", sorted_ranks)

	# Two Pair
	if pairs == 2:
		return make_result("Two Pair", sorted_ranks)

	# Pair
	if pairs == 1:
		return make_result("Pair", sorted_ranks)

	# High Card
	var sorted_desc = ranks.duplicate()
	sorted_desc.reverse()
	return make_result("High Card", sorted_desc)


# --------------------------------------------------
# HELPER FUNCTION
# --------------------------------------------------
static func make_result(name: String, tiebreakers: Array) -> Dictionary:
	return {
		"name": name,
		"rank_value": HAND_RANKS[name],
		"tiebreakers": tiebreakers
	}
