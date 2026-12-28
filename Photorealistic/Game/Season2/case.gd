extends RefCounted
# Puzzle rules live here, separate from physics and UI. All strings refer to
# stable prop IDs from borrow.py. There is no access to the old checkpoint.
const Story=preload("res://Scripts/story.gd")
const NEXT = {
	"entry":"Qua sân, mở cửa thư viện khu A", "printer":"Đến máy in giữa quầy",
	"back":"Lùi khỏi quầy một bước", "book":"Kiểm tra chữ ký trong sổ",
	"card":"Lật thẻ nhóm trưởng", "schedule":"Xem bảng lịch mượn cạnh cửa",
	"read":"Mở phòng đọc ở bên trái quầy", "carbon":"Thử giấy than ở cuối phòng đọc",
	"one":"Mở phòng nhóm 01", "board":"Đọc ghi chú trên bảng nhóm 01",
	"chairs":"Khớp ba ghế với dấu sàn", "tape":"Nghe máy ghi âm trên bàn",
	"pull":"Kéo ghế cạnh máy ghi ra khỏi ánh sáng", "empty":"Áp phiếu lên bóng không có ghế",
	"two":"Sang phòng cách âm 02", "demo":"Thử nút vàng dưới chữ THỬ",
	"button":"Ghi một lần nhấn ở trụ CHỐT", "cut":"Tới cửa VỀ QUẦY, đợi bàn tay giữ chốt",
	"return":"Trả phiếu tại quầy hoặc ký vào sổ", "key":"Bỏ chìa vào khe cạnh cửa ra",
	"escape":"Chạy qua cửa chính ra sân", "look":"Nhìn ô cửa bên kia sân"
}
const NOTES = {
	"locker":["Tủ 18   /   biên nhận đồ gửi","Trong túi nhựa có một mẩu giấy xé từ sổ kiến nghị.\n\n“Bạn nào cầm thẻ ca sau cho mình xin lại nửa góc. Kẹp ở cuốn có dải đỏ, trên đầu kệ ngay lối vào phòng đọc.”\n\nNgười gửi gạch ngày mai thành hôm nay."],
	"memo":["Sổ kiến nghị   /   trang 18","“Nhờ các bạn sửa lại tiếng gõ ở tủ số 03 trong phòng nhóm. Em gõ thử ba lần. Tủ trả lời bốn.”\n\nCùng một chữ ghi ở cả hai cột. Bên yêu cầu viết bằng bút, bên tiếp nhận chỉ có vết hằn."],
	"errata":["Đính chính   /   bản gốc","Giờ in trên lịch được sửa từ 02:18 thành 02:17. Dưới bàn có nửa góc thẻ.\n\n“Bên quầy ghi nhầm. Hôm đó bạn ấy chỉ đưa tay ra nhận bút.”"],
	"loop":["Đính chính   /   bản thứ tư","Ghép góc bên trái lên thẻ trong tủ. Khít cả hai cạnh, nhưng chỉ khi úp mặt có ảnh xuống.\n\nTrong ô người nhận có một dòng mình chưa viết.\n\n“Nếu sáng mai tôi cũng tới trước tôi, đừng mở cửa.”"],
	"book":["Sổ mượn   /   02:17","Người nhận chìa đã ký vào cột trả. Nét móc cuối chữ quẹt qua ô kế bên. Mình vẫn ký sai như vậy.\n\nMình chưa đưa thẻ cho ai cả."],
	"card":["Thẻ nhóm trưởng","Mượn theo nhóm. Thẻ trực ghim đè lên ảnh, góc phải gãy y như thẻ trong túi. Phía sau có dòng bút bi của Tú.\n\n“Đừng ký hộ. Loa chỉ đọc được cái tên thôi.”"],
	"schedule":["Lịch trực   /   nhóm 01 và 02","01:50   Nhận phòng.\n02:17   Đã trả chìa.\n02:18   Người trực đến trường.\n\nLấy phiếu soi dưới ba dãy đèn. Thử tắt dãy C để kiểm tra mực hằn."],
	"board":["Bảng bút dạ","Nhìn mặt ghế và ba dấu dưới chân nó. Đẩy từng ghế cho hai dấu giống nhau nằm cùng hàng. Đi quá thì đẩy tiếp để quay vòng.\n\nDấu bóng nào không có ghế? Đừng kê thêm."],
	"tape":["Bản ghi   /   chưa đầy bốn giây","Tiếng lăn bánh ghế. Rồi một hơi thở ở chính giữa, chỗ chẳng có ai ngồi.\n\n“Cái ghế gần máy nhất kẹt tờ biên nhận bên dưới. Kéo nó về phía cửa.”"],
	"carbon":["Giấy than   /   ca trước","Một vệt ký cũ in qua ba tờ. Bút trên bàn vừa đi lại đúng vệt đó. Dòng chữ của Tú trên nhãn biến mất.\n\nLúc trước loa chỉ đọc tên. Giờ nó nói được bằng giọng Tú. Nếu mình ký hộ, đến lượt chữ của mình."],
	"empty":["Vị trí 04   /   không người","Bốn nét hằn. Ba chỗ có dấu bánh xe, chỗ giữa chỉ có bóng. Lỗ thủng trên phiếu vừa khít dấu thứ tư.\n\nGiữ tờ này. Đối chứng ở máy in có thể thay chữ ký."],
	"secret":["Ngăn tủ 03","Ba lần gõ vào tủ, bốn tiếng vọng. Trong ngăn có một tấm thẻ cắt góc bên trái. Nhìn qua kính thì góc gãy lại ở bên phải.\n\nCó vết bút hằn từ mặt trước của ngày mai."]
}
const HINTS = {
	"back":["Đừng quay hẳn đi. Máy in vẫn đang chạy.","Lùi theo hướng ra cửa ít nhất một mét."],
	"chairs":["Ba cụm dấu dưới sàn tương ứng ba vị trí bánh xe.","Nhìn từ trên xuống bản vẽ. Ghế vòng qua phải, ghế hai vạch qua trái, ghế tam giác ở giữa. Dùng Q để hoàn tác."],
	"pull":["Nhìn máy có hai cuộn băng trên mặt bàn.","Dùng ghế tam giác một lần nữa."],
	"empty":["Nhìn vào vệt đen giữa hai ghế.","Chỗ số 04 ở sát sàn, phía nam bàn. Cúi nhìn và dùng."],
	"button":["Hình trong kính luôn đến sau mình bốn giây.","Nhấn CHỐT một lần rồi đi về phía cửa. Không cần giữ tay. Nếu lỡ nhịp, lượt sau kéo dài hơn."],
	"cut":["Đến cửa khi vạch hẹn chuyển xanh.","Nếu cần thêm thời gian, bật trợ giúp giữ chốt từ bản đồ."],
	"return":["Ký trong sổ làm mất chữ trên thẻ. Có cách khác.","Đặt số phiếu vào máy in rồi áp lỗ ghế trống. Cả hai cách đều phải trả chìa."],
	"escape":["Giá trả sách chắn tầm nhìn của nó.","Chạy qua cửa thư viện. Đừng dừng lại trước lan can."],
}
var g
var d
var origin=Vector3.ZERO
var history=[]
var events=[]
var demo_time=0.
var held=0.
var latch=false
var wait=0.
var failed=0
var idle=0.
var forced=0
var gesture=0.
var holding=false
var held_since=0.
var duration=0.
var tumbler=2
var slips=[218,281,812]
var echo_delay=4.0
var assist=false

