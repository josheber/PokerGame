extends Node

# --------------------------------------------------
# GAME STATES
# --------------------------------------------------
enum GameState {
	DEALING,
	SHOWDOWN,
	RESET
}

var current_state = GameState.DEALING

# --------------------------------------------------
# GAME DATA
# --------------------------------------------------
var deck
var player_hand = []
var house_hand = []

# --------------------------------------------------
# START
# --------------------------------------------------
func _ready():
	start_round()


# --------------------------------------------------
# ROUND START
# --------------------------------------------------
func start_round():
	print("\n======================")
	print("NEW ROUND")
	print("======================")

	deck = Deck.new()
	deck.build_deck()
	deck.shuffle()

	player_hand.clear()
	house_hand.clear()

	current_state = GameState.DEALING
	deal_hands()

	current_state = GameState.SHOWDOWN
	showdown()

	current_state = GameState.RESET
	reset_round()


# --------------------------------------------------
# DEAL CARDS
# --------------------------------------------------
func deal_hands():
	for i in range(5):
		player_hand.append(deck.draw_card())
		house_hand.append(deck.draw_card())

	print_hand("Player", player_hand)
	print_hand("House", house_hand)


# --------------------------------------------------
# SHOWDOWN
# --------------------------------------------------
func showdown():
	print("\n--- SHOWDOWN ---")

	var player_result = HandEvaluator.evaluate_hand(player_hand)
	var house_result = HandEvaluator.evaluate_hand(house_hand)

	print("Player: ", player_result.name)
	print("House: ", house_result.name)

	if player_result.rank_value > house_result.rank_value:
		print("Player Wins")
	elif player_result.rank_value < house_result.rank_value:
		print("House Wins")
	else:
		print("Tie")


# --------------------------------------------------
# RESET
# --------------------------------------------------
func reset_round():
	print("\n--- ROUND COMPLETE ---")

	await get_tree().create_timer(8.0).timeout
	start_round()


# --------------------------------------------------
# PRINT HAND
# --------------------------------------------------
func print_hand(owner: String, hand: Array):
	var output = owner + " Cards: "

	for card in hand:
		output += str(card.rank) + " of " + str(card.suit) + ", "

	print(output)
