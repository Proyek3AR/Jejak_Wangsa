extends Control

@onready var popup_backdrop: ColorRect = %PopupBackdrop
@onready var popup_panel: PanelContainer = %PopupMateri
@onready var lbl_popup_tag: Label = %LblPopupTag
@onready var lbl_popup_judul: Label = %LblPopupJudul
@onready var lbl_popup_isi: Label = %LblPopupIsi

@onready var header_card: PanelContainer = %HeaderCard
@onready var m1: PanelContainer = %M1
@onready var m2: PanelContainer = %M2
@onready var m3: PanelContainer = %M3
@onready var m4: PanelContainer = %M4
@onready var m5: PanelContainer = %M5


func _ready() -> void:
	popup_backdrop.visible = false
	popup_panel.visible = false
	_animasi_masuk_berurutan()


func _animasi_masuk_berurutan() -> void:
	var daftar := [header_card, m1, m2, m3, m4, m5]
	var jeda := 0.0
	for kartu in daftar:
		kartu.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(kartu, "modulate:a", 1.0, 0.32).set_delay(jeda).set_trans(Tween.TRANS_SINE)
		jeda += 0.07


func _buka_ringkasan(tag: String, judul: String, isi: String) -> void:
	lbl_popup_tag.text = tag
	lbl_popup_judul.text = judul
	lbl_popup_isi.text = isi
	popup_backdrop.visible = true
	popup_panel.visible = true
	popup_panel.pivot_offset = popup_panel.size * 0.5
	popup_panel.scale = Vector2(0.88, 0.88)
	popup_panel.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(popup_panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(popup_panel, "modulate:a", 1.0, 0.2)


func _on_btn_modul_1_pressed() -> void:
	_buka_ringkasan(
		"MODUL 01 • PENGANTAR",
		"Pengantar Sumber Sejarah & Bukti Kuno",
		"Sumber sejarah primer berupa artefak dan prasasti menjadi bukti langsung kehidupan masyarakat masa lampau.\n\nDi Jawa Barat, peninggalan Hindu-Buddha terawal tercatat dalam prasasti batu bertuliskan aksara Pallawa dan bahasa Sanskerta dari Abad V Masehi."
	)


func _on_btn_modul_2_pressed() -> void:
	if ResourceLoader.exists("res://DetailPrasasti.tscn"):
		get_tree().change_scene_to_file("res://DetailPrasasti.tscn")


func _on_btn_modul_3_pressed() -> void:
	if ResourceLoader.exists("res://ARCamera.tscn"):
		get_tree().change_scene_to_file("res://ARCamera.tscn")


func _on_btn_modul_4_pressed() -> void:
	_buka_ringkasan(
		"MODUL 04 • STUDI KASUS",
		"Perbandingan Tarumanagara & Candi Cangkuang",
		"• Tarumanagara (Abad V M): Menonjol dalam rekayasa tata air (Sungai Candrabhaga & Gomati sepanjang 6.122 busur) serta prasasti batu beraksara Pallawa.\n\n• Candi Cangkuang (Abad VIII M): Menonjol dalam arsitektur candi batu andesit dan akulturasi harmonis dengan tradisi Islam abad ke-17."
	)


func _on_btn_modul_5_pressed() -> void:
	if ResourceLoader.exists("res://Kuis.tscn"):
		get_tree().change_scene_to_file("res://Kuis.tscn")


func _on_btn_tutup_popup_pressed() -> void:
	popup_backdrop.visible = false
	popup_panel.visible = false


func _on_btn_kembali_pressed() -> void:
	if ResourceLoader.exists("res://Home.tscn"):
		get_tree().change_scene_to_file("res://Home.tscn")
	elif ResourceLoader.exists("res://Home (1).tscn"):
		get_tree().change_scene_to_file("res://Home (1).tscn")
