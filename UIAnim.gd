extends Node

var _urutan_kartu := 0


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	if get_tree().current_scene != null:
		_pasang_animasi_rekursif(get_tree().current_scene)


func _on_node_added(node: Node) -> void:
	if node is Control and node.get_parent() == get_tree().root:
		_urutan_kartu = 0
		_animasi_masuk_layar(node)
	elif node is Button:
		_pasang_animasi_tombol(node)
	elif node is PanelContainer and not node.name.begins_with("Popup"):
		_animasi_kartu(node)


func _pasang_animasi_rekursif(node: Node) -> void:
	_on_node_added(node)
	for child in node.get_children():
		_pasang_animasi_rekursif(child)


func _animasi_masuk_layar(layar: Control) -> void:
	var target_y := layar.position.y
	layar.position.y = target_y + 28.0
	layar.modulate.a = 0.0
	var tw := layar.create_tween().set_parallel(true)
	tw.tween_property(layar, "position:y", target_y, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(layar, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE)


func _animasi_kartu(kartu: PanelContainer) -> void:
	if kartu.has_meta("kartu_anim"):
		return
	kartu.set_meta("kartu_anim", true)
	var jeda: float = minf(float(_urutan_kartu) * 0.035, 0.35)
	_urutan_kartu += 1
	kartu.modulate.a = 0.0
	var tw := kartu.create_tween()
	tw.tween_property(kartu, "modulate:a", 1.0, 0.28).set_delay(jeda).set_trans(Tween.TRANS_SINE)


func _pasang_animasi_tombol(btn: Button) -> void:
	if btn.has_meta("anim_terpasang"):
		return
	btn.set_meta("anim_terpasang", true)

	btn.mouse_entered.connect(func():
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(1.02, 1.02), 0.1).set_trans(Tween.TRANS_SINE)
	)

	btn.mouse_exited.connect(func():
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2.ONE, 0.1).set_trans(Tween.TRANS_SINE)
	)

	btn.button_down.connect(func():
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2(0.92, 0.92), 0.07).set_trans(Tween.TRANS_SINE)
	)

	btn.button_up.connect(func():
		btn.pivot_offset = btn.size * 0.5
		var tw := btn.create_tween()
		tw.tween_property(btn, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)
