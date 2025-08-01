extends CanvasLayer

@onready var animations = $Fade

func _ready() -> void:
	GlobalSignal.connect("entered_shadow", on_shadow_entered)
	GlobalSignal.connect("exited_shadow", on_shadow_exited)
	animations.play("Hide All")

func on_shadow_entered():
	print("FADING IN")
	$"Shadow Enter".play()
	animations.play("Fade In")

func on_shadow_exited():
	print("FADING OUT")
	$"Shadow Enter".stop()
	animations.play("Fade Out")
