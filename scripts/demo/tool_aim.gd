extends RefCounted
## 九宫格只选朝向，目标永远由真实脚底和面前一格推导。
const AXES := {"up":Vector2.UP,"down":Vector2.DOWN,"left":Vector2.LEFT,"right":Vector2.RIGHT}

static func resolve(feet: Vector2, mouse: Vector2, facing: String, cell_size: float = 48.0) -> Dictionary:
	var offset := mouse-feet
	var half := cell_size*0.5
	var inside := absf(offset.x)<=half*3.0 and absf(offset.y)<=half*3.0
	var center := absf(offset.x)<=half and absf(offset.y)<=half
	var direction := facing if AXES.has(facing) else "down"
	if inside and not center:
		if absf(offset.x)>absf(offset.y):
			direction = "right" if offset.x>0.0 else "left"
		else:
			# 完全等距的斜角用纵向；边界包含在九宫格内。
			direction = "down" if offset.y>=0.0 else "up"
	var axis: Vector2 = AXES[direction]
	return {"facing":direction,"axis":axis,"point":feet+axis*cell_size,"inside":inside,"center":center}
