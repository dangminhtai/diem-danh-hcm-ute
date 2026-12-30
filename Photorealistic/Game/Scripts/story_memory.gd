extends RefCounted

# Only once per playthrough. Animation timers and hint prompts are deliberately transient.
const OUTDOOR = {"dorm_hall":-301.8,"room":-285.,"courtyard":-255.,"vacant":-208.,"library":-183.,"still":-146.,"light":-57.,"class":-29.}
var seen: Dictionary={}
var answers:=0
var panel_read:=false
var diagram_read:=false

# Keep deductions derived from evidence. Do not persist a second quest state.
func linked() -> bool:
	return answers>=2 and seen.has("papers")

func recover(step:int) -> void:
	if step>5 or answers==2:seen["papers"]=true
	if step>5:answers=2
	if step>6 or panel_read:
		seen["search"]=true
		seen["crossing"]=true

func snapshot(alarm: bool, phone: bool) -> Dictionary:
	return {"alarm":alarm,"phone":phone,"seen":seen.keys(),"answers":answers,
		"panel":panel_read,"diagram":diagram_read}

static func valid(data: Dictionary) -> bool:
	if not data.get("seen") is Array or not data.get("answers") is int:return false
	if data.answers<0 or data.answers>2 or data.seen.size()>48:return false
	for key in ["alarm","phone","panel","diagram"]:
		if not data.get(key) is bool:return false
	for key in data.seen:
		if not key is String:return false
	return true

func restore(c: Dictionary,p: Vector3) -> void:
	seen.clear()
	if c.has("memory"):
		for key in c.memory.seen:seen[key]=true
		answers=c.memory.answers
		panel_read=c.memory.panel
		diagram_read=c.memory.diagram
		return
	# Original saves store only position and stage. Never replay a whole corridor.
	if c.stage==2:
		for key in OUTDOOR:
			if p.z>OUTDOOR[key]:seen[key]=true
	elif c.stage==3:
		if p.x<57.5 or p.y>.6:seen["atrium_bell"]=true
		if p.y>5.8:seen["stair_echo"]=true
		if p.y>10.4:seen["stair_top_glimpse"]=true
	elif c.stage==8 and p.y<5.:seen["phone"]=true
	answers=2 if c.stage>5 else 0
	panel_read=c.stage>=7
	diagram_read=c.stage>=7
