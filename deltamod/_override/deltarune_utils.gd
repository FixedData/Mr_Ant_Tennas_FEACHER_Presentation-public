extends Node
class_name DeltaUtils

static var is_story_mode: bool = false

## Use over noahstasts because noah made the rank names constants instead of vars.
static func get_rank_from_grade(_grade: float) -> String:
	var accuracies = [
		[_grade >= NoahStats.GOLD_RANK_REQ, DeltaConstants.DELTA_EXCELLENT_RANK_NAME],
		[_grade >= NoahStats.PERFECT_RANK_REQ, DeltaConstants.DELTA_PERFECT_RANK_NAME],
		[_grade >= NoahStats.EXCELLENT_RANK_REQ, DeltaConstants.DELTA_EXCELLENT_RANK_NAME],
		[_grade >= NoahStats.GREAT_RANK_REQ, DeltaConstants.DELTA_GREAT_RANK_NAME],
		[_grade >= NoahStats.GOOD_RANK_REQ, DeltaConstants.DELTA_GOOD_RANK_NAME],
		[_grade >= NoahStats.LOSS_RANK_REQ, DeltaConstants.DELTA_LOSS_RANK_NAME],
	]
	
	for condition in accuracies: if condition[0]: return condition[1]
	return "?"

static func get_main_menu_scene() -> StringName:
	if DeltaruneSave.get_flag("unlocked_berdly"):
		return DeltaConstants.MAIN_MENU_SCENE
	else:
		return DeltaConstants.TENNA_TITLE_SCENE

static func swap_root_and_free(node: Node):
	var tree = node.get_tree()
	var scene = tree.current_scene
	
	node.reparent(node.get_tree().root)
	
	tree.current_scene = node
	
	scene.queue_free()

static func swap_root(node: Node) -> Node:
	var tree = node.get_tree()
	var scene = tree.current_scene
	
	node.reparent(node.get_tree().root)
	
	tree.current_scene = node
	
	return scene


#static func save_file_to_desktop():
	#var desktop = OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP).path_join("bootleg.html")
	#var file = FileAccess.open(desktop, FileAccess.WRITE)
	
	#var content = FileAccess.get_file_as_string("res://deltamod/bootleg.xml")
	#file.store_string(content)
	#file.close()
