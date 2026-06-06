extends Node2D

@export var image_size: int = 1124
@export var image_position: Vector2 = Vector2(564.5,563.5)

@onready var current_button = $Design1
var directory = "res://output/"
var currentfile = ""
var color = false

@export var other_scene:PackedScene = preload("res://Main.tscn")

func _ready():
	get_viewport().files_dropped.connect(on_files_dropped)
	var savefile = "user://data.txt"
	if FileAccess.open(savefile,FileAccess.READ):
		var file = FileAccess.open(savefile,FileAccess.READ)
		var content = file.get_as_text().split("\n")
		directory = content[0]
		$IndividualButton.current_dir = content[1]
		$UnderPath.current_dir = content[2]
		print(directory)
		file.close()
		
	for node in get_tree().get_nodes_in_group("Design"):
		node.connect("button_down",Callable(self, "design_pressed").bind(node))

var deltatime = 0

func _process(delta):
	if $IndividualButton.visible:
		if $IndividualButton.current_path != currentfile:
			if $IndividualButton.current_file != "":
				currentfile = $IndividualButton.current_path
				var image = Image.load_from_file(currentfile)
				var texture = ImageTexture.create_from_image(image)
				$IndividualButton/CenterContainer/HBoxContainer/preview.texture = texture
				$IndividualButton/CenterContainer/HBoxContainer/preview.scale = Vector2(Vector2(400,400)/texture.get_size())
	if Input.is_action_just_pressed("Fill") and not $Button/name.is_editing():
		var texture = preload("res://test/DuckPower.png")
		for node in get_tree().get_nodes_in_group("Design"):
			if node.sprite.texture == null:
				node.sprite.texture = texture
				node.sprite.scale = Vector2(Vector2(image_size,image_size)/texture.get_size())
	if Input.is_action_just_pressed("switch") and not $Button/name.is_editing():
		get_tree().change_scene_to_packed(other_scene)
	deltatime = delta

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			for node in get_tree().get_nodes_in_group("Design"):
				if node.sprite.texture != null and node.is_hovered():
					node.sprite.scale += Vector2(2,2)*deltatime
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			for node in get_tree().get_nodes_in_group("Design"):
				if node.sprite.texture != null and node.is_hovered():
					node.sprite.scale -= Vector2(2,2)*deltatime


func design_pressed(node):
	if color:
		$ColorPicker.color = node.bg.color
		$ColorPicker2.color = node.gradient.texture.gradient.colors[1]
		current_button = node
		if Input.is_action_just_pressed("Copy"):
			node.gradient.visible = not node.gradient.visible
			color = true
		elif Input.is_action_just_pressed("Delete"):
			node.follow = true
	else:
		if Input.is_action_just_pressed("Delete"):
			node.sprite.texture = null
		elif Input.is_action_just_pressed("Copy"):
			if node.sprite.texture != null:
				fill_in_closest(node.sprite.texture,node.sprite.scale,node.bg.color)
		else:
			$IndividualButton.popup()
			current_button = node

func _on_individual_button_file_selected(path):
	var image = Image.load_from_file(path)
	var texture = ImageTexture.create_from_image(image)
	
	current_button.sprite.texture = texture
	current_button.sprite.scale = Vector2(Vector2(image_size,image_size)/texture.get_size())
	current_button.sprite.position = image_position
	savedata()

func _on_create_pressed():
	$ColorRect.show()
	$Print.hide()
	$Button.hide()
	$setfilepath.hide()
	$ColorPicker.hide()
	color = false
	for node in get_tree().get_nodes_in_group("Hide"):
		node.hide()
	for node in get_tree().get_nodes_in_group("Design"):
		node.flat = true
		if node.sprite.texture == null:
			node.sprite.hide()
			node.bg.hide()
	await get_tree().create_timer(.2).timeout
	# Retrieve the captured image.
	var image = get_viewport().get_texture().get_image()
	# Save the image as a PNG file
	var file_path_png = ProjectSettings.globalize_path(directory + "/" + $Button/name.text + ".png")
	print("filepath:",file_path_png)
	var result_png = image.save_png(file_path_png)
	if result_png == OK:
		print("PNG saved successfully at: ", file_path_png)
	else:
		print("Failed to save PNG. Error code: ", str(result_png))
	# Verify if the file exists
	var png_exists = FileAccess.file_exists(file_path_png)
	print("PNG exists: ", str(png_exists))
	for node in get_tree().get_nodes_in_group("Design"):
		node.flat = false
		node.sprite.show()
		node.bg.show()
	$Button.show()
	$Print.show()
	$setfilepath.show()
	$ColorRect.hide()
	for node in get_tree().get_nodes_in_group("Hide"):
		node.show()
	return

func _on_setfilepath_pressed():
	$Filepath.popup()


func _on_filepath_dir_selected(path):
	print(path)
	directory = path
	savedata()

func savedata():
	var savefile = "user://data.txt"
	if FileAccess.open(savefile,FileAccess.WRITE):
		var file = FileAccess.open(savefile,FileAccess.WRITE)
		file.store_line(directory)
		file.store_line($IndividualButton.current_dir)
		file.store_line($UnderPath.current_dir)
		file.close()

func on_files_dropped(files):
	print(files)
	for file in files:
		var image = Image.load_from_file(file)
		var texture = ImageTexture.create_from_image(image)
		fill_in_closest(texture)

func fill_in_closest(texture,overidescale = Vector2.ZERO,bgcolor = null):
	for node in get_tree().get_nodes_in_group("Design"):
		if node.sprite.texture == null:
			node.sprite.texture = texture
			if bgcolor != null:
				node.prev_sprite = texture
				node.bg.color = bgcolor
			if overidescale == Vector2.ZERO:
				node.sprite.scale = Vector2(Vector2(image_size,image_size)/texture.get_size())
			else:
				node.sprite.scale = overidescale
			return

func _on_print_pressed():
	await _on_create_pressed()
	var file_path_png = ProjectSettings.globalize_path(directory + "/" + $Button/name.text + ".png")
	OS.shell_show_in_file_manager(file_path_png)


func _on_guide_pressed():
	for node in get_tree().get_nodes_in_group("Guidelines"):
		var endcolor = Color.RED
		if node.modulate.a == 1:
			endcolor = Color(1,1,1,0)
		elif node.modulate.a == 0:
			endcolor = Color(1,1,1,1)
		if endcolor == Color.RED:
			return
		create_tween().tween_property(node,"modulate",endcolor,.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _on_under_pressed():
	if $Underlay.texture == null:
		$UnderPath.popup()
	else:
		$Underlay.texture = null


func _on_under_path_file_selected(path):
	var image = Image.load_from_file(path)
	var texture = ImageTexture.create_from_image(image)
	$Underlay.texture = texture
	$Underlay.scale = Vector2(Vector2(2761,3573)/texture.get_size())
	savedata()


func _on_color_pressed():
	color = not color
	$ColorPicker.visible = color
	$ColorPicker2.visible = color


func _on_color_picker_color_changed(chosecolor):
	current_button.bg.color = chosecolor


func _on_color_picker_2_color_changed(chosecolor):
	current_button.gradient.texture.gradient.colors[1] = chosecolor
