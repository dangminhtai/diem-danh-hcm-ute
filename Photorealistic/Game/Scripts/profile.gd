extends RefCounted

const StoryMemory=preload("res://Scripts/story_memory.gd")
const DEFAULTS = {"detail":1,"brightness":1.0,"volume":68,"sense":1.0,"fullscreen":false,
	"reduced":false,"assist":true,"difficulty":1,"subtitles":true,"voice":90}
var location := "user://tai-d104.cfg"
var settings := DEFAULTS.duplicate()
var checkpoint := {}
var saved := false
var recovered := false

# Scene starts recorded on the walkable route, independent of later autosaves.
# Coordinates are centimetres and camera angles are milliradians, as in remember_walk.
const STARTS = [
	["Phòng D1-104",[2026,14,-30739,1580,-371]],
	["Rời phòng",[2144,2,-30511,-2671,-98]],
	["Đường đến giảng đường",[2144,3,-30511,3043,-107]],
	["Cầu thang A5",[6218,3,-264,1911,-71]],
	["Sổ điểm danh",[3480,1279,-846,194,-500]],
	["Bút bi dính máu",[2999,1279,-1251,-823,-462]],
	["Chiếc áo khoác",[2999,1279,-1251,-823,-462]],
	["Đồng hồ đứng kim",[2328,1279,-731,1520,-56]],
	["Xuống tầng trệt",[2512,1279,-960,322,376]],
	["Điện thoại vỡ",[5773,222,-1375,553,-748]],
	["Cửa cuốn",[2499,3,-208,754,-160]],
	["Thang máy",[5807,1,-156,-1635,-82]],
	["Trở lại tầng bốn",[2244,1288,-120,180,-51]],
	["Cuộc truy đuổi",[2336,1279,-664,-1571,-71]],
	["Búa thoát hiểm",[3812,1279,-656,-1221,-59]],
	["Sau lớp kính",[5039,1279,-1668,11,11]],
]
const COURT_STARTS = [
	["Dưới sân mưa A5",1,[5034,6,-2212,210,-520]],
	["Người cầm đèn dầu",2,[5034,6,-2212,180,-60]],
	["Bốn cột sân mái vòm",4,[4600,6,-4100,0,0]],
	["Gỡ bùa hay giữ nguyên",10,[4600,6,-5600,0,14]],
	["Ghế đá dưới mưa",11,[5218,6,-4162,310,-150]],
	["Liên thứ hai",12,[4950,6,-4330,0,-220]],
	["Bàn cuối sân",14,[4200,6,-6390,0,-320]],
	["Dây loa tới F1",15,[4200,6,-6390,0,-90]],
	["Đội âm thanh",16,[9640,4,-8810,0,-170]],
	["Chạy dọc dãy loa",18,[10390,4,-8857,0,-70]],
	["Ba đèn hậu",20,[14300,4,1732,0,-90]],
	["Cổng F",22,[22621,4,-2604,0,0]],
	["Chìa phòng 104",23,[22590,5,-2585,0,0]],
	["Tiếng chân trong máy",24,[19660,5,-2620,0,0]],
	["Chuyện Nhân chưa kể",25,[10334,6,-8840,0,0]],
	["Lối về thư viện",26,[10334,6,-8840,0,0]],
	["Băng tua ngược",27,[2980,6,-15540,0,0]],
	["Qua sân B",28,[2980,6,-15540,0,0]],
	["Đèn phòng ai còn sáng",29,[1330,6,-28400,0,0]],
	["Cuộc gọi thứ mười lăm",30,[2026,14,-30739,0,0]],
	["Người mượn phòng",31,[2124,6,-30420,0,0]],
	["Thẻ trực đêm",32,[2070,6,-29855,0,0]],
	["Khi ngòi bút dừng",33,[2983,6,-19400,0,0]],
	["Nét mực thừa",34,[2980,6,-15540,0,0]],
	["Hai phần bánh",35,[5134,6,-11312,0,0]],
	["Tiếng máy ngoài F1",36,[10334,6,-8840,0,0]],
]
const COURT_LAST := 36
const COLUMNS_HEIGHT := 14
const RESPONSES := ["turn","stay","flee"]
const CALL_START := 23
const CLIP_ANCHOR := [5134,6,-11312,0,0]
var court_unlocked := 0
var unlocked := -1
var replay := {}

func active() -> Dictionary:
	return checkpoint if replay.is_empty() else replay

func scene_start(step: int) -> Dictionary:
	if step<0 or step>unlocked or step>=STARTS.size():return {}
	var bag: Dictionary={}
	for item in [["torch",1],["coat",1],["pen",6],["broken",9],["hammer",14]]:
		if step>=item[1]:bag[item[0]]=true
	var mem:=StoryMemory.new()
	mem.answers=2 if step>=5 else 0
	mem.recover(step)
	mem.panel_read=step>=7
	mem.diagram_read=step>=7
	if step>=5:mem.seen["scrape"]=true
	if step>=6:mem.seen["answer"]=true
	if step>=10:mem.seen["heel"]=true
	return {"schema":1,"stage":step,"items":bag,"at":STARTS[step][1].duplicate(),
		"loops":2 if step>12 else (1 if step==12 else 0),"memory":mem.snapshot(step==0,step>0)}

func court_count() -> int:
	if unlocked<15:return 0
	# Keep the four legacy shortcuts. New ones open on first visit.
	var count:=4
	while count<COURT_STARTS.size() and COURT_STARTS[count][1]<=court_unlocked:
		count+=1
	return count

