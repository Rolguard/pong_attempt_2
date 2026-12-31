extends HBoxContainer
class_name ActionButtons

@onready var paddle_1: Paddle = $"../../Paddle1"
@onready var paddle_2: Paddle = $"../../Paddle2"

@onready var paddle_1_start_position: Marker2D = $"../../Paddle1StartPosition"
@onready var paddle_2_start_position: Marker2D = $"../../Paddle2StartPosition"

@onready var ball: Ball = $"../../Ball"
@onready var ball_respawn_timer: Timer = $"../../BallRespawnTimer"

@onready var score: Score = %Score

@onready var main: Node = $"../.."

@export var button_cooldown: float = 5.0

signal settings_button_pressed
signal restart_button_pressed
signal two_player_button_pressed
signal ai_button_pressed

func _on_settings_button_pressed() -> void:
	settings_button_pressed.emit()


func _on_restart_button_pressed() -> void:
	restart_button_pressed.emit()


func _on_two_player_button_pressed() -> void:
	two_player_button_pressed.emit()


func _on_ai_button_pressed() -> void:
	ai_button_pressed.emit()
