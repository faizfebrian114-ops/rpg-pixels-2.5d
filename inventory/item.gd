extends Resource
@export var id: String
@export var title: String
@export var description: String
@export_file("*.png") var icon: String
@export_enum("Weapon","Shield","Armor","Accessory","Consumable","Material","Quest") var category: String
@export_enum("Common","Uncommon","Rare","Epic","Legendary") var rarity: String
@export var limit := 1
@export var buy := 0
@export var sell := 0
@export var slot: String
@export var mods: Dictionary
@export var visual: String
@export var restore: Dictionary
@export var vendor: String