func scene_index(data:Dictionary) -> int:
	var slot:int=data.get("stage",-1)
	if slot==15:
		for entry in COURT_STARTS:
			if entry[1]>data.get("court",0):break
			slot+=1
	return slot

func court_scene_start(index: int) -> Dictionary:
	if index<0 or index>=court_count():return {}
	var base:=scene_start(15)
	if base.is_empty():return {}
	base.court=COURT_STARTS[index][1]
	base.at=COURT_STARTS[index][2].duplicate()
	# Pick up the playthrough's actual timing and branch on chapter replay.
	if base.court>=12:base.kept=checkpoint.get("kept",false)
	if base.court>=13 and checkpoint.has("knocks"):base.knocks=checkpoint.knocks.duplicate()
	if base.court>=CALL_START:
		base.call_route=checkpoint.get("call_route","stay")
		if base.court>=26:base.tied=checkpoint.get("tied",false)
		if base.court>=31:
			base.answer=checkpoint.get("answer","quiet")
			base.found=7
			base.turns=checkpoint.get("turns",1)
			base.message=checkpoint.get("message",0)
			base.given=checkpoint.get("given",false)
	return base

static func call_anchor(mark:int) -> Array:
	for scene in COURT_STARTS:
		if scene[1]==mark:return scene[2].duplicate()
	return []

func record(data: Dictionary) -> bool:
	if not valid(data):return false
	if replay.is_empty():checkpoint=data
	else:replay=data
	var reached:int=data.get("court",0)
	var new_scene:=reached>court_unlocked
	court_unlocked=maxi(court_unlocked,reached)
	if not replay.is_empty() and data.stage<=unlocked and not new_scene:return true
	unlocked=maxi(unlocked,data.stage)
	return flush()


func load_data(test_mode: bool=false) -> void:
	location="user://qa-tai-d104.cfg" if test_mode else "user://tai-d104.cfg"
	if not test_mode:read_file()

func read_file() -> void:
	saved=false
	recovered=false
	checkpoint={}
	replay={}
	unlocked=-1
	court_unlocked=0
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
		if saved:
			var highest=cfg.get_value("story","unlocked",checkpoint.stage)
			unlocked=highest if highest is int and highest>=checkpoint.stage and highest<STARTS.size() else checkpoint.stage
			var reached=cfg.get_value("story","court_unlocked",0)
			court_unlocked=checkpoint.get("court",0)
			if unlocked==15 and reached is int and reached<=COURT_LAST:
				court_unlocked=maxi(court_unlocked,reached)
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
	if data.has("kept") and (not data.kept is bool or not data.has("court")):return false
	if data.has("knocks"):
		var timing=data.knocks
		if not data.has("court") or not timing is Array or timing.size()!=2:return false
		for delay in timing:
			if not delay is int or delay<120 or delay>2500:return false
	for key in ["call_route","tied","ticket_read","answer","found","turns","message","given","tracking"]:
		if data.has(key) and data.get("court",0) not in range(CALL_START,COURT_LAST+1):return false
	if data.has("court"):
		var mark=data.court
		if step!=15 or not mark is int or mark<1 or mark>COURT_LAST:return false
		if mark>=CALL_START:
			if data.get("call_route","") not in RESPONSES:return false
			if (mark>=26)!=data.has("tied") or not data.get("tied",false) is bool:return false
			if data.has("ticket_read") and (mark!=26 or not data.ticket_read is bool):return false
			if data.has("tracking") and (mark!=36 or not data.tracking is bool):return false
			if mark>=31 and not data.has("turns"):return false
			if data.has("answer") and (mark<30 or data.answer not in ["voice","quiet"]):return false
			if data.has("found") and (not data.has("answer") or not data.found is int or data.found<0 or data.found>7):return false
			if data.has("turns") or data.has("message") or data.has("given"):
				if data.get("found",0)!=7 or not data.get("given") is bool:return false
				if not data.get("turns") is int or data.turns<1 or data.turns>1000000:return false
				if not data.get("message") is int or data.message<0 or data.message>16:return false
			return at==(CLIP_ANCHOR if data.get("ticket_read",false) else call_anchor(mark))
		if at[1]>35:return false
		var court_area:bool=at[0]>=2750 and at[0]<=6450 and at[2]>=-7700 and at[2]<=-1960
		if mark<=15:return court_area
		# Migrate old in-room positions, but reject malformed field saves.
		if mark<=17 and court_area:return true
		if mark<=18:return at[0]>=9000 and at[0]<=10800 and at[2]>=-9550 and at[2]<=-8330
		if mark<=20:return at[0]>=13800 and at[0]<=14800 and at[2]>=1530 and at[2]<=2290
		if mark==21:return at[0]>=15600 and at[0]<=18500 and at[2]>=1010 and at[2]<=1630
		return at[0]>=22300 and at[0]<=23100 and at[2]>=-2920 and at[2]<=-2200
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
	return cfg.get_value("story","checkpoint",null)==checkpoint and cfg.get_value("story","unlocked",null)==unlocked and cfg.get_value("story","court_unlocked",null)==court_unlocked

func flush() -> bool:
	if not checkpoint.is_empty() and not valid(checkpoint):return false
	var cfg := ConfigFile.new()
	for key in DEFAULTS:
		cfg.set_value("settings",key,settings[key])
	cfg.set_value("story","checkpoint",checkpoint)
	cfg.set_value("story","unlocked",unlocked)
	cfg.set_value("story","court_unlocked",court_unlocked)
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