func start(game):
	g=game
	d=g.record.run
	if d.printed==1:origin=g.hero.position
	sync()

func focus():
	if d.returned:return "look" if g.hero.position.z>4 else "escape"
	if d.decision!="":return "key"
	if d.doors.has("cut"):return "return"
	if d.doors.has("two"):
		if not d.demo:return "demo"
		return "cut" if latch or wait>0 or held>0 else "button"
	if d.doors.has("one"):
		if not d.proof.has("board"):return "board"
		if not aligned():return "chairs"
		if not d.proof.has("tape"):return "tape"
		if not d.moved:return "pull"
		if not d.empty:return "empty"
		return "two"
	if d.doors.has("read"):
		if d.proof.has("carbon"):return "one"
		for i in 3:
			if not d.lights[i]:return "light"+str(i)
			if not d.proof.has("trace"+str(i)):return "trace"+str(i)
		return "carbon" if d.tested else "light2"
	if not d.doors.has("entry"):return "entry"
	if d.printed<2:return ["printer","back"][d.printed]
	for k in ["book","card","schedule"]:
		if not d.proof.has(k):return k
	return "read"

func target():
	var f=focus()
	match f:
		"back","escape","look":return ""
		"chairs":
			for i in 3:
				if d.chairs[i]!=g.site.TARGET[i]:return "chair"+str(i)
		"pull":return "chair2"
		"return":return "printer"
	return f

