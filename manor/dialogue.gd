class_name Dialogue

const CUTSCENES := {
	"INTRO": [
		"Maid: Robin, you're finally here...",
		"Robin: Where is the vault?",
		"Maid: On this very floor.",
		"Robin: Could you give me the key?",
		"Maid: Yes, however, it's locked inside this box that requires a coin to be inserted.",
		"Maid: The guards are quite drunk and on duty. It is the King's birthday after all...",
		"Maid: You should have no trouble finding a coin lying around. Find and bring me a coin so I can unlock this box.",
		"Maid: One more thing...",
		"Maid: The lever to unlock the vault gate is hidden behind some crates on this floor.",
		"Maid: Push the crates out of the way and flip the lever.",
		"Robin: Are they heavy or loud?",
		"Maid: I believe they are empty. They are only used as a physical barrier to hide the switch, or at least that's what I'm told.",
		"Maid: Please, be safe.",
	],
	"WIN": [
		"Robin: I've emptied the vault.",
		"Maid: Hurry on, I've received word that the guards are to do their hourly inspection of the vault very soon.",
		"Maid: Go and bring fortune to your community. When I am relieved of my duties I will seek you."
	],
	"FAIL": [
		"Guard: HALT! Who goes there?",
		"Robin: The King has requested that I perform the hourly vault inspection.",
		"Guard: Listen to this fool... he claims to be on the King's duty, but somehow fails to remember that the King has specifically instructed myself and the others on this floor to be the ONLY ones performing inspection...",
		"Guard: Scoundrels like you belong six feet below the dirt... alive.",
	],
}

const MAID_NEED_COIN := "Bring me a gold coin for the box."
const MAID_GIVE_KEY := "Perfect. They're so drunk they don't realize they've been robbed. Here's the key..."
const MAID_HAS_KEY := "Quietly, now. Use this on the vault."
const SAFE_LOCKED := "Locked... get the key from the Maid."
const SWITCH_USED := "Vault gate unlocked!"
