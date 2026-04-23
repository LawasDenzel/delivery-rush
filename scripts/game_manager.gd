extends Node

# Game state signals
signal score_changed(new_score: int)
signal time_changed(time_left: float)
signal delivery_count_changed(completed: int, total: int)
signal current_objective_changed(text: String)
signal game_won()
signal game_lost()

enum GameState { PLAYING, WON, LOST }

@export var time_limit: float = 180.0  # 3 minutes
@export var score_per_delivery: int = 100
@export var time_bonus_multiplier: int = 5  # bonus per second remaining on delivery

var current_state: GameState = GameState.PLAYING
var score: int = 0
var time_left: float = 0.0
var deliveries_completed: int = 0
var total_deliveries: int = 0

# Held package info - null if nothing picked up
var held_package_id: String = ""
var held_package_target: String = ""


func _ready() -> void:
	reset_game()


func _process(delta: float) -> void:
	if current_state != GameState.PLAYING:
		return
	time_left -= delta
	time_changed.emit(time_left)
	if time_left <= 0.0:
		time_left = 0.0
		_end_game(false)


func reset_game() -> void:
	current_state = GameState.PLAYING
	score = 0
	time_left = time_limit
	deliveries_completed = 0
	held_package_id = ""
	held_package_target = ""
	score_changed.emit(score)
	time_changed.emit(time_left)
	current_objective_changed.emit("Find a package to pick up (press E)")


func register_total_deliveries(count: int) -> void:
	total_deliveries = count
	delivery_count_changed.emit(deliveries_completed, total_deliveries)


func pickup_package(package_id: String, target_id: String) -> bool:
	if current_state != GameState.PLAYING:
		return false
	if held_package_id != "":
		return false  # already holding one
	held_package_id = package_id
	held_package_target = target_id
	current_objective_changed.emit("Deliver the package to: " + target_id)
	return true


func try_deliver(destination_id: String) -> bool:
	if current_state != GameState.PLAYING:
		return false
	if held_package_id == "":
		return false
	if destination_id != held_package_target:
		return false

	# Successful delivery
	var time_bonus: int = int(time_left) * time_bonus_multiplier
	score += score_per_delivery + time_bonus
	deliveries_completed += 1
	held_package_id = ""
	held_package_target = ""

	score_changed.emit(score)
	delivery_count_changed.emit(deliveries_completed, total_deliveries)

	if deliveries_completed >= total_deliveries:
		_end_game(true)
	else:
		current_objective_changed.emit("Find the next package to pick up (press E)")
	return true


func _end_game(won: bool) -> void:
	if won:
		current_state = GameState.WON
		# Final time bonus for remaining seconds
		score += int(time_left) * time_bonus_multiplier
		score_changed.emit(score)
		game_won.emit()
	else:
		current_state = GameState.LOST
		game_lost.emit()
