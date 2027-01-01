extends RefCounted
# meta default

## enums
## const
## public vars
## private vars
## onready vars
# obj_ for node references
## built-in overide methods


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	
## public methods
static func request_new_movement(obj_caller: Node):
	var new_path_goal: Vector2 = Scripts.DATA_MANAGER.get_data_value(obj_caller, Scripts.OBJDATA.OBJ_NEW_PATH_GOAL)
	if new_path_goal != Vector2.ZERO: # If a path was specified
		Scripts.STATE_MANAGER.change_state(obj_caller, Scripts.STATE_LIST.MOVE)
		Scripts.ACTIONS[Scripts.ACTION_IDS.ACTION_MOVE].path_new(obj_caller, new_path_goal)
		Scripts.DATA_MANAGER.set_data_value(obj_caller, Scripts.OBJDATA.OBJ_NEW_PATH_GOAL, new_path_goal)

## private methods
