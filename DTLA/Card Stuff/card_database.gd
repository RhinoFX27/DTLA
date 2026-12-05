const CARDS = { # [Card Name, Effect Tooltip, Sprite Filepath, Effect Code Filepath, Does card aim (0 = No, 1 = Targets Card, 2 = Targets Line)]
	"Playing a Favorite Song" :["Playing a Favorite Song", "Draw two action cards.", "res://Card Stuff/Sprites/Player Card Sprites/Card Art/dtla_draw_two.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/draw_two.gd", 0],
	"Moving Away for College" :["Moving Away for College", "Move a column down or a row over one space.", "res://Card Stuff/Sprites/Player Card Sprites/Card Art/dtla_move_line.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/shift_card.gd", 2],
	"Sharing Stories at a Campfire" :["Sharing Stories at a Campfire", "Add one to a chosen card.", "res://Card Stuff/Sprites/Player Card Sprites/Card Art/dtla_move_line.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/add_number.gd", 1],
	"Sobbing at a Slasher Movie" :["Sobbing at a Slasher Movie", "Subtract one from a chosen card.", "res://Card Stuff/Sprites/Player Card Sprites/Card Art/dtla_subtract_one.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/subtract_number.gd", 1],
	"Napping in a Biology Lecture" :["Napping in a Biology Lecture", "Gain 10 sanity.", "res://Card Stuff/Sprites/Player Card Sprites/Card Art/dtla_heal_ten.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/gain_sanity.gd", 0],
	"Unboxing a Fursuit" :["Unboxing a Fursuit", "Remove a card from a slot.", "res://Card Stuff/Sprites/Player Card Sprites/Card Art/dtla_card_art_placeholder.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/remove_card.gd", 1],
	"Hungover With a Roommate" :["Hungover With a Roommate", "Change the suit of a card to Clubs.", "res://Card Stuff/Sprites/Player Card Sprites/Card Art/dtla_to_clubs.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/to_clubs.gd", 1],
	"Buying a Comic Book" :["Buying a Comic Book", "Change the suit of a card to Diamonds.", "res://Card Stuff/Sprites/Player Card Sprites/Card Art/dtla_to_diamonds.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/to_diamonds.gd", 1],
	"Falling in Love with Your Friend" :["Falling in Love with Your Friend", "Change the suit of a card to Hearts.", "res://Card Stuff/Sprites/Player Card Sprites/Card Art/dtla_to_hearts.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/to_hearts.gd", 1],
	"Punching a Hole in the Wall" :["Punching a Hole in the Wall", "Change the suit of a card to Spades.", "res://Card Stuff/Sprites/Player Card Sprites/Card Art/dtla_to_spades.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/to_spades.gd", 1],
	"Getting the Interview" :["Getting the Interview", "Prevent the damage from the next enemy attack.", "res://Card Stuff/Sprites/Player Card Sprites/Card Art/dtla_remove_card.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/shelter_from_the_storm.gd", 0]
}

const CPUCARDS = { # Rank, Suit, Sprite for Suit, Card Score Value
	"Cards": ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"],
	"Suits": ["Club", "Spade", "Heart", "Diamond"],
	"Sprites": ["res://Card Stuff/Sprites/Card Suit Sprites/dtla_club_card.png", "res://Card Stuff/Sprites/Card Suit Sprites/dtla_spade_card.png", "res://Card Stuff/Sprites/Card Suit Sprites/dtla_heart_card.png", "res://Card Stuff/Sprites/Card Suit Sprites/dtla_diamond_card.png"],
	"Values" : [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 10, 10]
}