func goal():
	var f=focus()
	if f.begins_with("trace"):return "Soi nét hằn trên bàn dãy "+"ABC"[int(f[-1])]
	if f.begins_with("light"):
		var i=int(f[-1])
		return ("Tắt thử đèn C rồi bật lại" if d.lights[i] else "Bật đèn dãy "+"ABC"[i])
	return NEXT.get(f,"")

func hint(minimum=0):
	var f=focus()
	var tier=mini(2,maxi(maxi(forced,minimum),int(idle/38)+int(failed/3)))
	if tier==0:return ""
	if HINTS.has(f):
		var text=HINTS[f][tier-1]
		return text.replace("Dùng Q","Chạm Hoàn tác") if g.mobile else text
	if f.begins_with("trace"):return "Cặp giấy có kẹp sắt nằm trên bàn dài đối diện công tắc."
	if f.begins_with("light"):return "Công tắc màu vàng trên cột. Để cả ba dãy sáng sau khi thử tắt C."
	return {
		"printer":"Đi thẳng tới chiếc máy dưới đèn vàng ở giữa quầy.",
		"book":"Nhìn bên trái máy in, trên mặt quầy có cuốn sổ mở.",
		"card":"Nửa góc thẻ bị gãy nằm bên phải máy in.",
		"schedule":"Quay lại cửa ra. Bảng lịch treo cạnh lối sang phòng đọc.",
		"read":"Qua cửa bên trái máy in. Tìm công tắc A bên cột.",
		"carbon":"Đi hết dãy C tới chiếc bàn dưới đèn xanh.",
		"one":"Cửa phòng 01 nằm trên tường bên phải dãy C.",
		"board":"Nhìn tấm bảng ở cuối phòng 01, sau chiếc ghế giữa.",
		"tape":"Tìm hai cuộn băng cạnh mép phải bàn.",
		"two":"Dùng cửa đối diện lối vào phòng 01.",
		"demo":"Đi qua cửa, men theo tường kính đến nút THỬ.",
		"key":"Khe trả chìa nằm bên phải cửa chính khi nhìn từ ngoài vào."
	}.get(f,"Theo đường vàng trên bản đồ tới điểm đánh dấu.")

func aligned():
	return d.chairs==g.site.TARGET

func sync():
	g.site.refresh(d)
	g.record.write()
	idle=0.
	forced=0

func fail(t):
	failed+=1
	g.say(t,3.9)

func print_at():
	if d.printed!=0:return
	origin=g.hero.position
	d.printed=1
	g.fx("page","printer")
	g.site.dim(g.site.p("printer"),2.6)
	g.say({"returned":"Phiếu mang tên Linh. Nét chữ y như mình vừa viết ở phòng 107.",
		"absent":"Máy vừa in lời mình đọc trong cuộn băng đã xóa.",
		"called":"Một số thẻ. Hai lượt vào. Cả hai đều là mình."}.get(d.memory,"Mặt sau phiếu in đúng chỗ mình đứng."),4.8)
	sync()

