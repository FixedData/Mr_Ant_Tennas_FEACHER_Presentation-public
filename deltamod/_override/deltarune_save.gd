extends Node
class_name DeltaruneSave

const LOAD_PATH: String = "user://tenna_mod_save.cfg"

static var instance: ConfigFile

#region helpers

static var unlocked_berdly: bool :
	set(v):
		set_flag("unlocked_berdly", v)
	get():
		return get_flag("unlocked_berdly", false)
		
static var unlocked_weirdly: bool :
	set(v):
		set_flag("unlocked_weirdly", v)
	get():
		return get_flag("unlocked_weirdly", false)

static var beat_berdly: bool :
	set(v):
		set_flag("beat_berdly", v)
	get():
		return get_flag("beat_berdly", false)
		
static var beat_weirdly: bool :
	set(v):
		set_flag("beat_weirdly", v)
	get():
		return get_flag("beat_weirdly", false)
		
static var beat_lake: bool :
	set(v):
		set_flag("beat_lake", v)
	get():
		return get_flag("beat_lake", false)
#endregion

static func get_flag(flag: String, def = null) -> Variant:
	if not instance:
		load_save()
	return instance.get_value("", flag, def)

static func set_flag(flag: String, value: Variant, flush_too: bool = true) -> void:
	instance.set_value("", flag, value)
	if flush_too:
		flush()
	
static func load_save() -> void:
	instance = ConfigFile.new()
	
	if instance.load(LOAD_PATH) != OK:
		instance.save(LOAD_PATH)
	

static func flush() -> void:
	instance.save(LOAD_PATH)


static func unlock_all_flags() -> void:
	set_flag("unlocked_berdly", true, false)
	set_flag("unlocked_weirdly", true, false)
	set_flag("first_time", true, false)
	
	flush()
	
static func clear_all_flags() -> void:
	instance.clear()
	flush()
