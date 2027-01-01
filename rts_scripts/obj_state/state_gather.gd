extends RefCounted
# meta default

## enums
## const
## public vars
## private vars
## onready vars
# obj_ for node references
## built-in overide methods	
## public methods
static func enter_state(obj_caller: Node) -> void:
	Scripts.DATA_MANAGER.set_data_value(obj_caller, Scripts.OBJDATA.OBJ_STATE, Scripts.STATE_LIST.GATHER)
	var cycle_timer: Timer = Scripts.DATA_MANAGER.get_data_value(obj_caller, Scripts.OBJDATA.OBJ_ACTION_CYCLE_TIMER_TIMER)
	cycle_timer.start(1) # Start counting to gather with state_signal OBJ_ACTION_CYCLE_TIMER_TIMOUT
	obj_caller.gather()

		
static func execute_state(obj_caller: Node, delta: float) -> void:
	var target_resouce: Node = Scripts.DATA_MANAGER.get_data_value(obj_caller, Scripts.OBJDATA.OBJ_TARGET)
	if target_resouce == obj_caller:
		Scripts.STATE_MANAGER.change_state(obj_caller, Scripts.STATE_LIST.IDLE)
	
	const GATHERING_DISTANCE_SQUARED = Scripts.ACTIONS[Scripts.ACTION_IDS.ACTION_GATHER].GATHERING_DISTANCE_SQUARED
	if target_resouce.global_position.distance_to(obj_caller.global_position) > GATHERING_DISTANCE_SQUARED:
		# print("STATE_GATHER:", obj_caller.name, " not close enough to target resource")
		print(target_resouce.global_position.distance_to(obj_caller.global_position))
		Scripts.DATA_MANAGER.set_data_value(
			obj_caller, Scripts.OBJDATA.OBJ_NEW_PATH_GOAL,
			target_resouce.global_position
		)
		
		Scripts.SHARE_STATE_FUNCTIONS.request_new_movement(obj_caller)
		
		Scripts.DATA_MANAGER.set_data_value(
			obj_caller, Scripts.OBJDATA.OBJ_NEXT_STATE,
			Scripts.STATE_LIST.GATHER
		)
		return
	
	
static func exit_state(obj_caller: Node) -> void:
	var cycle_time: Timer = Scripts.DATA_MANAGER.get_data_value(
		obj_caller, Scripts.OBJDATA.OBJ_ACTION_CYCLE_TIMER_TIMER)
	cycle_time.stop() # No more need for cycle timer
	
	
static func execute_signal(obj_caller: Node, signal_int: int) -> void:
	var obj_state: int = Scripts.DATA_MANAGER.get_data_value(
		obj_caller,
		Scripts.OBJDATA.OBJ_STATE)

	match [obj_state, signal_int]:
		[Scripts.STATE_LIST.GATHER,  Scripts.STATE_SIGNALS.OBJ_ACTION_CYCLE_TIMER_TIMEOUT]:
			Scripts.ACTIONS[Scripts.ACTION_IDS.ACTION_GATHER].gather(obj_caller)
		
		[Scripts.STATE_LIST.GATHER,  Scripts.STATE_SIGNALS.RESOURCE_IS_EMPTY]:
			Scripts.STATE_MANAGER.change_state(obj_caller, Scripts.STATE_LIST.IDLE)
				
		[Scripts.STATE_LIST.GATHER,  Scripts.STATE_SIGNALS.REQUEST_TO_MOVE]:
			Scripts.SHARE_STATE_FUNCTIONS.request_new_movement(obj_caller)

## private methods
