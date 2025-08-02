extends CanvasLayer

@export var TIME_TO_BURN := 3

@onready var animations = $Fade

var shadow_entered := false

func _ready() -> void:
	GlobalSignal.connect("entered_shadow", on_shadow_entered)
	GlobalSignal.connect("exited_shadow", on_shadow_exited)
	animations.play("Hide All")

func on_shadow_entered():
	shadow_entered = true
	if self.visible:
		print("FADING OUT")
		$"Initial Burn".stop()
		$"Cont Burn".stop()
		animations.play("Fade Out")

func on_shadow_exited():
	shadow_entered = false
	await wait(TIME_TO_BURN)
	if not shadow_entered and not $Fire.visible:
		print("FADING IN")
		$"Initial Burn".play()
		animations.play("Fade In")
		await $"Initial Burn".finished
		$"Cont Burn".play()

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
