extends CharacterBody2D

signal died

const SPEED := 300.0
const GRAVITY := 1500
const FLAP_STRENGTH := -500

@onready var sprite := $Sprite2D as Sprite2D

var started := false
var alive := true

func die():
	alive = false
	died.emit()
	sprite.texture = load("res://explosion.png")
	sprite.scale = Vector2(2, 2)
	await get_tree().create_timer(0.1).timeout
	sprite.visible = false
	
func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		velocity.y = FLAP_STRENGTH
		started = true

	if not alive or not started:
		return

	velocity.x = SPEED
	velocity.y += GRAVITY * delta
	move_and_slide()

	sprite.rotation = clampf(velocity.y / 1000.0, -0.5, 0.8)

	if get_slide_collision_count() > 0:
		die()
