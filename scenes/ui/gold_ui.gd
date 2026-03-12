class_name GoldUI
extends HBoxContainer

@onready var label: Label = $Label

func _ready() -> void:
	label.text = "0"
	if not GameState.run_created.is_connected(listen_for_run_start):
		GameState.run_created.connect(listen_for_run_start)
	
func listen_for_run_start() -> void:
	listen_for_gold_updates()

func listen_for_gold_updates() -> void:
	if not GameState.run.gold_changed.is_connected(_update_gold):
		GameState.run.gold_changed.connect(_update_gold)
		_update_gold()


func _update_gold() -> void:
	label.text = str(GameState.run.gold)
