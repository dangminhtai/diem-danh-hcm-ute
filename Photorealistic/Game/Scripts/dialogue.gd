extends RefCounted

# The only owner of the in-world voice channel. Journal playback has its own bus player.
enum Rank { AMBIENT, REACTION, NARRATIVE, CRITICAL, EMERGENCY }
const RANK = {
	"teacher":Rank.AMBIENT,"locked":Rank.AMBIENT,"room":Rank.AMBIENT,
	"who":Rank.AMBIENT,"again":Rank.AMBIENT,
	"exam":Rank.NARRATIVE,"library":Rank.NARRATIVE,"rest":Rank.NARRATIVE,
	"ink":Rank.NARRATIVE,"guard":Rank.NARRATIVE,"gasp":Rank.NARRATIVE,
	"missed":Rank.CRITICAL,"far":Rank.CRITICAL,"near":Rank.CRITICAL,
	"plea":Rank.CRITICAL,"clock":Rank.CRITICAL,"broken":Rank.CRITICAL,
	"hold_door":Rank.CRITICAL,"inside":Rank.CRITICAL,"lift":Rank.CRITICAL,
	"reply":Rank.CRITICAL,"window":Rank.CRITICAL,"run":Rank.EMERGENCY
}
var queue:Array[Dictionary]=[]
var recent:Dictionary={}
var now:=0.
var duration:=0.

func valid(g,row:Dictionary) -> bool:
	if now>row.until:return false
	match row.id:
		"run":return g.mode=="catch"
		"gasp":return g.stage>=2 and g.stage<=6
		"missed","exam","exit":return g.stage<=2
		"hold_door","inside":return g.mode=="lift" and g.loops==row.ride
		"far","near":return g.stage in [5,6,7] and g.in_class()
		"rest","reply":return g.resting>0.
		"teacher":return g.stage==3
		"window":return g.stage==15
		"winded":return g.stage in [13,14]
	return g.stage==row.stage

func cancel(g) -> void:
	g.audio.end_speech()
	g.narration_time=0.
	g.spoken_id=""
	duration=0.
	queue.clear()

func request(g,id:String,source:Variant=null) -> void:
	var rank:int=RANK.get(id,Rank.REACTION)
	var row:={"id":id,"rank":rank,"source":source,"stage":g.stage,"ride":g.loops,
		"until":now+([.85,1.8,4.,12.,.3] as Array)[rank]}
	if not valid(g,row):return
	if rank==Rank.EMERGENCY:
		cancel(g)
	elif rank<Rank.CRITICAL and now<recent.get(id,0.):return
	if g.narration_time>0. and g.spoken_id==id:return
	for other in queue:
		if other.id==id:return
	var i:=0
	while i<queue.size() and queue[i].rank>=rank:i+=1
	queue.insert(i,row)
	dispatch(g)

func dispatch(g) -> void:
	if g.narration_time>0. or g.audio.speaking():return
	while not queue.is_empty():
		var row:Dictionary=queue.pop_front()
		if not valid(g,row):continue
		g.spoken_id=row.id
		var seconds:float=g.audio.speak(row.id,row.source)
		duration=maxf(1.15,seconds+.18)
		g.narrate(g.Case.LINES[row.id],duration)
		recent[row.id]=now+duration+2.4
		if row.id=="gasp":g.story_once("first_fright")
		return

func tick(g,dt:float) -> void:
	now+=dt
	g.narration_time=maxf(0.,g.narration_time-dt)
	if g.audio.speaking():g.narration_time=maxf(g.narration_time,.01)
	dispatch(g)
