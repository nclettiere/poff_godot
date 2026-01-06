extends Node2D

@onready var start_game_btn = $"Button Manager/Start Game"
@onready var quit_game_btn = $"Button Manager/Quit Game"
@onready var button_sound = get_node_or_null("ButtonSound")
@onready var background_music = get_node_or_null("Main Menu Music")
@onready var screech_sound = get_node_or_null("ScreechSound")

var start_normal_texture
var start_hover_texture
var quit_normal_texture
var quit_hover_texture

var last_hovered_button = null

func _ready():
	# Debug - check if nodes exist
	print("Button Sound: ", button_sound)
	print("Background Music: ", background_music)
	print("Screech Sound: ", screech_sound)
	
	# Store the original textures
	start_normal_texture = start_game_btn.texture_normal
	start_hover_texture = start_game_btn.texture_hover
	quit_normal_texture = quit_game_btn.texture_normal
	quit_hover_texture = quit_game_btn.texture_hover
	
	# Set start button to hover by default
	start_game_btn.texture_normal = start_hover_texture
	last_hovered_button = start_game_btn
	
	# Create fade in from black at start
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 100
	add_child(canvas_layer)
	
	var fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 1)  # Black, fully opaque
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas_layer.add_child(fade)
	
	# Hold black screen for 2 seconds, then fade
	var tween = create_tween()
	tween.tween_interval(2.0)  # Hold black for 2 seconds
	tween.tween_property(fade, "color:a", 0.0, 1.0)  # Fade to transparent over 1 second
	tween.tween_callback(func(): canvas_layer.queue_free())  # Clean up after fade
	
	# Connect hover signals
	start_game_btn.mouse_entered.connect(_on_start_hovered)
	quit_game_btn.mouse_entered.connect(_on_quit_hovered)

func _on_start_hovered():
	# Only play sound if we're switching from a different button
	if last_hovered_button != start_game_btn:
		if button_sound:
			button_sound.play()
	
	# Set start button to hover texture permanently
	start_game_btn.texture_normal = start_hover_texture
	# Reset quit button to normal
	quit_game_btn.texture_normal = quit_normal_texture
	last_hovered_button = start_game_btn

func _on_quit_hovered():
	# Only play sound if we're switching from a different button
	if last_hovered_button != quit_game_btn:
		if button_sound:
			button_sound.play()
	
	# Set quit button to hover texture permanently
	quit_game_btn.texture_normal = quit_hover_texture
	# Reset start button to normal
	start_game_btn.texture_normal = start_normal_texture
	last_hovered_button = quit_game_btn

func _on_start_game_pressed() -> void:
	# Stop background music and play screech
	if background_music:
		background_music.stop()
	if screech_sound:
		screech_sound.play()
	
	# Create white flash
	var flash_layer = CanvasLayer.new()
	flash_layer.layer = 101
	add_child(flash_layer)
	
	var flash = ColorRect.new()
	flash.color = Color(1, 1, 1, 1)  # White, fully opaque
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_layer.add_child(flash)
	
	# Flash quickly then fade out
	var flash_tween = create_tween()
	flash_tween.tween_property(flash, "color:a", 0.0, 0.3)  # Fade out over 0.3 seconds
	flash_tween.tween_callback(func(): flash_layer.queue_free())
	
	# Get the bird animation
	var bird = get_node_or_null("Bird")
	if bird:
		bird.play("Majestic Bird")
	
	# Wait 4 seconds before starting fade
	await get_tree().create_timer(4.0).timeout
	
	# Create a CanvasLayer for UI overlay
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 100  # Make sure it's on top
	add_child(canvas_layer)
	
	# Create fade to black
	var fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 0)  # Start transparent
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas_layer.add_child(fade)
	
	# Animate fade to black
	var tween = create_tween()
	tween.tween_property(fade, "color:a", 1.0, 1.0)  # Fade duration
	tween.tween_interval(2.0)  # Hold black screen for 2 seconds
	tween.tween_callback(func(): get_tree().change_scene_to_file("res://Game.tscn"))

func _on_quit_game_pressed() -> void:
	get_tree().quit()
