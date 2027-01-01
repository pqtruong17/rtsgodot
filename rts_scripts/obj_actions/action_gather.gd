extends RefCounted
# meta default

## enums
## const
const GATHERING_DISTANCE_SQUARED = 128
## public vars
## private vars
## onready vars
# obj_ for node referencesGATHERING_DISTANCE_SQUARED
## built-in overide methods
## public methods
static func initialize_action(obj_caller: Node) -> void:
	Scripts.DATA_MANAGER.set_data_value(obj_caller, 
		Scripts.OBJDATA.OBJ_TARGET, obj_caller)
		
	#Scripts.DATA_MANAGER.set_data_value(obj_caller,Scripts.OBJDATA.RE)
	
	
static func gather(obj_caller: Node) -> void:
	var target_resource: Object = Scripts.DATA_MANAGER.get_data_value(
		obj_caller,
		Scripts.OBJDATA.OBJ_TARGET
	)

	var worker_gather_amount: float = (
		Scripts.DATA_MANAGER.get_data_value(
			obj_caller,
			Scripts.OBJDATA.GATHERING_AMOUNT_PER_CYCLE
		) as Dictionary
	)[Scripts.OBJDATA.RESOURCE_WOOD]

	var resource_current_amount: float = Scripts.DATA_MANAGER.get_data_value(
		target_resource,
		Scripts.OBJDATA.GATHERED_AMOUNT
	)
	
	var worker_current_gather_amount: float = Scripts.DATA_MANAGER.get_data_value(
		obj_caller,Scripts.OBJDATA.GATHERED_AMOUNT)
	
	var worker_max_gather_amount: float = Scripts.DATA_MANAGER.get_data_value(
		obj_caller, Scripts.OBJDATA.RESOURCE_CARRY_MAX)
	
	
	var woker_remaing_capacity: float = worker_max_gather_amount - worker_current_gather_amount

	var gathered_resource: float = min(
		worker_gather_amount,
		resource_current_amount,
	)
 
	var new_resource_amount_after_gather: float = max(
		resource_current_amount - gathered_resource,
		0.0
	)

	if gathered_resource > 0.0:
		print("ACTION_GATHER:", obj_caller.name,
			" Gathered:", gathered_resource,
			" The resouce now has:", new_resource_amount_after_gather,
			" Woker remaining capacity:", woker_remaing_capacity,
		)
		# Deduct resource from target.
		Scripts.DATA_MANAGER.set_data_value(
			target_resource,
			Scripts.OBJDATA.GATHERED_AMOUNT,
			new_resource_amount_after_gather
		)

		# Add gathered resource to the caller's carried resources.
		var current_carried_amount: float = Scripts.DATA_MANAGER.get_data_value(
			obj_caller,
			Scripts.OBJDATA.GATHERED_AMOUNT
		)

		Scripts.DATA_MANAGER.set_data_value(
			obj_caller,
			Scripts.OBJDATA.GATHERED_AMOUNT,
			current_carried_amount + worker_gather_amount
		)
		

	if new_resource_amount_after_gather == 0:
		# print("No resource is avaliable")
		# No resource is available.
		Scripts.STATE_MANAGER.execute_signal(
			target_resource,
			Scripts.STATE_SIGNALS.RESOURCE_IS_EMPTY
			)
			
		Scripts.STATE_MANAGER.change_state(
			obj_caller, Scripts.STATE_LIST.IDLE
			)
			
		var tree_cell = Scripts.DATA_MANAGER.get_data_value(target_resource, Scripts.OBJDATA.TILE_POSIITONS)
		
		# Clear tree in dictionary
		var coordinates =  Scripts.DATABASE.DATABASE_RESOURCES[Scripts.PREFAB_LIST.RESOURCE_TREE][Scripts.OBJDATA.TILE_POSIITONS]
		Scripts.TILE_MANAGER.unregister_object(tree_cell, obj_caller, coordinates)
		
		# Erase tree on map
		var tilemaplayer =  Scripts.DATABASE.DATABASE_RESOURCES[Scripts.PREFAB_LIST.RESOURCE_TREE][Scripts.OBJDATA.TILEMAPLAYERS]
		tilemaplayer.erase_cell(tree_cell)
		
		# The target resource is now free and null
		Scripts.STATE_MANAGER.execute_signal(
			obj_caller,
			Scripts.STATE_SIGNALS.RESOURCE_IS_EMPTY
		)
		Scripts.DATA_MANAGER.set_data_value(obj_caller, Scripts.OBJDATA.OBJ_TARGET, obj_caller)
		
		# For now stay at idle position
		Scripts.STATE_MANAGER.change_state(obj_caller, Scripts.STATE_LIST.IDLE)
		
		# Set the worker target resource to NULL
		Scripts.DATA_MANAGER.set_data_value(obj_caller,
			Scripts.OBJDATA.RESOURCE_GATHERED_OBJECT,
			obj_caller
		)
		# print(coordinates)
	
	if worker_current_gather_amount >= worker_max_gather_amount:
		print("ACTION_GATHER:", obj_caller.name, " is full!")
		Scripts.STATE_MANAGER.change_state(obj_caller, Scripts.STATE_LIST.STOCK)

## private methods
