extends Node2D

@onready var deck = $Deck

func _ready():
    randomize()

    var hand: Array = []

    for i in range(5):
        var card = deck.draw_card()
        if card:
            add_child(card)
            card.position = Vector2(150 + i * 140, 300)
            hand.append(card)

    print(HandEvaluator.evaluate_hand(hand))
