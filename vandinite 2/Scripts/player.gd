extends CharacterBody2D
@onready var interaction_area: Area2D = $SwordHitbox
var is_attacking = false
@export var speed = 300.0
var jump_velocity = -350.0
@export var jump_cut_multiplier = 0.3
var health = 99
@onready var animated_sprite = $AnimatedSprite2D
var GRAVITY = 600
var coyote_time = 0.15
var coyote_timer = 0.0
var jump_buffer_time = 0.15
var jump_buffer_timer = 0.0
var face = "right"
# Jump physics
@export var fall_gravity_multiplier = 1.5
@export var jump_hold_gravity_multiplier = 0.7
@export var apex_gravity_multiplier = 0.5
@export var apex_velocity_threshold = 50.0

@onready var sword_hitbox: Area2D = $SwordHitbox

var sword_hitbox_active = false
var hit_objects = []
var has_hit_something_this_swing = false


# THING TO ADD:
# A check to see if the player is holding the UP key, and if so, set face = "up", and the same for if the player is holding down. That way the sword hitbox will move to those locations

func update_sword_hitbox_position():
	match face:
		"right":
			sword_hitbox.position = Vector2(25, 0)
		"left":
			sword_hitbox.position = Vector2(-25, 0)
		"up":
			sword_hitbox.position = Vector2(0, -25)
		"down":
			sword_hitbox.position = Vector2(0, 25)
func activate_sword_hitbox():
	if sword_hitbox_active:
		return
	if has_hit_something_this_swing:
		return
	sword_hitbox_active = true
	hit_objects.clear() # add or delete this until working
	sword_hitbox.set_deferred("monitoring", true)
	print("sword activated")
	
func deactivate_sword_hitbox():
	sword_hitbox_active = false
	sword_hitbox.set_deferred("monitoring", false)
	print("sword deactivated")
	

func _on_animation_frame_changed():
	if animated_sprite.animation == "attack_right_left_still":
		if animated_sprite.frame >= 2 and animated_sprite.frame <= 5:
			if not has_hit_something_this_swing:
				activate_sword_hitbox()
			else:
				deactivate_sword_hitbox()

func _ready():
	animated_sprite.frame_changed.connect(_on_animation_frame_changed)

func activate_interaction():
	interaction_area.monitoring = true

func deactivate_interaction():
	interaction_area.monitoring = false
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		var gravity_multiplier = 1.0
		
		#Falling
		if velocity.y > 0:
			gravity_multiplier = fall_gravity_multiplier
		#near jump apex
		elif abs(velocity.y) < apex_velocity_threshold:
			gravity_multiplier = apex_gravity_multiplier
		#rising while holding jump
		elif Input.is_action_just_pressed("jump"):
			gravity_multiplier = jump_hold_gravity_multiplier
		velocity.y += get_gravity().y * gravity_multiplier * delta
		
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta

	# Handle jump.
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = jump_velocity
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= jump_cut_multiplier
	if Input.is_action_just_pressed("attack") and not is_attacking:
		is_attacking = true
		has_hit_something_this_swing = false
		update_sword_hitbox_position()
		animated_sprite.play("attack_right_left_still")
	
	# Get the input direction (-1, 0, or 1)
	var direction := Input.get_axis("move_left", "move_right")
	
	if direction > 0:
		face = "right"
		animated_sprite.flip_h = false
	elif direction < 0:
		face = "left"
		animated_sprite.flip_h = true
	if not is_attacking:
		if is_on_floor():
			if direction == 0:
				animated_sprite.play("idle_right_left")
			else:
				animated_sprite.play("move_right_left")
		else:
			animated_sprite.play("jump_right_left")

	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	move_and_slide()


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "attack_right_left_still":
		deactivate_sword_hitbox()
		is_attacking = false


func _on_sword_hitbox_body_entered(body: Node2D) -> void:
	print("swordstufgf")
	if not sword_hitbox_active:
		return
	if body in hit_objects:
		return
	if has_hit_something_this_swing:
		return
	hit_objects.append(body)
	if body.has_method("interact"):
		print("sword hit:", body.name)
		has_hit_something_this_swing = true
		body.interact()
