class_name Run
extends Node

const BATTLE_SCENE = preload("res://scenes/battle/battle.tscn")
const BATTLE_REWARDS_SCENE = preload("res://scenes/battle_rewards/battle_rewards.tscn")
const CAMPFIRE_SCENE = preload("res://scenes/camp/campfire.tscn")
const SHOP_SCENE = preload("res://scenes/shop/shop.tscn")
const TREASURE_ROOM_SCENE = preload("res://scenes/treasure_room/treasure_room.tscn")
const MAP_SCENE = preload("res://scenes/map/map.tscn")

@export var run_startup: RunStartup

@onready var current_view: Node = $CurrentView
@onready var map_button: Button = %MapButton
@onready var battle_button: Button = %BattleButton
@onready var rewards_button: Button = %RewardsButton
@onready var shop_button: Button = %ShopButton
@onready var treasure_button: Button = %TreasureButton
@onready var campfire_button: Button = %CampfireButton
@onready var run_character: TextureRect = %RunCharacter
@onready var deck_button: CardPileOpener = %DeckButton
@onready var deck_view: CardPileView = %DeckView
@onready var gold_ui: GoldUI = %GoldUI

var character: Stats_Player

func _ready() -> void:
	if not run_startup:
		return

	add_console_commands()
	
	match run_startup.type:
		RunStartup.Type.NEW_RUN:
			character = run_startup.picked_character.create_instance()
			GameState.start_new_run()
			run_character.texture = character.portrait
			_start_run()
		RunStartup.Type.CONTINUED_RUN:
			print ("TODO: load previous run")


func _start_run() -> void:
	
	GameState.run.set_player_stats(character)
	_setup_event_connections()
	_setup_top_bar()
	print("TODO: procedurally generate map")


func _change_view(scene: PackedScene) -> Node:
	if current_view.get_child_count() > 0:
		current_view.get_child(0).queue_free()
	
	get_tree().paused = false
	var new_view := scene.instantiate()
	current_view.add_child(new_view)
	
	return new_view


func _setup_event_connections() -> void:
	Events.battle_won.connect(_on_battle_won)
	Events.battle_reward_exited.connect(_change_view.bind(MAP_SCENE))
	Events.campfire_exited.connect(_change_view.bind(MAP_SCENE))
	Events.map_exited.connect(_on_map_exited)
	Events.shop_exited.connect(_change_view.bind(MAP_SCENE))
	Events.treasure_room_exited.connect(_change_view.bind(MAP_SCENE))
	
	battle_button.pressed.connect(_change_view.bind(BATTLE_SCENE))
	campfire_button.pressed.connect(_change_view.bind(CAMPFIRE_SCENE))
	map_button.pressed.connect(_change_view.bind(MAP_SCENE))
	rewards_button.pressed.connect(_change_view.bind(BATTLE_REWARDS_SCENE))
	shop_button.pressed.connect(_change_view.bind(SHOP_SCENE))
	treasure_button.pressed.connect(_on_treasure_room_entered)


func _setup_top_bar() -> void:
	deck_button.card_pile = character.deck
	deck_view.card_pile = character.deck
	deck_button.pressed.connect(deck_view.show_current_view.bind("Deck"))


func _on_map_exited() -> void:
	print ("TODO: From the map, change view based on room type")


func _on_battle_won() -> void:
	var reward_scene := _change_view(BATTLE_REWARDS_SCENE) as BattleReward
	reward_scene.reward_gui.character_stats = character
	
	# TEMP TESTING CODE
	reward_scene.reward_gui.add_gold_reward(77)
	reward_scene.reward_gui.add_card_reward()


func _on_treasure_room_entered() -> void:
	var treasure_scene := _change_view(TREASURE_ROOM_SCENE) as TreasureUI
	treasure_scene.reward_gui.character_stats = character
	
	#TEMP TESTING CODE
	treasure_scene.reward_gui.add_gold_reward(28)
	treasure_scene.reward_gui.add_card_reward()

func _on_campfire_room_entered() -> void:
	var campfire_scene := _change_view(CAMPFIRE_SCENE) as CampfireUI
	campfire_scene.character_stats = character
	
func _on_battle_room_entered() -> void:
	var battle_scene := _change_view(BATTLE_SCENE) as Battle
	battle_scene.char_stats = GameState.run.player_stats.create_instance()
	battle_scene.player.set_stats(battle_scene.char_stats)
	battle_scene.start_battle()	

func _on_shop_room_entered() -> void:
	_change_view(SHOP_SCENE)
	
func _set_player_max_health(new_max: String) -> void:
	GameState.run.player_stats.set_max_health(new_max.to_int())
	Console.print_line("Players maximum health is now %s." % new_max)

func _full_heal_player() -> void:
	GameState.run.player_stats.health = GameState.run.player_stats.max_health
	Console.print_line("Player set to maximum health")

func _add_gold(value: String) -> void:
	GameState.run.gold += value.to_int()
	Console.print_line("Added %s gold." % value)

func add_console_commands() -> void:
	Console.add_command("enter_treasure_room", _on_treasure_room_entered)
	Console.add_command("enter_campfire_room", _on_campfire_room_entered)
	Console.add_command("enter_battle_room", _on_battle_room_entered)
	Console.add_command("battle", _on_battle_room_entered)
	Console.add_command("enter_shop_room", _on_shop_room_entered)
	
	Console.add_command("set_player_max_health", _set_player_max_health, ["maximum_health"], 1, "Set the players maximum health")
	Console.add_command("full_heal", _full_heal_player, [], 0, "Set the players current health to their maximum")
	Console.add_command("add_gold", _add_gold, ["gold"], 1, "Give the player the amount of gold passed as an argument")
