extends RefCounted

const StoryMemory=preload("res://Scripts/story_memory.gd")
const DEFAULTS = {"detail":1,"brightness":1.0,"volume":68,"sense":1.0,"fullscreen":false,
	"reduced":false,"assist":true,"difficulty":1,"subtitles":true,"voice":90}
var location := "user://tai-d104.cfg"
var settings := DEFAULTS.duplicate()
var checkpoint := {}
var saved := false
var recovered := false

func load_data(test_mode: bool=false) -> void:
	location="user://qa-tai-d104.cfg" if test_mode else "user://tai-d104.cfg"
	if not test_mode:read_file()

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
	settings.voice = clampi(settings.voice,0,100)
	settings.brightness = clampf(settings.brightness,.65,1.75)

func valid(data) -> bool:
	if not data is Dictionary or data.get("schema",0)!=1:return false
	if data.has("memory"):
		if not data.memory is Dictionary or not StoryMemory.valid(data.memory):return false
	var step=data.get("stage",-1)
	if not step is int or step<0 or step>15:return false
	var items=data.get("items")
	if not items is Dictionary:return false
	for id in items:
		if id not in ["torch","coat","pen","broken","hammer"] or items[id]!=true:return false
	if (step>=1)!=(items.has("torch") and items.has("coat")):return false
	if (step>=6)!=items.has("pen") or (step>=9)!=items.has("broken") or (step>=14)!=items.has("hammer"):return false
	var count=data.get("loops",-1)
	if not count is int or count<0 or (count>0)!=(step>=12):return false
	var at=data.get("at")
	if not at is Array or at.size()!=5:return false
	for n in at:
		if not n is int or absi(n)>100000:return false
	if at[1]<-25 or at[1]>1450 or absi(at[4])>1390:return false
	if step<=1 and (at[0]<1740 or at[0]>2360 or at[2]>=-30240 or at[2]<-30950):return false
	if step>=4 and (at[0]<1730 or at[0]>6250 or at[2]<-1910 or at[2]>1710):return false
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
	return cfg.get_value("story","checkpoint",null)==checkpoint

func flush() -> bool:
	if not checkpoint.is_empty() and not valid(checkpoint):return false
	var cfg := ConfigFile.new()
	for key in DEFAULTS:
		cfg.set_value("settings",key,settings[key])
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
