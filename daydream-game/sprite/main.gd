extends Node2D

@export var spear_scene: PackedScene   # 指定 Spear.tscn
@export var spikes_scene: PackedScene   # 指定 Spear.tscn
@export var score := 0
#
#var position_y = [25, 70, 120]
#
#func _ready() -> void:
	#var player = player.instantiate()
	#player.position = Vector2(-64, 67)   # 隨機位置
	#add_child(player)     
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#var wait_time = randf_range(0.5, 1.5)
	#await get_tree().create_timer(wait_time).timeout
#
	#var spear = spear_scene.instantiate()         # 生成一個長矛
	#spear.position = Vector2(0, position_y.pick_random())   # 隨機位置
	#add_child(spear)                               # 加到場景裡



func spear_() -> void:
	var spear_node = spear_scene.instantiate()
	spear_node.position = Vector2(520, randf_range(25,120))
	get_tree().current_scene.add_child(spear_node)
	
func spikes_() -> void:
	var spikes_node = spikes_scene.instantiate()
	spikes_scene.position = Vector2 (520, randf_range(25,120))
	get_tree().current_scene.add_child(spikes_node)
	

func _on_timer_timeout() -> void:
	pass # Replace with function body.