func open(k):
	d.doors[k]=true
	g.fx("sliding_door",k)
	if k=="two":
		# The first delayed hand is a harmless sample, not a chase.
		g.say("Kính cách âm  ·  Có ai ở quầy vậy?",3.)
	if k=="cut":
		latch=true
		g.say("Bên kia kính, nó vẫn giữ chốt. Mình đã buông tay từ lâu.",4.)
		g.site.double_body.visible=false
		events.clear()
		wait=0
		held=0
	sync()

func turn_chair(i):
	var key="chair"+str(i)
	if not d.moved:
		var spot=g.site.p(key)
		if aligned() and d.proof.has("tape") and i==2:spot.z+=1.27
		else:spot.x+=.66 if d.chairs[i]<2 else -1.32
		var delta=g.hero.position-spot
		if absf(delta.x)<.53 and absf(delta.z)<.53:
			fail("Bạn đang đứng chắn bánh ghế. Lùi lại nửa bước.")
			return
	if d.moved:
		g.say("Mặt dưới ghế  ·  Phiếu "+d.number,3.)
		return
	if aligned() and d.proof.has("tape"):
		if i!=2:
			fail("Máy ghi còn xa. Thử ghế sát hai cuộn băng.")
			return
		d.moved=true
		d.number=Story.SLIPS.get(d.memory,"218")
		d.last_scrape=.84
		g.say("Dưới ghế có phiếu "+d.number+". Còn vệt đen ngay giữa hai ghế…",5.4)
	else:
		history.append([i,d.chairs[i]])
		if history.size()>32:history.pop_front()
		d.chairs[i]=(d.chairs[i]+1)%3
		d.last_scrape=.92+.04*i
		if aligned():g.say("Ba tiếng khớp. Máy ghi vừa tự bật.",3.7)
		elif d.chairs[i]==g.site.TARGET[i]:g.say("Khớp dấu. Bánh hết rung.",2.2)
		else:fail("Bánh ghế lăn vào rãnh khác.")
	g.fx("caster",key,d.last_scrape)
	sync()

func undo():
	if d.doors.has("two") or not d.doors.has("one"):return
	if d.moved:
		d.moved=false
		d.number=""
		d.empty=false
		d.proof.erase("empty")
	elif not history.is_empty():
		var a=history.pop_back()
		d.chairs[a[0]]=a[1]
	else:d.chairs=[1,1,1]
	g.say("Đã trả ghế về vị trí cũ.")
	sync()

func light(i):
	d.lights[i]=not d.lights[i]
	g.fx("breaker","light"+str(i))
	if i==2:
		if not d.lights[i]:
			d.dark=true
			g.say("Đếm thử xem. Mình đã dừng mà vẫn có người bước tiếp.",4.)
			if not d.proof.has("aisle"):
				d.proof.aisle=true
				g.watch(Vector3(-10.6,.03,-20.1),5.)
		elif d.dark:
			d.tested=true
			g.say("Dòng chữ trở lại  ·  Xem bản ký mẫu cuối phòng.",3.9)
		else:
			g.voice("light","Dãy C","Cho em sáng thêm chút nữa",g.site.p("light2"))
	else:
		g.say(["Mực hằn  ·  CHỈ ĐỌC ĐƯỢC TÊN","Mực hằn  ·  KHÔNG TỰ KÝ ĐƯỢC"][i] if d.lights[i] else "Chữ vừa tan đi.",3.3)
	sync()

func room_note(k):
	d.proof[k]=true
	g.fx("page",k if g.site.data.use.has(k) else "cabinet")
	sync()
	var body=NOTES[k][1]
	if k=="book":
		body+="\n\n"+{"called":"Dòng 42 đã ký. Bên cạnh là hai chữ “Có mặt”.","returned":"Dưới chữ ký của Linh có một dòng nhỏ. “Em còn ở phòng 102.”","absent":"Chỗ dành cho tên mình có một sợi băng từ dính máu."}.get(d.memory,"")
	g.paper(k,NOTES[k][0],body)

