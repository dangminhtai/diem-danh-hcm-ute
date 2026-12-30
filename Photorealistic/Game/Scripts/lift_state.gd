extends RefCounted
# A landing is only real if its doors can open. The indicator lies on the return.
enum Phase { BOARD, SELECT, CLOSE, TRAVEL, OPEN, LEAVE, IDLE }
var phase := Phase.IDLE
var actual := 1
var displayed := 1
var requested := 0
var destination := 4
var rides := 0
var returns := 0
var anomaly := 0
var overload := false
var paused := false

func restore(completed: int) -> void:
	rides=completed
	returns=maxi(0,rides-1)
	actual=4 if rides else 1
	displayed=actual
	requested=0
	phase=Phase.IDLE
	paused=false
	overload=false

func start(completed: int) -> void:
	restore(completed)
	requested=4 if completed==0 else 0
	anomaly=completed if completed<=5 else 3+posmod(completed-3,3)
	phase=Phase.BOARD

func select(number: int) -> bool:
	if paused or phase!=Phase.SELECT or number!=1:return false
	requested=1
	phase=Phase.CLOSE
	return true

func advance(t: float,delta: float) -> float:
	if paused or phase in [Phase.SELECT,Phase.IDLE]:return t
	var next:=t+delta
	if next>=1.83 and requested==0:
		phase=Phase.SELECT
		return 1.83
	if next>=6.17:
		phase=Phase.LEAVE
		actual=destination
		displayed=actual
	elif next>=5.54:
		phase=Phase.OPEN
		actual=destination
	elif next>=2.69:
		phase=Phase.TRAVEL
		var i:=1 if next<3.45 else (2 if next<4.38 else 3)
		displayed=(1 if next<3.24 else (2 if next<4.01 else (3 if next<4.79 else 4))) if requested==4 else 4-i
	elif next>=1.83:phase=Phase.CLOSE
	overload=anomaly==2 and next>=3.1 and next<4.9
	return next
