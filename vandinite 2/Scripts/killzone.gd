extends Area2D
@onready var timer = $Timer
@onready var player = $/root/DemoRoom/Player #works somehow ong

func _on_body_entered(_body: CharacterBody2D) -> void:
	print("You died!")
	player.health -= 5
	print(player.health)
	timer.start()

func _on_timer_timeout() -> void:
	get_tree().reload_current_scene() #change this to something like respawn at last checkpoint or something, using maker 2Ds. This will be a seperate func that this'll call
	


func respawn_at_checkpoint() -> void:
	pass
