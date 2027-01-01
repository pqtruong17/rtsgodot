extends CharacterBody2D
# meta default

@onready var anim_tree: AnimationTree = $AnimationTree
@onready var state_machine: AnimationNodeStateMachinePlayback = anim_tree["parameters/playback"]
## enums
## const
# Aliases
static var OBJ_PREFAB_DATA: Dictionary = Scripts.DATABASE.DATABASE_UNITS[Scripts.PREFAB_LIST.UNIT_WOKER]
## public vars
var obj_data: Dictionary = {}
## private vars
## onready vars
## built-in overide methods
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_start_up()
	add_to_group("units")
	
func _physics_process(delta) -> void:
	Scripts.STATE_MANAGER.execute_state(self, delta)

func idle():
	Scripts.DATA_MANAGER.set_data_value(self, Scripts.OBJDATA.OBJ_STATE, Scripts.STATE_LIST.IDLE)
	var iposition: Vector2 = Scripts.DATA_MANAGER.get_data_value(self, Scripts.OBJDATA.OBJ_NEW_PATH_GOAL)
	var layer = Scripts.DATABASE.DATABASE_UNITS[Scripts.PREFAB_LIST.UNIT_WOKER][Scripts.OBJDATA.TILEMAPLAYERS]
	var mouse_cell: Vector2i = Scripts.TILE_MANAGER.get_tile_location(layer, iposition)
	layer.register_object(mouse_cell, self)
	anim_tree["parameters/playback"].travel("idle")
	
func move():
	var mposition: Vector2 = Scripts.DATA_MANAGER.get_data_value(self, Scripts.OBJDATA.OBJ_NEW_PATH_GOAL)
	anim_tree["parameters/move/blend_position"] = (mposition - position).x
	anim_tree["parameters/idle/blend_position"] = (mposition - position).x
	anim_tree["parameters/playback"].travel("move")
	
func gather():
	Scripts.DATA_MANAGER.set_data_value(self, Scripts.OBJDATA.OBJ_STATE, Scripts.STATE_LIST.GATHER)
	var mposition: Vector2 = Scripts.DATA_MANAGER.get_data_value(self, Scripts.OBJDATA.OBJ_NEW_PATH_GOAL)
	var layer = Scripts.DATABASE.DATABASE_UNITS[Scripts.PREFAB_LIST.UNIT_WOKER][Scripts.OBJDATA.TILEMAPLAYERS]
	var mouse_cell: Vector2i = Scripts.TILE_MANAGER.get_tile_location(layer, mposition)
	layer.register_object(mouse_cell, self)
	anim_tree["parameters/chop/blend_position"] = (mposition - position).x
	anim_tree["parameters/playback"].travel("chop")
	
## private methods
func _start_up() -> void:
	Scripts.ACTION_MANAGER.initialize_action(self)
	Scripts.PREFAB_INITIALIZER.initialize_prefab_on_object(self, OBJ_PREFAB_DATA)
