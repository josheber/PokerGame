class_name Card
extends Control

signal card_pressed(card)

@onready var label: Label = $Label
@onready var bg = $Panel

enum Suit { HEARTS, DIAMONDS, CLUBS, SPADES }

var suit: Suit
var rank: int

var is_selected := false


# --------------------------------------------------
# INIT VISUAL
# --------------------------------------------------
func _ready():
	custom_minimum_size = Vector2(100, 140)
	label.text = get_card_name()

	setup_visual()


# --------------------------------------------------
# BASIC VISUAL STYLE
# --------------------------------------------------
func setup_visual():
	
	if bg:
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.95, 0.95, 0.95)

		style.corner_radius_top_left = 8
		style.corner_radius_top_right = 8
		style.corner_radius_bottom_left = 8
		style.corner_radius_bottom_right = 8

		bg.add_theme_stylebox_override("panel", style)

	# text styling
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color(0, 0, 0))


# --------------------------------------------------
# CARD NAME
# --------------------------------------------------
func get_card_name() -> String:
	var rank_names = {
		11: "J",
		12: "Q",
		13: "K",
		14: "A"
	}

	var r = rank_names.get(rank, str(rank))
	return "%s\n%s" % [r, Suit.keys()[suit]]


# --------------------------------------------------
# INPUT
# --------------------------------------------------
func _gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		print("Card clicked!")
		card_pressed.emit(self)


# --------------------------------------------------
# SELECTION VISUAL (SAFE FOR HBOXCONTAINER)
# --------------------------------------------------
func set_selected(value: bool):
	is_selected = value

	if is_selected:
		modulate = Color(1, 0.85, 0.85)  # light highlight
	else:
		modulate = Color(1, 1, 1)
