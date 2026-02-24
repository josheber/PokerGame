class_name Card
extends Control

@onready var label: Label = $Label

enum Suit { HEARTS, DIAMONDS, CLUBS, SPADES }

var suit: Suit
var rank: int

func _ready():
	label.text = get_card_name()

func get_card_name() -> String:
	var rank_names = {
		11: "J",
		12: "Q",
		13: "K",
		14: "A"
	}

	var r = rank_names.get(rank, str(rank))
	return "%s\n%s" % [r, Suit.keys()[suit]]
