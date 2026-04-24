extends Control

# --------------------------------------------------
# GAME STATES
# --------------------------------------------------
enum GameState {
	DEALING,
	PLAYER_DRAW,
	RESOLVE,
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
var selected_cards: Array = []

# --------------------------------------------------
# UI REFERENCES
# --------------------------------------------------
@onready var player_hand_ui = $PlayerHand
@onready var house_hand_ui = $HouseHand

# --------------------------------------------------
# START
# --------------------------------------------------
func _ready():
	start_round()


# --------------------------------------------------
# START ROUND
# --------------------------------------------------
func start_round():
	
	print("\nNEW ROUND")

	deck = Deck.new()
	deck.build_deck()
	deck.shuffle()

	player_hand.clear()
	house_hand.clear()
	selected_cards.clear()

	current_state = GameState.DEALING

	deal_hands()

	
	await get_tree().process_frame

	current_state = GameState.PLAYER_DRAW


# --------------------------------------------------
# DEAL HANDS
# --------------------------------------------------
func deal_hands():
	for i in range(5):
		var p_card = deck.draw_card()
		player_hand.append(p_card)
		p_card.card_pressed.connect(_on_player_card_pressed)

		house_hand.append(deck.draw_card())

	render_hand(player_hand, player_hand_ui)
	render_hand(house_hand, house_hand_ui)

	print_hand("Player", player_hand)
	print_hand("House", house_hand)


# --------------------------------------------------
# RENDER HAND
# --------------------------------------------------
func render_hand(hand: Array, container: Node):
	for child in container.get_children():
		container.remove_child(child)

	for card in hand:
		container.add_child(card)

		if not card.card_pressed.is_connected(_on_player_card_pressed):
			card.card_pressed.connect(_on_player_card_pressed)


# --------------------------------------------------
# PLAYER CARD SELECTION INPUT
# --------------------------------------------------
func _on_player_card_pressed(card):
	if current_state != GameState.PLAYER_DRAW:
		return

	if selected_cards.has(card):
		selected_cards.erase(card)
		card.set_selected(false)
	else:
		selected_cards.append(card)
		card.set_selected(true)


# --------------------------------------------------
# CONFIRM BUTTON (NOW ONLY CONFIRMS SELECTION)
# --------------------------------------------------
func _on_confirm_button_pressed():
	confirm_selection()


# --------------------------------------------------
# NEW FLOW: CONFIRM SELECTION ONLY
# --------------------------------------------------
func confirm_selection():
	if current_state != GameState.PLAYER_DRAW:
		return

	current_state = GameState.RESOLVE

	print("\n--- DRAW RESOLUTION ---")

	# Step 1: Replace player cards
	player_draw()

	# Step 2: Replace house cards
	house_draw()

	# Step 3: Wait so player can SEE final hands
	await get_tree().create_timer(1.5).timeout

	# Step 4: Showdown AFTER delay
	current_state = GameState.SHOWDOWN
	showdown()

	current_state = GameState.RESET
	reset_round()


# --------------------------------------------------
# PLAYER DRAW
# --------------------------------------------------
func player_draw():
	var new_hand = []

	for card in player_hand:
		if selected_cards.has(card):
			new_hand.append(deck.draw_card())
		else:
			new_hand.append(card)

	player_hand = new_hand
	selected_cards.clear()

	render_hand(player_hand, player_hand_ui)

# --------------------------------------------------
# HOUSE DRAW
# --------------------------------------------------
func house_draw():
	var keep_ranks = get_keep_ranks(house_hand)

	var new_hand = []

	for card in house_hand:
		if keep_ranks.has(card.rank):
			new_hand.append(card)
		else:
			new_hand.append(deck.draw_card())

	house_hand = new_hand

	render_hand(house_hand, house_hand_ui)


# --------------------------------------------------
# SHOWDOWN
# --------------------------------------------------
func showdown():
	print("\n--- SHOWDOWN ---")

	var player_result = HandEvaluator.evaluate_hand(player_hand)
	var house_result = HandEvaluator.evaluate_hand(house_hand)

	print("Player: ", player_result.name)
	print("House: ", house_result.name)

	var result = compare_hands(player_result, house_result)

	if result == 1:
		print("Player Wins")
	elif result == -1:
		print("House Wins")
	else:
		print("Tie")


# --------------------------------------------------
# COMPARE HANDS
# --------------------------------------------------
func compare_hands(a: Dictionary, b: Dictionary) -> int:
	if a.rank_value > b.rank_value:
		return 1
	elif a.rank_value < b.rank_value:
		return -1

	for i in range(a.tiebreakers.size()):
		if a.tiebreakers[i] > b.tiebreakers[i]:
			return 1
		elif a.tiebreakers[i] < b.tiebreakers[i]:
			return -1

	return 0


# --------------------------------------------------
# RESET ROUND
# --------------------------------------------------
func reset_round():
	print("\n--- ROUND COMPLETE ---")

	await get_tree().create_timer(2.0).timeout
	start_round()


# --------------------------------------------------
# HOUSE AI
# --------------------------------------------------
func get_keep_ranks(hand: Array) -> Array:
	var rank_counts = {}

	for card in hand:
		rank_counts[card.rank] = rank_counts.get(card.rank, 0) + 1

	var keep = []

	for rank in rank_counts.keys():
		if rank_counts[rank] >= 2:
			keep.append(rank)

	return keep


# --------------------------------------------------
# DEBUG PRINT
# --------------------------------------------------
func print_hand(owner: String, hand: Array):
	var output = owner + " Cards: "

	for card in hand:
		output += str(card.rank) + " of " + str(card.suit) + ", "

	print(output)
