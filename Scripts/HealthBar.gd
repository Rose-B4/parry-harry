extends HBoxContainer
class_name HealthBar

## Displays the player's health as a row of hats.
## Full hat = 1 health remaining, empty hat = 1 health lost.

@export var player : Player
@export var fullHatTexture : Texture2D
@export var emptyHatTexture : Texture2D
@export var hatSize : Vector2 = Vector2(64, 64)

var m_hats : Array[TextureRect] = []
var m_lastHealth : int = 0

func _ready() -> void:
	if player == null:
		push_warning("HealthBar has no player assigned")
		return

	# build one hat per point of max health
	for i in player.maxHealth:
		var hat := TextureRect.new()
		hat.custom_minimum_size = hatSize
		hat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hat.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hat.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST # keep the pixel art crisp
		hat.pivot_offset = hatSize / 2.0
		add_child(hat)
		m_hats.append(hat)

	m_lastHealth = player.health
	player.healthChanged.connect(_on_health_changed)
	_refresh(player.health)


func _on_health_changed(newHealth: int) -> void:
	# give each hat that just emptied a little "pop" so the hit reads clearly
	for i in range(newHealth, m_lastHealth):
		if i >= 0 and i < m_hats.size():
			_popHat(m_hats[i])
	m_lastHealth = newHealth
	_refresh(newHealth)


func _refresh(currentHealth: int) -> void:
	for i in m_hats.size():
		m_hats[i].texture = fullHatTexture if i < currentHealth else emptyHatTexture


func _popHat(hat: TextureRect) -> void:
	hat.scale = Vector2(1.4, 1.4)
	var tween := create_tween()
	tween.tween_property(hat, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
