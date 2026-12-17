extends Node2D

signal scored


func _on_score_area_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		scored.emit()
