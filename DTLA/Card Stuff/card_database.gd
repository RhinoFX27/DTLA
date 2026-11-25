const CARDS = { # [Card Name, Effect Tooltip, Sprite Filepath, Effect Code Filepath, Does card aim (0 = No, 1 = Targets Card, 2 = Targets Line)]
	"Yard Sale" :["Yard Sale", "Draw two action cards.", "res://Card Stuff/Sprites/Player Card Sprites/draw_two_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/draw_two.gd", 0],
	"Moving Van" :["Moving Van", "Move a column down or a row over one space.", "res://Card Stuff/Sprites/Player Card Sprites/shift_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/shift_card.gd", 2],
	"Upper" :["Upper", "Add one to a chosen card.", "res://Card Stuff/Sprites/Player Card Sprites/add_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/add_number.gd", 1],
	"Downer" :["Downer", "Subtract one from a chosen card.", "res://Card Stuff/Sprites/Player Card Sprites/subtract_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/subtract_number.gd", 1],
	"Nap" :["Nap", "Gain 10 sanity.", "res://Card Stuff/Sprites/Player Card Sprites/shift_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/gain_sanity.gd", 0],
	"Forget" :["Forget", "Remove a card from a slot.", "res://Card Stuff/Sprites/Player Card Sprites/card_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/remove_card.gd", 1],
	"In The Clubs" :["In The Clubs", "Change the suit of a card to Clubs.", "res://Card Stuff/Sprites/Player Card Sprites/card_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/to_clubs.gd", 1],
	"Diamonds Are Forever" :["Diamonds Are Forever", "Change the suit of a card to Diamonds.", "res://Card Stuff/Sprites/Player Card Sprites/card_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/to_diamonds.gd", 1],
	"Heart Eyes" :["Heart Eyes", "Change the suit of a card to Hearts.", "res://Card Stuff/Sprites/Player Card Sprites/card_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/to_hearts.gd", 1],
	"Gone Digging" :["Gone Digging", "Change the suit of a card to Spades.", "res://Card Stuff/Sprites/Player Card Sprites/card_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/to_spades.gd", 1],
	"Shelter From The Storm" :["Shelter From The Storm", "Prevent the damage from the next enemy attack.", "res://Card Stuff/Sprites/Player Card Sprites/card_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/shelter_from_the_storm.gd", 0]
}

const CPUCARDS = { # Rank, Suit, Sprite for Suit, Card Score Value
	"Cards": ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"],
	"Suits": ["Club", "Spade", "Heart", "Diamond"],
	"Sprites": ["res://Card Stuff/Sprites/Card Suit Sprites/dtla_club_card.png", "res://Card Stuff/Sprites/Card Suit Sprites/dtla_spade_card.png", "res://Card Stuff/Sprites/Card Suit Sprites/dtla_heart_card.png", "res://Card Stuff/Sprites/Card Suit Sprites/dtla_diamond_card.png"],
	"Values" : [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 10, 10]
}
