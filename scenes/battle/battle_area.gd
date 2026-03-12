class_name BattleArea
extends Node2D

@export var battle_height: int = 7
@export var battle_width: int = 17

@export_category("Terrain Coordinates")
@export var dungeon_base: Array[Vector2i] 
@export var forest_base: Array[Vector2i]
@export var plains_base: Array[Vector2i]
@export var mountain_base: Array[Vector2i]
@export var city_base: Array[Vector2i]
@export var swamp_base: Array[Vector2i]
@export var desert_base: Array[Vector2i]
@export var river_base: Array[Vector2i]

enum TerrainType {DUNGEON, FOREST, PLAINS, MOUNTAIN, SWAMP, DESERT, RIVER, CITY}
@export var battle_terrain : TerrainType = TerrainType.FOREST

@onready var background: TileMapLayer = $Background
@onready var decorations: TileMapLayer = $Decorations
@onready var highlight: TileMapLayer = $Highlight

var terrain_mapping: Dictionary

## Notes for future use
# X Offset between columns is 3/4 of width of hex.
# Y Offset between columns is 1/2 of height of hex.


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	InitializeTextureMapping()
	GenerateBattlemap()
	
func InitializeTextureMapping() -> void:
	terrain_mapping[TerrainType.DUNGEON] = dungeon_base
	terrain_mapping[TerrainType.FOREST] = forest_base
	terrain_mapping[TerrainType.PLAINS] = plains_base
	terrain_mapping[TerrainType.MOUNTAIN] = mountain_base
	terrain_mapping[TerrainType.SWAMP] = swamp_base
	terrain_mapping[TerrainType.DESERT] = desert_base
	terrain_mapping[TerrainType.RIVER] = river_base
	terrain_mapping[TerrainType.CITY] = city_base

func GenerateBattlemap() -> void:
	for x in range(battle_width):
		for y in range(battle_height):
			var terrain_coord = terrain_mapping[battle_terrain][randi_range(0,len(terrain_mapping[battle_terrain]) - 1 )]
			if (y == battle_height):
				terrain_coord = Vector2i(0,3)
			print("Setting cell", Vector2i(x,y)," to terrain ", terrain_coord)
			background.set_cell(Vector2i(x,y), 0, terrain_coord)
