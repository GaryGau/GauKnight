extends CharacterBody2D   # 使用 Godot 內建的 2D 角色物理控制節點

#動畫相關變數
@onready var animater : AnimatedSprite2D = $AnimatedSprite2D
var locked: bool = false   # 動畫鎖定狀態
var now_attack_left = 0

#移動相關變數
@export var speed = 500#速度設置

#跳躍相關變數

@export var jump_velocity := 3000.0
@export var gravity := 10000
@export var max_jumps := 2           # 可跳幾段（2 = 二段跳）
var jumps_left := 0                  # 剩餘可跳次數

#攻擊相關變數
@export var move_velocity := 1000
@export var max_attacks := 3
var attacks_left := 0
var is_crouching := false

#蹲下與立正的碰撞箱
@onready var shape_stand = $CollisionShape2D_Standing
@onready var shape_crouch = $CollisionShape2D_Crouching

#計分用變數
@export var score_label: Label
var score: int = 0

var is_game_over := false

func _ready() -> void:
	jumps_left = max_jumps
	attacks_left = max_attacks
	update_score(0)   # 初始化顯示


func _physics_process(delta: float) -> void:
	if not is_game_over:
		#蹲下改變碰撞箱
		if Input.is_action_pressed("down"):   # 蹲下按鍵
			shape_stand.disabled = true
			shape_crouch.disabled = false

		else:
			shape_stand.disabled = false
			shape_crouch.disabled = true
		
		#基本控制角色移動/蹲下數值改變
		#蹲下位移、減速
		if Input.is_action_pressed("down"):   # 蹲下按鍵
			var speed2 = 0.1*speed
			if Input.is_action_pressed("right"):
				velocity = Vector2(1,0)*speed2
			elif  Input.is_action_pressed("left"):
				velocity = Vector2(-1,0)*speed2
			else:
				velocity = Vector2.ZERO
		#普通位移空置	
		elif play_YN():
			
			if Input.is_action_pressed("right"):
				velocity = Vector2(1,0)*speed
				
			elif  Input.is_action_pressed("left"):
				velocity = Vector2(-1,0)*speed
			else:
				velocity = Vector2.ZERO
			
		else:
			velocity = Vector2.ZERO
						
		# 重力
		if !is_on_floor():
			velocity.y += gravity * delta
		elif Input.is_action_just_pressed("down"):
			var gravity2 = 1.5*gravity
			velocity.y += gravity2 * delta
		# 落地時加速，並重置可跳次數
		if is_on_floor():
			jumps_left = max_jumps

		# 跳：只要還有次數就能跳（包含空中）
		if jumps_left > 0:
			if Input.is_action_just_pressed("jump"):
				velocity.y = -jump_velocity
				jumps_left -= 1
			elif Input.is_action_just_pressed("attack") and !is_on_floor():
				velocity.y = -jump_velocity
				jumps_left -= 2
		
		#在上一次的動作時間內，每按一次左鍵，attakcs_left-1
		if Input.is_action_just_pressed("attack") and is_on_floor() and attacks_left > 0:
			if attacks_left == 3:
				attacks_left -= 1
			elif attacks_left < 3 and !play_YN():
				attacks_left -= 1
		

		if attacks_left == 1:
			if Input.is_action_pressed("left"):
				velocity.x = -move_velocity
			else:
				velocity.x = move_velocity	
			
			
		#動畫
		
		if play_YN():

			#如果上次的attack_left == 新的attacks_left，則刷新attack_left 
			if now_attack_left == attacks_left:
				attacks_left = max_attacks
				now_attack_left = 0
			
			if shape_stand.disabled:
				animater.play("jump")
			elif is_on_floor():
				#if  is_on_floor():
					#如果角色沒有移動，播放停止動畫
					
				if velocity == Vector2.ZERO and attacks_left == 3:
					animater.play("idle")
						
				#分段攻擊動畫與位移
				elif attacks_left == 2:
					animater.play("attack1")
					lock_for_seconds(0.2)
					now_attack_left = attacks_left
				elif attacks_left == 1:
					animater.play("attack2")
					lock_for_seconds(0.3)
					now_attack_left = attacks_left				
				elif attacks_left == 0:
					velocity.y = -jump_velocity
					animater.play("jump_attack")
					lock_for_seconds(1.07)
					attacks_left = max_attacks
					now_attack_left = 0
				#否則播放奔跑動畫	
				else:
					animater.play("run")
										
			else:
				if Input.is_action_just_pressed("attack"):
					animater.play("jump_attack")
					lock_for_seconds(1.07)
				elif jumps_left == 0 or jumps_left == 1:
					animater.play("jump")
		
		#蹲下位移
		if Input.is_action_pressed("down"):   # 蹲下按鍵
			if Input.is_action_pressed("right"):
				if !is_crouching and play_YN():
					velocity.x = 5000
					is_crouching = true
					lock_for_seconds(0.3)				
			elif Input.is_action_pressed("left"):
				if !is_crouching and play_YN():
					velocity.x = -5000
					is_crouching = true
					lock_for_seconds(0.3)
					
		#蹲下與否布林值回復
		if !Input.is_action_pressed("down"):
			is_crouching = false


		move_and_slide()   # 這行會移動角色並處理碰撞
	
	
func play_YN() -> bool:
	if locked:
		return false   # 鎖定中 → 不允許播放
	return true        # 沒鎖定 → 允許

func lock_for_seconds(sec: float) -> void:
	locked = true
	await get_tree().create_timer(sec).timeout
	locked = false
	
func game_over():
	is_game_over = true
	animater.play("game_over")
	await get_tree().create_timer(3).timeout
	get_tree().reload_current_scene()

func add_score(points: int):
	score += points
	update_score(score)

func update_score(new_score: int):
	score_label.text = "Score: " + str(new_score)
