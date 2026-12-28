extends RefCounted
# A run may be reset or replayed without touching either the previous
# completion needed by episode 2 or the original night.cfg.
const BLANK = {
	"memory":"neutral", "checkpoint":"court", "doors":{}, "proof":{},
	"printed":0, "lights":[false,false,false], "tested":false, "dark":false,
	"chairs":[1,1,1], "moved":false, "number":"", "empty":false,
	"demo":false, "attempt":0, "decision":"", "returned":false,
	"knocks":0, "time":0.0, "deaths":0, "outro":0,
	"last_scrape":1.0, "audit":false, "seen":false
}
var path = "user://borrow.cfg"
var run = {}
var last = {}
var volume = 85
var gentle = false
var recovered = false
var error = false

func fresh(memory):
	run = BLANK.duplicate(true)
	run.memory = memory
	write()

func valid(data):
	if not data is Dictionary or data.is_empty():return false
	for k in BLANK:
		if not data.has(k) or typeof(data[k])!=typeof(BLANK[k]):return false
	if data.checkpoint not in ["court","desk","read","one","two","latch"]:return false
	if data.memory not in ["absent","called","returned","neutral"]:return false
	if data.decision not in ["","signed","witness"]:return false
	if data.lights.size()!=3 or data.chairs.size()!=3:return false
	for n in range(3):
		if not data.lights[n] is bool or not data.chairs[n] is int or data.chairs[n] not in [0,1,2]:return false
	if data.printed<0 or data.printed>2 or not is_finite(data.time):return false
	if data.outro not in [0,1,2,3,4]:return false
	if data.checkpoint=="latch" and not data.doors.has("two"):return false
	return true

func read():
	for suffix in ["",".bak"]:
		var c = ConfigFile.new()
		if c.load(path+suffix)!=OK:continue
		var d = c.get_value("season","run",{})
		if d is Dictionary and not d.has("outro"):d.outro=0
		if not valid(d):continue
		run = d.duplicate(true)
		volume = clampi(int(c.get_value("season","volume",85)),0,100)
		gentle = c.get_value("season","gentle",false)==true
		var history = c.get_value("season","completed",{})
		if valid(history):last = history.duplicate(true)
		recovered = suffix!=""
		return true
	return false

func write():
	error = true
	if not valid(run):return false
	var c = ConfigFile.new()
	c.set_value("season","run",run)
	c.set_value("season","completed",last)
	c.set_value("season","volume",volume)
	c.set_value("season","gentle",gentle)
	if c.save(path+".tmp")!=OK:return false
	var test = ConfigFile.new()
	if test.load(path+".tmp")!=OK or not valid(test.get_value("season","run",{})):return false
	var dir = DirAccess.open("user://")
	var dst = path.get_file()
	var old = dst+(".bad" if recovered else ".bak")
	if dir.file_exists(dst):
		if dir.file_exists(old) and dir.remove(old)!=OK:return false
		if dir.rename(dst,old)!=OK:return false
	if dir.rename(dst+".tmp",dst)!=OK:
		if dir.file_exists(old):dir.rename(old,dst)
		return false
	recovered = false
	error = false
	return true
