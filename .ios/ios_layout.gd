extends RefCounted

# Mirror the larger inset on each axis so the crosshair stays on the camera axis.
static func centered_size(canvas: Vector2, window: Vector2i, safe: Rect2i) -> Vector2:
	if not safe.has_area() or window.x <= 0 or window.y <= 0:
		return canvas
	var margin := safe.position.max(window - safe.end).max(Vector2i.ZERO)
	var usable := window - margin * 2
	if usable.x <= 0 or usable.y <= 0:
		return canvas
	return canvas * Vector2(usable) / Vector2(window)
