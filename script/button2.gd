extends Area2D

# 按钮动画速度（秒）
@export var button_fade_duration = 0.3

# 转场黑屏速度（秒）
@export var screen_fade_duration = 0.5

# 目标场景路径
@export_file("*.tscn") var next_scene_path: String

@onready var animated_sprite = $AnimatedSprite2D
@onready var black_screen = $CanvasLayer/BlackScreen

var is_fading = false
var player_in_range = false

func _ready():
	animated_sprite.modulate.a = 0
	animated_sprite.stop()
	black_screen.color.a = 0
	print("🎭 系统已就绪")

func _process(delta):
	if player_in_range and Input.is_action_just_pressed("interact"):
		if not is_fading and not next_scene_path.is_empty():
			print("🎬 开始转场...")
			_start_transition()

func _on_body_entered(body):
	if body.is_in_group('Player'):
		player_in_range = true
		_fade_button(1.0, true)

func _on_body_exited(body):
	if body.is_in_group('Player'):
		player_in_range = false
		_fade_button(0.0, false)

# 按钮动画 - 使用 button_fade_duration
func _fade_button(target_alpha: float, should_play: bool):
	if is_fading: return
	is_fading = true
	
	var tween = create_tween()
	tween.tween_property(
		animated_sprite, 
		"modulate:a", 
		target_alpha, 
		button_fade_duration  # ← 按钮专用速度
	)
	
	tween.finished.connect(_on_button_fade_done.bind(should_play))

func _on_button_fade_done(should_play: bool):
	is_fading = false
	if should_play:
		animated_sprite.play()
	else:
		animated_sprite.stop()

# 转场动画 - 使用 screen_fade_duration
func _start_transition():
	if is_fading or next_scene_path.is_empty():
		print("⚠️ 转场被阻止")
		return
	
	is_fading = true
	
	black_screen.color.a = 0  # 重置
	
	print("⏳ 黑屏淡入...")
	var tween = create_tween()
	tween.tween_property(
		black_screen, 
		"color:a", 
		1.0, 
		screen_fade_duration  # ← 黑屏专用速度
	)
	
	await tween.finished
	print("⏩ 切换场景...")
	get_tree().change_scene_to_file(next_scene_path)
