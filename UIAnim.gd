extends Node

var _urutan_kartu := 0
var _waktu_back_terakhir := 0


func _ready() -> void:
	# Cegah tombol Back bawaan HP Android langsung menutup APK
	get_tree().quit_on_go_back = false
	get_tree().node_added.connect(_on_node_added)
	if get_tree().current_scene != null:
		_pasang_animasi_rekursif(get_tree().current_scene)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_tangani_tombol_back_android()


func _tangani_tombol_back_android() -> void:
	DisplayServer.tts_stop()
	var scene_sekarang := get_tree().current_scene
	if scene_sekarang == null:
		return

	var path_scene := scene_sekarang.scene_file_path.to_lower()
	var nama_scene := scene_sekarang.name.to_lower()
	var sedang_di_home := path_scene.contains("home") or nama_scene.begins_with("home")

	if not sedang_di_home:
		# Kembali ke Beranda jika sedang di halaman lain
		if ResourceLoader.exists("res://Home.tscn"):
			get_tree().change_scene_to_file("res://Home.tscn")
		elif ResourceLoader.exists("res://Home (1).tscn"):
			get_tree().change_scene_to_file("res://Home (1).tscn")
	else:
		# Di Beranda: tekan tombol Back 2 kali dalam 2 detik untuk keluar aplikasi
		var sekarang := Time.get_ticks_msec()
		if sekarang - _waktu_back_terakhir <= 2000:
			get_tree().quit()
		else:
			_waktu_back_terakhir = sekarang


func _on_node_added(node: Node) -> void:
	if node is Control:
		_perbesar_font_otomatis(node)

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


func _hitung_ukuran_baru(uk_lama: int) -> int:
	if uk_lama <= 0 or uk_lama >= 35:
		return uk_lama
	if uk_lama <= 14:
		return uk_lama + 3
	if uk_lama <= 22:
		return int(round(float(uk_lama) * 1.22))
	return int(round(float(uk_lama) * 1.12))


func _perbesar_font_otomatis(ctrl: Control) -> void:
	if ctrl.has_meta("font_diperbesar"):
		return

	if ctrl is Label or ctrl is Button or ctrl is LineEdit:
		ctrl.set_meta("font_diperbesar", true)
		var uk_lama: int = ctrl.get_theme_font_size("font_size")
		var uk_baru: int = _hitung_ukuran_baru(uk_lama)
		if uk_baru != uk_lama:
			ctrl.add_theme_font_size_override("font_size", uk_baru)
	elif ctrl is RichTextLabel:
		ctrl.set_meta("font_diperbesar", true)
		for tipe in ["normal_font_size", "bold_font_size", "italics_font_size"]:
			var uk_lama: int = ctrl.get_theme_font_size(tipe)
			var uk_baru: int = _hitung_ukuran_baru(uk_lama)
			if uk_baru != uk_lama:
				ctrl.add_theme_font_size_override(tipe, uk_baru)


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
