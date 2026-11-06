const CARDS = { # Card Name, Effect Tooltip, Sprite Filepath, Effect Code Filepath, Does card aim (0 = No, 1 = Targets Card, 2 = Targets Line
	"Draw 2" :["Draw 2", "Look at the top two cards of the deck and place one down and the other on the bottom of the deck.", "res://Card Stuff/Sprites/Player Card Sprites/draw_two_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/draw_two.gd", 0],
	"Shift Card" :["Shift Card", "Move a column down or a row over one space.", "res://Card Stuff/Sprites/Player Card Sprites/shift_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/shift_card.gd", 2],
	"Add Number" :["Add Number", "Add one to a chosen card.", "res://Card Stuff/Sprites/Player Card Sprites/add_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/add_number.gd", 1],
	"Subtract Number" :["Subtract Number", "Subtract one from a chosen card.", "res://Card Stuff/Sprites/Player Card Sprites/subtract_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/subtract_number.gd", 1],
	"Gain Sanity" :["Gain Sanity", "Gain 10 sanity.", "res://Card Stuff/Sprites/Player Card Sprites/shift_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/gain_sanity.gd", 0],
	"Remove Card" :["Remove Card", "Remove a card from a slot.", "res://Card Stuff/Sprites/Player Card Sprites/card_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/remove_card.gd", 1]
}

const CPUCARDS = { # Rank, Suit, Sprite for Suit, Card Score Value
	"Cards": ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"],
	"Suits": ["Club", "Spade", "Heart", "Diamond"],
	"Sprites": ["res://Card Stuff/Sprites/Card Suit Sprites/dtla_club_card.png", "res://Card Stuff/Sprites/Card Suit Sprites/dtla_spade_card.png", "res://Card Stuff/Sprites/Card Suit Sprites/dtla_heart_card.png", "res://Card Stuff/Sprites/Card Suit Sprites/dtla_diamond_card.png"],
	"Values" : [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 10, 10]
}
