extends RefCounted

# This chapter shares the same campus, lift and interactables as the first visit.
const TASKS = {
	"window":["Nghe tiếng gọi bên ô cửa sáng","Nhìn lên ô cửa đối diện thư viện từ sân trong. Khi thấy lời nhắc, dùng nút tương tác.","Lắng nghe"],
	"entrance":["Quay lại thang máy ở A1","Băng 102 vừa tự quay. Theo đường trên bản đồ về sảnh chính, lên thềm và quẹt thẻ lần nữa.","Quẹt lại thẻ trực"],
	"tape102":["Lấy đoạn băng mới ở phòng 102","Rẽ phải ở cửa đầu tiên. Cuộn băng nằm trên bàn trực, đúng chỗ mình đã lấy nó đi.","Lật mặt B của băng 102"],
	"register":["Đọc lại dòng 42 ở phòng 101","Sang phòng đối diện. So dấu trên phiếu thư viện với dòng cuối sổ điểm danh.","Áp phiếu lên dòng 42"],
	"deck":["Lắp mặt B vào máy ở phòng 107","Phòng phát thanh ở cuối dãy, bên trái. Đèn đỏ trên máy vẫn sáng.","Gắn băng vào máy"],
	"silence":["Tắt đèn, đứng yên 4 giây","Ở sát máy ghi, tắt đèn pin và ngừng di chuyển. Đừng bỏ chạy khi có tiếng ghế kéo. Nhìn quanh được.",""],
	"lift":["Mang băng xuống sân","Ra khỏi phòng thu, rẽ phải về thang máy. Băng vẫn ghi thêm tiếng bước chân.","Xuống sảnh"],
	"guard":["Phát mặt B ở chốt bảo vệ","Đi qua sân trước tới chốt bên cổng A. Đặt cuộn băng vào chiếc đài trên bàn.","Phát mặt B"],
	"watch":["Tuần tra khuôn viên","Đi theo tiếng động trong sân. Mở bản đồ để chọn điểm tuần tra. Có thể nghe lại tín hiệu ở chốt bảo vệ.","Nghe lại tín hiệu"],
}
const INDOOR=["tape102","register","deck","silence","lift"]
var step := ""
var still := 0.
var steps := 0

func reset():
	step=""
	still=0.
	steps=0

func restore(g):
	reset()
	step=g.profile.checkpoint.get("echo","window")
	if not TASKS.has(step):step="window"
	g.guide.story_target=target()
	g.guide.select_place(-1)

func target() -> String:
	if step=="silence":return "deck"
	if step=="watch":return "guard"
	return step

func advance(g,next):
	g.profile.checkpoint.echo=next
	restore(g)
	g.nearest=""
	g.objective_time=8.
	g.progress_clock=0.
	g.hint_time=0.
	if g.profile.flush():g.save_clock=2.1
	else:g.notify("Không ghi được mốc lưu.",3.)

func signal_line(g) -> String:
	if g.profile.checkpoint.get("signed",false):
		return "Đài bảo vệ  ·  “Anh ký nhận em rồi. Giờ em ra trực cổng thay anh nhé?”"
	return "Đài bảo vệ  ·  “Ghế 04 trống. Vậy người vừa kéo ghế cho em là ai?”"

func use(g):
	match step:
		"window":
			g.end_relay()
			g.audio.located("three",g.WINDOW,-5.,.82,26.)
			g.enemy.visible=false
			g.narrate("Ô cửa tầng trên  ·  “Anh bỏ quên mặt kia của cuộn băng. Phòng trực 102.”",6.)
			advance(g,"entrance")
		"entrance":
			advance(g,"tape102")
			g.ride.start(g,2)
		"tape102":
			g.world.props.tape102.visible=false
			g.audio.reel("tape102")
			g.narrate("Trên mặt B là tiếng mình lùi khỏi máy in. Đúng bốn giây sau, có người lùi theo.",6.)
			advance(g,"register")
		"register":
			g.audio.play("page",-8.)
			g.narrate("Chữ ký của mình vừa bò lên dòng 42. Bên dưới có chữ “THU ĐÈ”." if g.profile.checkpoint.get("signed",false) else "Lỗ trống 04 vừa khít dòng 42. Soi qua lỗ, mình đọc được chữ “THU ĐÈ”.",6.)
			g.enemy.apparate(Vector3(.1,.04,14.25),g.player.position,3.8)
			g.audio.located("knock",Vector3(.1,1.41,14.25),-8.,.77,15.)
			advance(g,"deck")
		"deck":
			g.audio.play("click",-7.,.81)
			g.audio.cassette.stop()
			g.narrate("Trên máy có nét chữ của Linh. “Ghi bốn giây im lặng. Dù nghe gì cũng đừng bước.”",6.)
			advance(g,"silence")
		"lift":
			advance(g,"guard")
			g.ride.start(g,8)
		"guard","watch":
			g.audio.play("static",-12.,.83)
			g.narrate(signal_line(g),7.)
			if step=="guard":
				g.enemy.apparate(Vector3(-30.6,.04,127.),g.player.position,4.2)
				advance(g,"watch")

func tick(g,dt):
	if step!="silence":return
	var p: Vector3=g.player.position
	if g.player.flashlight or g.player.flash_timer>0. or g.player.moving or p.distance_to(g.world.interact.deck.p)>3.:
		if still>.55:g.narrate("Tiếng động đã lọt vào băng. Thử lại từ đầu.",2.6)
		still=0.
		steps=0
		return
	still+=dt
	if still>1. and steps==0:
		steps=1
		g.audio.located("caster",p+g.player.basis.z*3.,-8.,.84,14.)
	if still>2.45 and steps==1:
		steps=2
		g.audio.located("breath",p+Vector3.UP*1.46+g.player.basis.z*.6,-10.,.77,6.)
	if still>=4.:
		g.audio.play("click",-5.)
		g.narrate("Bốn giây im lặng. Vậy mà trên băng, chú bảo vệ đang đập cửa từ bên trong.",6.)
		advance(g,"lift")
