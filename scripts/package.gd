extends StaticBody3D

@export var package_id: String = "package_1"
@export var target_destination: String = "dest_1"

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var label: Label3D = $Label3D

var picked_up: bool = false


func _ready() -> void:
	if label:
		label.text = "PICKUP\n-> " + target_destination


func interact() -> void:
	if picked_up:
		return
	if GameManager.pickup_package(package_id, target_destination):
		picked_up = true
		visible = false
		# Disable collision so the ray doesn't still target us
		$CollisionShape3D.disabled = true