func use(k):
	if k=="":return
	if d.doors.has(k):return
	if k in g.site.doors:
		if k=="cut":
			if held>0 or latch:open(k)
			elif wait>0:fail("Chờ vòng đệm phát lại. Khi đèn xanh, chạm chốt.")
			else:fail("Chốt mở từ phía quầy. Có người bên kia kính.")
		elif k!=focus():fail("Cửa còn khóa. "+goal()+".")
		else:open(k)
		return
	if k=="key":
		if d.decision=="":
			d.proof.early=true
			sync()
			g.fx("wrong","key")
			g.paper("early","Lỗi 02  /  Đã nhận","Khe trả chìa khóa bị chặn. Màn hình báo đã nhận lúc 02:17.\n\nChìa khóa vẫn nằm trong tay mình. Có ai vừa ký nhận thay?")
		elif not d.returned:
			d.returned=true
			g.fx("key","key")
			g.say("Chìa đã rơi vào hộp. Ra sân!",3.)
			sync()
		return
	if k=="printer":
		if d.printed==0:print_at()
		elif d.doors.has("cut") and d.decision=="":g.panel("audit")
		else:g.receipt()
		return
	if k in ["schedule","book","card"]:
		if d.printed<2:
			fail("Máy in vẫn đang chạy. "+goal()+".")
			return
		if k=="book" and d.doors.has("cut") and d.decision=="":
			g.panel("sign")
		elif k=="card" and d.decision=="signed":
			g.paper("lost","Thẻ trực","Dòng mình viết sau thẻ đã mất. Loa đang tập nói bằng giọng của mình.")
		else:room_note(k)
		return
	if k.begins_with("trace"):
		var i=int(k[-1])
		if not d.lights[i]:
			fail("Ánh đèn pin không đủ. Phải bật đèn trên trần.")
			return
		d.proof[k]=true
		g.fx("page",k)
		sync()
		g.say(["Tờ đầu  ·  Máy cứ gọi tên mình, dù mình đang ngậm chặt miệng.","Tờ giữa  ·  Mình làm rơi bút. Nó đứng nhìn. Nó không ký nổi.","Tờ cuối  ·  Tắt thử đèn C. Xem chữ ai mất trên phiếu."][i],5.)
	elif k.begins_with("light"):light(int(k[-1]))
	elif k=="carbon":
		if not d.tested or false in d.lights or focus() not in ["carbon","one"]:fail("Giấy trắng. Soi đủ ba dãy và thử tắt rồi bật C.")
		elif not d.proof.has(k):
			d.proof.carbon=true
			sync()
			g.fx("page",k)
			g.voice("copy","Loa cuối phòng","Tú ơi, về đi. Để mình ký cho.",g.site.p(k))
			g.say("Bút tự rê theo dấu ký cũ. Tên Tú trên nhãn biến mất. Loa vừa học được giọng Tú.",6.)
		else:room_note(k)
	elif k=="board":room_note(k)
	elif k.begins_with("chair"):
		if not d.proof.has("board"):fail("Đọc bảng nhóm trước. Có ba loại dấu chân ghế.")
		else:turn_chair(int(k[-1]))
	elif k=="tape":
		if aligned():
			g.fx("caster",k,.84)
			var first=not d.proof.has(k)
			room_note(k)
			if first:g.watch(Vector3(0,.03,-15.14),4.)
		else:fail("Dây cuộn còn chùng. Cần khớp đủ ba ghế.")
	elif k=="empty":
		if d.moved:
			d.empty=true
			room_note(k)
		else:fail("Cần số phiếu dưới ghế trước.")
	elif k in ["locker","memo","errata"]:
		if k=="errata" and d.proof.has("secret") and d.proof.has("locker") and d.proof.has("memo"):
			d.proof.loop=true
			d.proof.errata=true
			sync()
			g.fx("knock","locker")
			g.paper("loop",NOTES.loop[0],NOTES.loop[1])
		else:room_note(k)
	elif k=="cabinet":
		d.knocks+=1
		g.fx("knock",k)
		if d.knocks%3==0:
			g.fx("three",k,.72)
			room_note("secret")
		else:g.say("Tiếng gõ dội vào ngăn tủ. "+str(d.knocks%3)+" / …",2.)
		sync()
	elif k=="demo":
		if demo_time>0 or wait>0:return
		demo_time=echo_delay
		record_event("test")
		g.say("Mình vừa nhấn thử. Nhìn bàn tay phía quầy qua kính.",4.)
	elif k=="button":
		if not d.demo:fail("Bật nút THỬ ở trụ phía trong trước.")
		elif not d.doors.has("cut") and wait<=0 and held<=0:
			d.attempt+=1
			wait=echo_delay
			holding=true
			held_since=d.time
			record_event("hold")
			g.say("Mình đã buông tay. Đến cửa VỀ QUẦY, chờ chốt xanh.",4.)
			sync()

