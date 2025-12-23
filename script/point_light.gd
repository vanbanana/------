extends PointLight2D

# ⚙️ 门口灯配置（沉稳不常闪）
@export var base_energy = 1.0
@export var subtle_flicker_strength = 0.02  # 几乎看不见的微波动
@export var rare_flicker_chance = 0.004      
@export var rare_flicker_intensity = 0.35    # 偶尔明显暗一下
@export var rare_flicker_duration = 0.08     # 闪烁持续时间

var time = 0.0
var is_flickering = false

func _process(delta):
	time += delta
	
	# 1️⃣ 日常极微弱波动（几乎看不出来）
	var flicker = 1.0 + sin(time * 1.5) * subtle_flicker_strength
	
	# 2️⃣ 偶尔明显闪烁（低概率）
	if not is_flickering and randf() < rare_flicker_chance:
		_trigger_rare_flicker()
	
	energy = base_energy * flicker

func _trigger_rare_flicker():
	is_flickering = true
	
	var tween = create_tween()
	# 快速暗一下
	tween.tween_property(self, "energy", base_energy * (1.0 - rare_flicker_intensity), rare_flicker_duration)
	# 恢复
	tween.tween_property(self, "energy", base_energy, rare_flicker_duration)
	
	tween.finished.connect(func(): is_flickering = false)
	print("🏮 门口灯闪烁 - 时间: %.2f" % Time.get_unix_time_from_system())
