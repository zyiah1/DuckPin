extends Button

@onready var sprite = get_node("ColorRect/Sprite")
@onready var bg = get_node("ColorRect/Background")
@onready var gradient = get_node("ColorRect/Gradient")
var prev_sprite = null
var follow = false

@export var default_sprite_pos = Vector2(564.5,563.5)

func _ready():
	$ColorRect/Gradient.texture = $ColorRect/Gradient.texture.duplicate_deep()

func _process(delta):
	if $ColorRect/Sprite.texture == null:
		$ColorRect/Background.color = Color("fffff868")
		sprite.position = default_sprite_pos
	else:
		if sprite.texture != prev_sprite:
			$ColorRect/Background.color = $ColorRect/Sprite.texture.get_image().get_pixel(0,0)
			prev_sprite = sprite.texture
		if is_hovered():
			var movement = Vector2(Input.get_axis("left","right"),Input.get_axis("up","down"))
			sprite.position += movement*100*delta
	gradient.texture.gradient.colors[0] = bg.color
	if follow:
		$ColorRect/Point.look_at(get_global_mouse_position())
		$ColorRect/Gradient.rotation = $ColorRect/Point.rotation
	if Input.is_action_just_released("Delete"):
		follow = false
