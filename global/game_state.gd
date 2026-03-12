extends Node

signal run_created

var run : RunStats


func start_new_run() -> RunStats:
	run = RunStats.new()
	run_created.emit()
	return run
