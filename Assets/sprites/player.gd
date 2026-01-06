extends CharacterBody3D

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D

var direction: Vector2 = Vector2.ZERO
var speed: float = 6.0
var last_dir: Vector2 = Vector2.DOWN

func _ready():
	sprite.play("Idle Down")

func _physics_process(delta):
	# 1. Get input (still 2D logic)
	direction = Input.get_vector("Left", "Right", "Up", "Down")

	if direction != Vector2.ZERO:
		last_dir = direction

	# 2. Convert 2D input to 3D movement (X/Z plane)
	var move_dir := Vector3(direction.x, 0.0, direction.y)

	velocity.x = move_dir.x * speed
	velocity.z = move_dir.z * speed

	move_and_slide()

	# 3. ANIMATIONS (same logic as before)
	if direction != Vector2.ZERO:
		if abs(direction.x) > abs(direction.y):
			# Horizontal movement
			sprite.play("Walk Sides")
			sprite.flip_h = direction.x < 0

		elif direction.y > 0:
			sprite.play("Walk Down")
			sprite.flip_h = false

		elif direction.y < 0:
			sprite.play("Walk Up")
			sprite.flip_h = false

	# 4. IDLE
	else:
		if abs(last_dir.x) > abs(last_dir.y):
			sprite.play("Idle Sides")
			sprite.flip_h = last_dir.x < 0

		elif last_dir.y > 0:
			sprite.play("Idle Down")
			sprite.flip_h = false

		else:
			sprite.play("Idle Up")
			sprite.flip_h = false
