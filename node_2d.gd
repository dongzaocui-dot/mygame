extends Node2D

var px = 300.0
var enemies = []
var score = 0.0
var alive = true
var t = 0.0
var trail = [] # 用来记录拖尾的位置

func _process(delta):
	var s = get_viewport_rect().size
	if alive:
		px = clamp(get_global_mouse_position().x, 20, s.x - 20)
		
		# 记录拖尾位置
		trail.append(Vector2(px, s.y - 40))
		if trail.size() > 8:
			trail.pop_front()
			
		t += delta
		score += delta
		if t > 0.4:
			t = 0
			enemies.append(Vector2(randf_range(20, s.x - 20), -20))
		var keep = []
		for e in enemies:
			e.y += (250 + score * 8) * delta
			if abs(e.x - px) < 30 and abs(e.y - (s.y - 40)) < 30:
				alive = false
			if e.y < s.y + 30:
				keep.append(e)
		enemies = keep
	else:
		trail.clear() # 死亡后清空拖尾
		
	queue_redraw()

func _input(event):
	if not alive and event is InputEventMouseButton and event.pressed:
		enemies.clear()
		trail.clear() # 重开时清空拖尾
		score = 0
		alive = true

func _draw():
	var s = get_viewport_rect().size
	
	# 画拖尾（放在画玩家前面）
	for i in range(trail.size()):
		var alpha = i / float(trail.size()) # 越往前越透明
		var trail_y = trail[i].y + (trail.size() - i) * 4 # 稍微往下偏移形成残影
		draw_rect(Rect2(trail[i].x - 15, trail_y, 30, 20), Color(0, 1, 1, alpha * 0.4))
		
	# 画玩家
	draw_rect(Rect2(px - 20, s.y - 60, 40, 40), Color.CYAN)
	
	# 画敌人
	for e in enemies:
		draw_rect(Rect2(e.x - 20, e.y - 20, 40, 40), Color.RED)
		
	var f = ThemeDB.fallback_font
	draw_string(f, Vector2(20, 40), "Score: %d" % score)
	if not alive:
		draw_string(f, Vector2(s.x / 2 - 150, s.y / 2), "Game Over - tap to restart")
func _ready():
	# 开启全局发光特效
	var env = WorldEnvironment.new()
	var environment = Environment.new()
	environment.background_mode = Environment.BG_CANVAS
	environment.glow_enabled = true
	environment.glow_intensity = 1.5 # 发光强度
	env.environment = environment
	add_child(env)
	
	# 顺手把背景改成深邃的深蓝色
	RenderingServer.set_default_clear_color(Color(0.05, 0.05, 0.1))