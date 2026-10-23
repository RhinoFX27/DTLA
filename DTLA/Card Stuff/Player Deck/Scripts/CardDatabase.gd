<<<<<<< Updated upstream
const CARDS = { # Card Name, Effect Tooltip, Sprite Filepath, Effect Code Filepath
	"Draw 2" :["Draw 2", "Look at the top two cards of the deck and place one down and the other on the bottom of the deck.", "res://Card Stuff/Sprites/draw_two_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/DrawTwo.gd"],
	"Shift Card" :["Shift Card", "Move a column down or a row over one space.", "res://Card Stuff/Sprites/shift_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/ShiftCard.gd"],
	"Add Number" :["Add Number", "Add one to a chosen card.", "res://Card Stuff/Sprites/add_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/AddNumber.gd"],
	"Subtract Number" :["Subtract Number", "Subtract one from a chosen card.", "res://Card Stuff/Sprites/subtract_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/SubtractNumber.gd"],
	"Multiply Number" :["Multiply Number", "Multiply a chosen card by two.", "res://Card Stuff/Sprites/multiply_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/MultiplyNumber.gd"]
=======
const CARDS = { # Card Name, Effect Tooltip, Sprite Filepath, Effect Code Filepath, Does card aim
	"Draw 2" :["Draw 2", "Look at the top two cards of the deck and place one down and the other on the bottom of the deck.", "res://Card Stuff/Sprites/draw_two_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/DrawTwo.gd", false],
	"Shift Card" :["Shift Card", "Move a column down or a row over one space.", "res://Card Stuff/Sprites/shift_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/ShiftCard.gd", false],
	"Add Number" :["Add Number", "Add one to a chosen card.", "res://Card Stuff/Sprites/add_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/AddNumber.gd", true],
	"Subtract Number" :["Subtract Number", "Subtract one from a chosen card.", "res://Card Stuff/Sprites/subtract_placeholder_dtla.png", "res://Card Stuff/Player Deck/Scripts/CardEffects/SubtractNumber.gd", true]
}

const CPUCARDS = { # Rank, Suit, Sprite for Suit, Card Score Value
	"Cards": ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "Jack", "Queen", "King"],
	"Suits": ["Club", "Spade", "Heart", "Diamond"],
	"Sprites": ["res://Card Stuff/Sprites/dtla_club_card.png", "res://Card Stuff/Sprites/dtla_spade_card.png", "res://Card Stuff/Sprites/dtla_heart_card.png", "res://Card Stuff/Sprites/dtla_diamond_card.png"],
	"Values" : [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 10, 10]
>>>>>>> Stashed changes
}
