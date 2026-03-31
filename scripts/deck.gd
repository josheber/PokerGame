class_name Deck
extends Node

const CardScene = preload("res://scenes/Card.tscn")

var cards: Array = []

func _ready():
	build_deck()
	shuffle()

func build_deck():
	cards.clear()
	for suit in Card.Suit.values():
		for rank in range(2, 15):
			var card = CardScene.instantiate()
			card.suit = suit
			card.rank = rank
			cards.append(card)

func shuffle():
	cards.shuffle()

func draw_card():
	if cards.is_empty():
		return null
	return cards.pop_back()
