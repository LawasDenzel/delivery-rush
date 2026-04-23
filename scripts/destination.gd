extends StaticBody3D

@export var destination_id: String = "dest_1"

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var label: Label3D = $Label3D

var delivered: bool = false


func _ready() -> void:
	if label:
		label.text = "DROPOFF\n" + destination_id


func interact() -> void:
	if delivered:
		return
	if GameManager.try_deliver(destination_id):
		delivered = true
		# Swap the material to green-ish to signal completion
		if mesh and mesh.get_active_material(0):
			var mat: StandardMaterial3D = mesh.get_active_material(0).duplicate()
			mat.albedo_color = Color(0.2, 0.9, 0.3)
			mesh.set_surface_override_material(0, mat)
		if label:
			label.text = "DELIVERED ✓"
