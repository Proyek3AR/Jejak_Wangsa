extends Control

const DAFTAR_ARTEFAK := [
	{"kode": "ciaruteun", "nama": "Prasasti Ciaruteun (Abad V M)", "kerajaan": "Tarumanagara"},
	{"kode": "cangkuang", "nama": "Candi Cangkuang (Abad VIII M)", "kerajaan": "Garut, Jabar"},
	{"kode": "kebonkopi", "nama": "Prasasti Kebon Kopi I (Abad V M)", "kerajaan": "Tarumanagara"},
	{"kode": "tugu", "nama": "Prasasti Tugu (Abad V M)", "kerajaan": "Tarumanagara"}
]

var indeks_artefak := 0
var audio_aktif := false

@onready var lbl_status_atas: Label = %LblStatusAtas
@onready var lbl_artefak_nama: Label = %LblArtefakNama
@onready var lbl_artefak_kerajaan: Label = %LblArtefakKerajaan
@onready var lbl_status_audio: Label = %LblStatusAudio
@onready var lbl_petunjuk_bawah: Label = %LblPetunjukBawah


func _ready() -> void:
	if get_tree().has_meta("situs_aktif"):
		var kode := str(get_tree().get_meta("situs_aktif"))
		for i in range(DAFTAR_ARTEFAK.size()):
			if DAFTAR_ARTEFAK[i]["kode"] == kode:
				indeks_artefak = i
				break
	_perbarui_info_artefak()


func _perbarui_info_artefak() -> void:
	var item: Dictionary = DAFTAR_ARTEFAK[indeks_artefak]
	lbl_artefak_nama.text = item["nama"]
	lbl_artefak_kerajaan.text = item["kerajaan"]


func _on_btn_audio_pressed() -> void:
	audio_aktif = not audio_aktif
	if audio_aktif:
		lbl_status_audio.text = "Jeda Audio"
		lbl_petunjuk_bawah.text = "Memutar audio narasi untuk " + DAFTAR_ARTEFAK[indeks_artefak]["nama"]
	else:
		lbl_status_audio.text = "Audio Narasi"
		lbl_petunjuk_bawah.text = "Arahkan kamera ke kartu QR untuk memunculkan model 3D"


func _on_btn_reset_pressed() -> void:
	lbl_status_atas.text = "Mencari Kartu Marker / QR..."
	lbl_petunjuk_bawah.text = "Posisi tampilan AR berhasil di-reset"


func _on_btn_pilih_pressed() -> void:
	indeks_artefak = (indeks_artefak + 1) % DAFTAR_ARTEFAK.size()
	_perbarui_info_artefak()
	lbl_petunjuk_bawah.text = "Target dipilih: " + DAFTAR_ARTEFAK[indeks_artefak]["nama"]


func _on_btn_kembali_pressed() -> void:
	if ResourceLoader.exists("res://Home.tscn"):
		get_tree().change_scene_to_file("res://Home.tscn")
	elif ResourceLoader.exists("res://Home (1).tscn"):
		get_tree().change_scene_to_file("res://Home (1).tscn")
