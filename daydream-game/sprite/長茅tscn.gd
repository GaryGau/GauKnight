extends Area2D

@export var speed := -300




# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	position += Vector2(speed, 0)*delta


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		if body.play_YN():
			body.game_over()
		else:
			position += Vector2(100, -100)
			body.add_score(1)
	
