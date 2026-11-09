const BATTLE_CHARMS = { # name, sprite file path, effect file path, tooltip
	"Odd Beats Even" : ["Odd Beats Even", "res://Keychains/Sprites/Odds_Charm.png", "res://Keychains/Scripts/odds_beat_evens.gd", true, "Odd ranks grant +1 damage. Even ranks inflict -1 damage."],
	"Even Beats Odd" :["Even Beats Odd" ,"res://Keychains/Sprites/Evens_Charm.png","res://Keychains/Scripts/even_beats_odd.gd",true, "Even ranks grant +1 damage. Odd ranks inflict -1 damage."],
	"Double Edge Sword" :["Double Edge Sword","res://Keychains/Sprites/Double_Edge_Charm.png","res://Keychains/Scripts/double_edge_sword.gd",true, "Blackjacks grant extra damage, but you lose sanity when triggered."],
	"Royalty Edged" :["Royalty Edged","res://Keychains/Sprites/Royals_Charm.png","res://Keychains/Scripts/royalty_edged.gd",true, "Face cards (J, Q, K) grant +3 damage to your scoring hand."],
	"Lowbrow": ["Lowbrow", "res://Keychains/Sprites/Lowbrow_Charm.png", "res://Keychains/Scripts/lowbrow_charm.gd", true, "Low cards (2, 3, 4) grant +1 damage."],
	"Average Joe": ["Average Joe", "res://Keychains/Sprites/Average_Joe_Charm.png", "res://Keychains/Scripts/average_joe_charm.gd", true, "Middle cards (5, 6, 7) grant +1 damage."],
	"High Horse": ["High Horse", "res://Keychains/Sprites/High_Horse_Charm.png", "res://Keychains/Scripts/high_horse_charm.gd", true, "High cards (8, 9, 10) grant +1 damage."],
	"Four Chambered Heart": ["Four Chambered Heart", "res://Keychains/Sprites/Four_Chamber_Heart_Charm.png", "res://Keychains/Scripts/four_chamber_heart_charm.gd", true, "The Four of Hearts restores some sanity when scored in a hand."],
	"Bandage": ["Bandage", "res://Keychains/Sprites/Bandage_Charm.png", "res://Keychains/Scripts/bandage_charm.gd", false, "Recover some sanity when entering combat, and block a minor amount of sanity loss. Can't reduce loss below 1."],
	"Deflection": ["Deflection", "res://Keychains/Sprites/Deflect_Charm.png", "res://Keychains/Scripts/deflect_charm.gd", false, "Block a major amount of sanity loss. Can't reduce loss below 1."],
	"First Knock": ["First Knock", "res://Keychains/Sprites/First_Knock_Charm.png", "res://Keychains/Scripts/first_knock_charm.gd", false, "Deal damage to the enemy immediately when first entering combat."],
	"Club Heal": ["Club Heal", "res://Keychains/Sprites/Club_Heal_Charm.png", "res://Keychains/Scripts/club_heal_charm.gd", true, "Restore 1 sanity for every club card scored."],
	"Diamond Heal": ["Club Heal", "res://Keychains/Sprites/Diamond_Heal_Charm.png", "res://Keychains/Scripts/diamond_heal_charm.gd", true, "Restore 1 sanity for every diamond card scored."],
	"Heart Heal": ["Club Heal", "res://Keychains/Sprites/Heart_Heal_Charm.png", "res://Keychains/Scripts/heart_heal_charm.gd", true, "Restore 1 sanity for every heart card scored."],
	"Spade Heal": ["Club Heal", "res://Keychains/Sprites/Spade_Heal_Charm.png", "res://Keychains/Scripts/spade_heal_charm.gd", true, "Restore 1 sanity for every spade card scored."],

}
