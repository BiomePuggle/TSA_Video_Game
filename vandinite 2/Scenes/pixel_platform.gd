
extends AnimatableBody2D

@export_file("*.tscn") var replacement_scene_path: String



func interact():
	print("--- Platform hit ---")

	if replacement_scene_path.is_empty():
		print("ERROR: Replacement scene path is empty!")
		return

	print("Loading: ", replacement_scene_path)

	var replacement = load(replacement_scene_path) as PackedScene

	if replacement == null:
		print("ERROR: Could not load replacement scene!")
		return

	print("Replacement scene loaded successfully!")

	# Save the original platform's information
	var old_position = global_position
	var old_parent = get_parent()

	# Create the replacement platform
	var new_platform = replacement.instantiate()

	# Add and position the replacement
	old_parent.add_child.call_deferred(new_platform)
	new_platform.set_deferred("global_position", old_position)

	# Remove the original platform safely
	queue_free()

	print("Platform replacement scheduled!")
