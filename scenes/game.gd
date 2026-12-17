extends Node2D

@export var icicles_scene: PackedScene

@onready var player = $Player as CharacterBody2D
@onready var borders = $Borders as Node2D
@onready var score_label := $UI/ScoreLabel as Label
@onready var high_score_label := $UI/HighScoreLabel as Label
@onready var message_label := $UI/MessageLabel as Label


const SPACING := 450.0
const SPAWN_AHEAD := 1500.0
const DESPAWN_BEHIND := 1000.0
const GAP_Y_MIN := 205.0
const GAP_Y_MAX := 345.0

var next_icicle_x = 900
var icicle_scenes: Array[Node2D] = []

var score := 0
var game_over := false
var can_restart := false

func _on_scored():
	score += 1
	score_label.text = str(score)
	Globals.high_score = max(score, Globals.high_score)
	high_score_label.text = str(Globals.high_score)

func _on_player_died():
	game_over = true
	message_label.text = "Santa is dead.\n Space to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	can_restart = true

func spawn_icicles(x: float):
	var icicles = icicles_scene.instantiate() as Node2D
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored)
	add_child(icicles)
	icicle_scenes.push_back(icicles)

func _ready() -> void:
	player.died.connect(_on_player_died)

func _process(_delta: float) -> void:
	borders.position.x = player.position.x

	if player.started and not game_over:
		message_label.hide()

	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	if icicle_scenes.size() > 0 and icicle_scenes[0].position.x < player.position.x - DESPAWN_BEHIND:
		icicle_scenes.pop_front().queue_free()
	
	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()
	
		
