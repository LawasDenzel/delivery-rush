extends CanvasLayer

@onready var time_label: Label = $HUD/TopBar/TimeLabel
@onready var score_label: Label = $HUD/TopBar/ScoreLabel
@onready var delivery_label: Label = $HUD/TopBar/DeliveryLabel
@onready var objective_label: Label = $HUD/ObjectiveLabel
@onready var crosshair: Label = $HUD/Crosshair
@onready var end_panel: Panel = $EndPanel
@onready var end_title: Label = $EndPanel/VBox/Title
@onready var end_score: Label = $EndPanel/VBox/FinalScore
@onready var end_hint: Label = $EndPanel/VBox/Hint


func _ready() -> void:
	end_panel.visible = false
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.time_changed.connect(_on_time_changed)
	GameManager.delivery_count_changed.connect(_on_delivery_count_changed)
	GameManager.current_objective_changed.connect(_on_objective_changed)
	GameManager.game_won.connect(_on_game_won)
	GameManager.game_lost.connect(_on_game_lost)


func _on_score_changed(new_score: int) -> void:
	score_label.text = "Score: %d" % new_score


func _on_time_changed(time_left: float) -> void:
	var minutes: int = int(time_left) / 60
	var seconds: int = int(time_left) % 60
	time_label.text = "Time: %d:%02d" % [minutes, seconds]
	# Red tint when under 15 seconds
	if time_left < 15.0:
		time_label.modulate = Color(1, 0.3, 0.3)
	else:
		time_label.modulate = Color(1, 1, 1)


func _on_delivery_count_changed(completed: int, total: int) -> void:
	delivery_label.text = "Deliveries: %d / %d" % [completed, total]


func _on_objective_changed(text: String) -> void:
	objective_label.text = text


func _on_game_won() -> void:
	_show_end_screen("YOU WIN!", true)


func _on_game_lost() -> void:
	_show_end_screen("TIME'S UP", false)


func _show_end_screen(title: String, won: bool) -> void:
	end_title.text = title
	end_title.modulate = Color(0.3, 1, 0.4) if won else Color(1, 0.4, 0.4)
	end_score.text = "Final Score: %d" % GameManager.score
	end_hint.text = "Press R to restart"
	end_panel.visible = true
	crosshair.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
