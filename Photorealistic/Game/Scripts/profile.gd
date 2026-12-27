extends RefCounted

const DEFAULTS = {"detail":1,"brightness":1.0,"volume":68,"sense":1.0,"fullscreen":false,
	"reduced":false,"assist":true,"difficulty":1}
const STORY = preload("res://Scripts/story.gd")
var location := "user://night.cfg"
var settings := DEFAULTS.duplicate()
var endings := {}
var checkpoint := {}
var saved := false
var recovered := false

func load_data(test_mode: bool=false) -> void:
	if test_mode:
		location = "user://qa-night.cfg"
		return
	read_file()

func read_file() -> void:
	saved=false
	recovered=false
	checkpoint={}
	var cfg := ConfigFile.new()
	var ok := false
	for suffix in ["",".bak"]:
		if not FileAccess.file_exists(location+suffix):continue
		cfg.clear()
		if cfg.load(location+suffix)!=OK:continue
		var raw=cfg.get_value("story","checkpoint",null)
		# A settings-only file intentionally has an empty checkpoint.
		if not raw is Dictionary or (not raw.is_empty() and not valid(raw)):continue
		recovered=suffix==".bak"
		checkpoint=raw.duplicate(true)
		saved=valid(checkpoint)
		ok=true
		break
	if not ok:return
	for key in DEFAULTS:
		var value = cfg.get_value("settings",key,DEFAULTS[key])
		if typeof(value)==typeof(DEFAULTS[key]):
			if value is float and not is_finite(value):continue
			settings[key] = value
	settings.detail = clampi(settings.detail,0,2)
	settings.difficulty = clampi(settings.difficulty,0,2)
	settings.sense = clampf(settings.sense,.2,3.)
	settings.volume = clampi(settings.volume,0,100)
	settings.brightness = clampf(settings.brightness,.65,1.75)
	var found = cfg.get_value("story","endings",{})
	endings.clear()
	if found is Dictionary:
		for key in STORY.ENDINGS:
			if found.get(key,false)==true:endings[key]=true

func valid(data) -> bool:
	if not data is Dictionary:return false
	var stage = data.get("stage",-1)
	if not stage is int or stage<0 or stage>8:return false
	if not data.get("code") is String or not data.get("docs") is Dictionary or not data.get("tapes") is Dictionary:return false
	if data.code.length()!=3:return false
	var digits := {}
	for c in data.code:
		if c not in "123456789" or digits.has(c):return false
		digits[c]=true
	for k in data.tapes:
		if not k in STORY.ORDER or not data.tapes[k] is String or data.tapes[k]!=data.code[STORY.ORDER.find(k)]:return false
	for k in data.docs:
		if not k in STORY.DOCS or not data.docs[k] is bool or not data.docs[k]:return false
	if stage<2 and not data.docs.is_empty():return false
	if stage<4 and not data.tapes.is_empty():return false
	if (stage>=5)!=(data.tapes.size()==3):return false
	if not data.get("restored",false) is bool:return false
	if data.get("restored",false) and (stage<7 or data.docs.size()!=3):return false
	return true

func matches(file: String) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(file)!=OK:return false
	for key in DEFAULTS:
		var actual=cfg.get_value("settings",key,null)
		if typeof(actual)!=typeof(settings[key]):return false
		if settings[key] is float:
			if not is_equal_approx(settings[key],actual):return false
		elif actual!=settings[key]:return false
	return cfg.get_value("story","endings",null)==endings and cfg.get_value("story","checkpoint",null)==checkpoint

func flush() -> bool:
	if not checkpoint.is_empty() and not valid(checkpoint):return false
	var cfg := ConfigFile.new()
	for key in DEFAULTS:
		cfg.set_value("settings",key,settings[key])
	cfg.set_value("story","endings",endings)
	cfg.set_value("story","checkpoint",checkpoint)
	var tmp := location+".tmp"
	if cfg.save(tmp)!=OK or not matches(tmp):return false
	var dir := DirAccess.open("user://")
	if dir==null:return false
	var name := location.get_file()
	var backup := name+(".damaged" if recovered else ".bak")
	if dir.file_exists(name):
		if dir.file_exists(backup) and dir.remove(backup)!=OK:return false
		if dir.rename(name,backup)!=OK:return false
	if dir.rename(name+".tmp",name)!=OK:
		if dir.file_exists(backup):dir.rename(backup,name)
		return false
	if not matches(location):return false
	recovered=false
	saved=valid(checkpoint)
	return true
