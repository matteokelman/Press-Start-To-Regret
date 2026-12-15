extends CharacterBody2D

@onready var dial = $"../CanvasLayer/Difficulty_Dial_2"
@onready var dialogue = $"../CanvasLayer/DialogueText"

var SPEED = 500.0
const JUMP_VELOCITY = -600.0

var difficulty_level = 0
var difficulty_timer = 0.0
var start_position: Vector2

var intro_timer = 0.0
var game_started = false

var dialogue_timer = 0.0
var dialogue_index = 0
var dialogue_text = ""
var typing_speed = 0.035

func _ready() -> void:
	start_position = global_position
	dialogue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dial.stop()
	dial.animation = "Normal"
	dial.frame = 0
	
	dial.visible = true
	dial.scale = Vector2(5, 5)
	dial.modulate = Color.WHITE
	dial.z_index = 100	

	dialogue.add_theme_font_size_override("font_size", 85)
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD

	show_dialogue("Are you still here playing some brain numbing adrenaline farming game jam slop?")

func _physics_process(delta: float) -> void:

	# Opening dialogue pause
	if not game_started:
		intro_timer += delta

		if intro_timer >= 5.0:
			game_started = true
			show_dialogue("Cause if you want adrenaline, I've got some for ya!")

		update_dialogue(delta)
		return

	# Difficulty timer
	difficulty_timer += delta

	if difficulty_timer >= 5.0:
		difficulty_timer -= 5.0
		difficulty_level += 1
		SPEED += 100
		show_level_dialogue()

	# Difficulty dial
	if difficulty_level >= 11:
		if dial.animation != "Glitch":
			dial.play("Glitch")
	else:
		dial.stop()
		dial.animation = "Normal"
		dial.frame = difficulty_level

	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	velocity.x = SPEED
	move_and_slide()

	# Respawn
	if global_position.y > 1000:
		global_position = start_position
		velocity = Vector2.ZERO

		SPEED = 500.0
		difficulty_level = 0
		difficulty_timer = 0.0

		dial.stop()
		dial.animation = "Normal"
		dial.frame = 0

		show_dialogue("Back already?")

	# Animations
	if not is_on_floor():
		if velocity.y < 0:
			$AnimatedSprite2D.play("Jump")
		else:
			$AnimatedSprite2D.play("Fall")
	else:
		$AnimatedSprite2D.play("Run")

	update_dialogue(delta)


func show_dialogue(message: String) -> void:
	dialogue_text = message
	dialogue_index = 0
	dialogue_timer = 0.0
	dialogue.text = ""


func update_dialogue(delta: float) -> void:
	if dialogue_index >= dialogue_text.length():
		return

	dialogue_timer += delta

	if dialogue_timer >= typing_speed:
		dialogue_timer = 0.0
		dialogue.text += dialogue_text[dialogue_index]
		dialogue_index += 1


func show_level_dialogue() -> void:
	match difficulty_level:
		1:
			show_dialogue("Cause if you want adrenaline, I've got some for ya!")
		2:
			show_dialogue("What's wrong? Bit faster than you expected?")
		3:
			show_dialogue("What's got you fuming, buddy? What's got you raging, dude?")
		4:
			show_dialogue("Did something annoy you? You better learn to cope soon!")
		5:
			show_dialogue("HAHA! WHAT WAS THAT?")
		7:
			show_dialogue("Need a minute? Maybe a little lie down?")
		9:
			show_dialogue("You're getting awfully quiet.")
		10:
			show_dialogue("One more. Just one more.")
		11:
			show_dialogue("YOU ACTUALLY DID IT. YOU BROKE IT.")
