extends Control

@onready var btn_semua: Button = %BtnSemua
@onready var btn_taruma: Button = %BtnTaruma
@onready var btn_sunda: Button = %BtnSunda

@onready var row_abad_4: HBoxContainer = %RowAbad4
@onready var row_abad_5: HBoxContainer = %RowAbad5
@onready var row_abad_8: HBoxContainer = %RowAbad8
@onready var row_abad_17: HBoxContainer = %RowAbad17

@onready var img_ciaruteun: TextureRect = %ImgCiaruteun
@onready var img_kebonkopi: TextureRect = %ImgKebonKopi
@onready var img_tugu: TextureRect = %ImgTugu
@onready var img_cangkuang: TextureRect = %ImgCangkuang


func _ready() -> void:
	_muat_foto(img_ciaruteun, "foto_ciaruteun")
	_muat_foto(img_kebonkopi, "foto_kebonkopi")
	_muat_foto(img_tugu, "foto_tugu")
	_muat_foto(img_cangkuang, "foto_cangkuang")
	_sembunyikan_tombol_tidak_dipakai(self)
	_pilih_filter("semua")
	_aktifkan_touch_scroll(self)
	
func _sembunyikan_tombol_tidak_dipakai(node: Node) -> void:
	for child in node.get_children():
		# Ubah "BtnAR" menjadi "Footer" jika kotak teks bawah mau dihilangkan sekalian
		if child is CanvasItem and (child.name.begins_with("Btn3D") or child.name == "BtnAR"):
			child.visible = false
			continue
		_sembunyikan_tombol_tidak_dipakai(child)


func _aktifkan_touch_scroll(node: Node) -> void:
	if node is ScrollContainer:
		node.mouse_filter = Control.MOUSE_FILTER_PASS
		node.scroll_deadzone = 15
		_atur_mouse_filter_anak_scroll(node)
	for child in node.get_children():
		_aktifkan_touch_scroll(child)


func _atur_mouse_filter_anak_scroll(node: Node) -> void:
	for child in node.get_children():
		if child is ScrollBar or child is ScrollContainer:
			continue
		if child is Control:
			if child is BaseButton or child is LineEdit or child is TextEdit:
				child.mouse_filter = Control.MOUSE_FILTER_PASS
			else:
				child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_atur_mouse_filter_anak_scroll(child)


func _muat_foto(target: TextureRect, nama_file: String) -> void:
	var base_path := "res://assets/" + nama_file
	for ext in [".jpg", ".png", ".jpeg"]:
		if ResourceLoader.exists(base_path + ext):
			target.texture = load(base_path + ext)
			break


func _pilih_filter(kode: String) -> void:
	btn_semua.button_pressed = (kode == "semua")
	btn_taruma.button_pressed = (kode == "taruma")
	btn_sunda.button_pressed = (kode == "sunda")

	row_abad_4.visible = (kode == "semua" or kode == "taruma")
	row_abad_5.visible = (kode == "semua" or kode == "taruma")
	row_abad_8.visible = (kode == "semua" or kode == "sunda")
	row_abad_17.visible = (kode == "semua" or kode == "sunda")

	_animasi_masuk_berurutan()


func _animasi_masuk_berurutan() -> void:
	var daftar := [row_abad_4, row_abad_5, row_abad_8, row_abad_17]
	var jeda := 0.0
	for item in daftar:
		if not item.visible:
			continue
		item.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(item, "modulate:a", 1.0, 0.35).set_delay(jeda).set_trans(Tween.TRANS_SINE)
		jeda += 0.09


func _on_btn_semua_pressed() -> void:
	_pilih_filter("semua")


func _on_btn_taruma_pressed() -> void:
	_pilih_filter("taruma")


func _on_btn_sunda_pressed() -> void:
	_pilih_filter("sunda")


func _on_btn_peta_pressed() -> void:
	if ResourceLoader.exists("res://PetaLiniMasa.tscn"):
		get_tree().change_scene_to_file("res://PetaLiniMasa.tscn")


func _on_btn_kembali_pressed() -> void:
	if ResourceLoader.exists("res://Home.tscn"):
		get_tree().change_scene_to_file("res://Home.tscn")
	elif ResourceLoader.exists("res://Home (1).tscn"):
		get_tree().change_scene_to_file("res://Home (1).tscn")

func _on_btn_3d_viewer_pressed() -> void:
	pass

func _on_btn_ar_pressed() -> void:
	pass
