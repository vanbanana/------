extends CharacterBody2D

@export var speed = 200.0
@export var random_turn_interval = 5.0  # 每2秒检查一次是否随机翻转
@export var random_turn_probability = 0.2  # 30%概率中途翻转

var direction = Vector2.RIGHT
var can_move = true

func _ready():
	# 启动随机翻转计时器
	var timer = Timer.new()
	timer.wait_time = random_turn_interval
	timer.autostart = true
	timer.timeout.connect(_on_random_turn_check)
	add_child(timer)

func _physics_process(delta):
	if not can_move:
		velocity = Vector2.ZERO
		return
	
	velocity = direction * speed
	
	var collision = move_and_collide(velocity * delta)
	
	if collision and collision.get_collider().is_in_group("walls"):
		can_move = false
		velocity = Vector2.ZERO
		move_and_collide(collision.get_remainder())
		
		await get_tree().create_timer(0.3).timeout
		
		perform_turn()
		can_move = true

# 随机翻转检查
func _on_random_turn_check():
	# 如果正在移动且随机数小于概率，则翻转
	if can_move and randf() < random_turn_probability:
		can_move = false  # 暂停移动
		
		perform_turn()  # 执行翻转
		
		# 短暂停顿后继续（可选）
		await get_tree().create_timer(0.2).timeout
		can_move = true

# 统一的翻转动作
func perform_turn():
	direction = -direction
	
	$AnimatedSprite2D.flip_h = !$AnimatedSprite2D.flip_h
	$AnimatedSprite2D.play("turn")
