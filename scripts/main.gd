extends Node3D

@onready var packages_container: Node3D = $Packages


func _ready() -> void:
	# Count how many pickup/delivery pairs exist - use package count
	var total: int = packages_container.get_child_count()
	GameManager.register_total_deliveries(total)