func decide(way):
	if d.decision!="" or not d.doors.has("cut") or not d.proof.has("carbon"):return
	if way=="witness" and (not d.empty or d.number not in ["218","281","812"] or not d.audit):return
	d.decision=way
	d.checkpoint="desk"
	g.panel("play")
	g.fx("page","printer")
	if way=="signed":
		g.voice("new","Loa phía trên quầy","Vâng, em đây. Em nhận thay.",Vector3(0,2.9,-6))
		g.say("Chữ trên thẻ vừa mất. Đèn đỏ phía sau kệ… chạy ra khe trả chìa!",5.)
	else:g.say("Phiếu khớp. Chữ còn nguyên. Có tiếng chân sau kệ. Trả chìa rồi chạy!",5.)
	sync()
	g.warn()

func record_event(kind):
	if kind!="release":g.fx("click","demo" if kind=="test" else "button")
	events.append({"time":d.time+echo_delay,"op":kind,"pose":g.hero.position})
	if events.size()>32:events.pop_front()

func tick(dt):
	d.time+=dt
	idle+=dt
	var v=g.hero.position
	if d.doors.has("entry") and v.z< -3.5 and absf(v.x)<3.2 and d.printed==0:print_at()
	if d.printed==1:origin.z=minf(origin.z,v.z)
	if d.printed==1 and (v.z-origin.z>1.0 or v.z>-.75):
		d.printed=2
		g.fx("page","printer")
		g.fx("caster","key",.83)
		g.site.dim(g.site.p("key"),3.8)
		g.say("Tờ thứ hai in thêm một người. Đứng ngay sau lưng mình.",4.1)
		sync()
	gesture=maxf(0.,gesture-dt)
	if holding and (v.distance_to(g.site.p("button"))>2.28 or d.time-held_since>=3.8):
		holding=false
		duration=d.time-held_since
		record_event("release")
	demo_time=maxf(0,demo_time-dt)
	wait=maxf(0,wait-dt)
	if held>0 and not latch:
		held=maxf(0,held-dt)
		if held<=0:
			g.say("Trượt nhịp. Thử lại ngay tại chốt. Lần sau tay sẽ giữ lâu hơn.",4.)
			failed+=1
	if not events.is_empty() and d.time>=events[0].time:
		var e=events.pop_front()
		g.fx("click","card")
		if e.op=="test":
			gesture=2.5
			d.demo=true
			g.say("Bốn giây sau nó mới nhấn. Mình có thể chạy qua khi nó giữ chốt.",5.)
			sync()
		elif e.op=="hold":
			latch=assist or d.attempt>=3
			held=3.6+duration+3.*d.attempt
			g.say("CHỐT XANH  ·  Dùng cửa VỀ QUẦY.",3.)
	if d.doors.has("two") and not d.doors.has("cut"):
		g.reflect(dt,d.time,held>0 or gesture>0 or latch)
