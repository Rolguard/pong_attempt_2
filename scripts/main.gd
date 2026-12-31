extends Node

@export var ball_scene: PackedScene
@onready var ball_start_marker: Marker2D = $BallStartPosition
@onready var ball_respawn_sound: AudioStreamPlayer2D = $BallRespawnSound
@onready var ball_respawn_timer: Timer = $BallRespawnTimer

@onready var score: Score = %Score
@onready var score_sound: AudioStreamPlayer2D = $ScoreSound

@onready var action_buttons: ActionButtons = $VBoxContainer/ActionButtons

@onready var paddle_1: Paddle = $Paddle1
@onready var paddle_2: Paddle = $Paddle2
@onready var paddle_1_start_position: Marker2D = $Paddle1StartPosition
@onready var paddle_2_start_position: Marker2D = $Paddle2StartPosition

var current_ball: Ball

# The main world/level manager scene node should be responsible in my opinion for
# updating the score when the ball has passed the boundary.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_ball = $Ball
	current_ball.position = ball_start_marker.position

func respawn_ball() -> void:
	ball_respawn_sound.play()
	
	var ball_instance: Ball = ball_scene.instantiate()
	current_ball = ball_instance
	ball_instance.global_position = ball_start_marker.position
	add_child(ball_instance)
	
	# We set the ball instance variables and create the tween on the ball instance
	# This way the tween will be deleted when the ball instance is deleted e.g. restart button
	# All the code below up until either the function returns or an await will be run and handled 
	# before handling any signals (e.g. button press of restart button).
	
	ball_instance.modulate = Color.TRANSPARENT
	var initial_velocity: Vector2 = ball_instance.velocity
	
	var fade_in_tween: Tween = ball_instance.create_tween()
	var fade_in_duration: float = 2.0
	fade_in_tween.tween_property(ball_instance, "modulate:a", 1, fade_in_duration)
	
	# Set velocity to 0 until the fade in tween animation completes, so the player can see the ball 
	# before it starts moving in a randomised direction
	ball_instance.velocity = Vector2(0, 0)
	await fade_in_tween.finished
	
	# If the ball is queue freed, e.g. restart button, the fade_in_tween is deleted 
	# and the resource is cleaned up, meaning the finished signal from the fade_in_tween is never emitted. 
	# So the code below will not run and not lead to an error of referencing a freed resource. 
	
	ball_instance.velocity = initial_velocity


func _on_ball_respawn_timer_timeout() -> void:
	print("Ball respawn timer has timed out, attempting to respawn ball...")
	respawn_ball()

func _on_player_1_score_area_body_exited(body: Node2D) -> void:
	if body is Ball:
		score_sound.play()
		score.increment_player_1_score()

func _on_player_2_score_area_body_exited(body: Node2D) -> void:
	if body is Ball:
		score_sound.play()
		score.increment_player_2_score()


func _on_action_buttons_restart_button_pressed() -> void:
	# - Restart: Restart the score of the game and the player 1 and player 2 position. The ball should also disappear, then reappear with existing logic
	
	# TODO: We also need to prevent the player from spamming the refresh button, maybe give it a 5 second cooldown?
	# Disabled state on button, reusing the pressed state?
	# Throttle/debounce
	
	# I need to destroy the existing objects as well
	# And destroy the existing timer?
	
	# Issue where refreshing twice leads to error because the original ball reference has already been queue freed and we are doing it again.
	# I basically need to check if the current scene has a ball rendered and if so queue free it.
	
	# While I could use the simple solution of get_tree().reload_current_scene()
	# I wanted the custom functionality of the ball respawning animation, if we just reload the main scene
	# the ball will just jarringly appear and start moving, instead of having a bit of delay with the ball respawn.
	
	# We need to check is_instance_valid() to ensure that the ball exists in the scene and is not null
	# For example, if the ball goes out of bounds, we have a function in the ball.gd script
	# that calls queue_free on the Ball node, so if the user were to press the refresh button at that point,
	# it would be a double free and cause an error.
	if is_instance_valid(current_ball):
		current_ball.queue_free()
	ball_respawn_timer.stop()
	
	score.reset_score()
	paddle_1.position = paddle_1_start_position.position
	paddle_2.position = paddle_2_start_position.position
	
	respawn_ball()


func _on_action_buttons_settings_button_pressed() -> void:
	pass # Replace with function body.


func _on_action_buttons_ai_button_pressed() -> void:
	pass # Replace with function body.


func _on_action_buttons_two_player_button_pressed() -> void:
	pass # Replace with function body.
