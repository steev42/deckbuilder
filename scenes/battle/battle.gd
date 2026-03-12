class_name Battle
extends Node2D

@export var char_stats: Stats_Player
@export var music : AudioStream

@onready var battle_ui: BattleUI = $BattleUI
@onready var player_handler: PlayerHandler = $PlayerHandler
@onready var player: Combatant_Player = $BattleArea/CombatantPlayer
@onready var enemy_handler: EnemyHandler = $EnemyHandler
@onready var mana_ui: ManaUI = $BattleUI/ManaUI
@onready var hand: Hand = $BattleUI/Hand

func _ready() -> void:
	#normally, we would do this on a 'Run' level so we keep our health,
	#gold and deck between battles
	#var new_stats: Stats_Player = char_stats.create_instance()
	#battle_ui.char_stats = new_stats
	
	#Player is null here...what WAS this supposed to be?
	#player.stats = new_stats  # THIS WILL BE REMOVED
	
	enemy_handler.child_order_changed.connect(_on_enemies_child_order_changed)
	Events.enemy_turn_ended.connect(_on_enemy_turn_ended)

	Events.player_turn_ended.connect(player_handler.end_turn)
	Events.player_hand_discarded.connect(enemy_handler.start_turn)
	Events.player_died.connect(_on_player_died)
	
	#start_battle(new_stats)
	#battle_ui.initialize_card_pile_ui()

func start_battle() -> void:
	get_tree().paused = false
	MusicPlayer.play(music, true)
	enemy_handler.reset_enemy_actions()
	
	player.set_stats(GameState.run.player_stats.create_instance())
	# TODO Each character is going to have their own status UI?
	battle_ui.char_stats = player.stats
	
	battle_ui.initialize_card_pile_ui()
	player_handler.start_battle(player.stats)


func _on_enemy_turn_ended() -> void:
	player_handler.start_turn()
	enemy_handler.reset_enemy_actions()


func _on_enemies_child_order_changed() -> void:
	if enemy_handler.get_child_count() == 0:
		Events.battle_over_screen_requested.emit("Victorious!", BattleOverPanel.Type.WIN)


func _on_player_died() -> void:
	Events.battle_over_screen_requested.emit("Game Over", BattleOverPanel.Type.LOSE)
