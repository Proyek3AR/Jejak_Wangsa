extends Control

const DATA_SITUS := {
	"cangkuang": {
		"nama": "Candi Cangkuang & Situs Cangkuang",
		"era": "Abad VIII Masehi • Sunda Kuno",
		"lokasi": "Kec. Leles, Kabupaten Garut, Jawa Barat",
		"tag": "Satu-satunya Candi Hindu di Tatar Sunda",
		"ket": "Candi Hindu unik di pulau kecil Situs Cangkuang yang berdampingan harmonis dengan makam Embah Dalem Arief Muhammad.",
		"kategori": "sunda",
		"foto": "foto_cangkuang"
	},
	"ciaruteun": {
		"nama": "Prasasti Ciaruteun",
		"era": "Abad V Masehi • Tarumanagara",
		"lokasi": "Kec. Ciampea, Kabupaten Bogor, Jawa Barat",
		"tag": "Pahatan Telapak Kaki Raja Purnawarman",
		"ket": "Prasasti batu andesit bertuliskan aksara Pallawa dan bahasa Sanskerta yang memuat pahatan sepasang telapak kaki Raja Purnawarman.",
		"kategori": "taruma",
		"foto": "foto_ciaruteun"
	},
	"kebonkopi": {
		"nama": "Prasasti Kebon Kopi I",
		"era": "Abad V Masehi • Tarumanagara",
		"lokasi": "Ciaruteun Ilir, Cibungbulang, Kabupaten Bogor",
		"tag": "Pahatan Tapak Kaki Gajah Airawata",
		"ket": "Dikenal juga sebagai Prasasti Tapak Gajah karena memuat pahatan sepasang telapak kaki gajah tunggangan Raja Purnawarman.",
		"kategori": "taruma",
		"foto": "foto_kebonkopi"
	},
	"tugu": {
		"nama": "Prasasti Tugu",
		"era": "Abad V Masehi • Tarumanagara",
		"lokasi": "Kel. Tugu Selatan, Koja, Jakarta Utara",
		"tag": "Rekayasa Sungai Candrabhaga & Gomati",
		"ket": "Prasasti terpanjang Kerajaan Tarumanagara yang mencatat penggalian saluran air sepanjang 6.122 busur untuk mencegah banjir.",
		"kategori": "taruma",
		"foto": "foto_tugu"
	}
}

var situs_aktif := "cangkuang"
var filter_aktif := "semua"

@onready var lbl_era: Label = %LblEra
@onready var lbl_nama: Label = %LblNama
@onready var lbl_lokasi: Label = %LblLokasi
@onready var lbl_tag_foto: Label = %LblTagFoto
@onready var lbl_ket: Label = %LblKet
@onready var lbl_pin_label: Label = %LblPinLabel
@onready var selected_pill: PanelContainer = %SelectedPill
@onready var site_image: TextureRect = %SiteImage

@onready var btn_semua: Button = %BtnSemua
@onready var btn_taruma: Button = %BtnTaruma
@onready var btn_sunda: Button = %BtnSunda

@onready var pin_cangkuang: Button = %PinCangkuang
@onready var pin_ciaruteun: Button = %PinCiaruteun
@onready var pin_kebonkopi: Button = %PinKebonKopi
@onready var pin_tugu: Button = %PinTugu


func _ready() -> void:
	_pilih_filter("semua")
	$MainVBox/BottomNav/NavHBox/NavPustakaItem/BtnNavPustaka.pressed.connect(func(): get_tree().change_scene_to_file("res://Pustaka.tscn"))
	_pilih_situs("cangkuang")


func _pilih_filter(kode: String) -> void:
	filter_aktif = kode
	btn_semua.button_pressed = (kode == "semua")
	btn_taruma.button_pressed = (kode == "taruma")
	btn_sunda.button_pressed = (kode == "sunda")

	pin_cangkuang.visible = (kode == "semua" or kode == "sunda")
	pin_ciaruteun.visible = (kode == "semua" or kode == "taruma")
	pin_kebonkopi.visible = (kode == "semua" or kode == "taruma")
	pin_tugu.visible = (kode == "semua" or kode == "taruma")

	if kode == "taruma" and DATA_SITUS[situs_aktif]["kategori"] != "taruma":
		_pilih_situs("ciaruteun")
	elif kode == "sunda" and DATA_SITUS[situs_aktif]["kategori"] != "sunda":
		_pilih_situs("cangkuang")


func _pilih_situs(kode: String) -> void:
	situs_aktif = kode
	get_tree().set_meta("situs_aktif", kode)
	var data: Dictionary = DATA_SITUS[kode]
	lbl_era.text = data["era"]
	lbl_nama.text = data["nama"]
	lbl_lokasi.text = data["lokasi"]
	lbl_tag_foto.text = data["tag"]
	lbl_ket.text = data["ket"]
	lbl_pin_label.text = "★ " + data["nama"]

	# Muat otomatis foto situs dari res://assets/ (mendukung .png, .jpg, atau .jpeg)
	var base_path: String = "res://assets/" + data["foto"]
	for ext in [".png", ".jpg", ".jpeg", ".jpe"]:
		if ResourceLoader.exists(base_path + ext):
			site_image.texture = load(base_path + ext)
			break

	# Posisikan badge hitam tepat di atas pin yang dipilih
	var target_pin: Button = pin_cangkuang
	if kode == "ciaruteun":
		target_pin = pin_ciaruteun
	elif kode == "kebonkopi":
		target_pin = pin_kebonkopi
	elif kode == "tugu":
		target_pin = pin_tugu

	var target_x: float = clamp(target_pin.position.x - 95.0, 14.0, 380.0)
	var target_y: float = max(target_pin.position.y - 44.0, 12.0)
	selected_pill.position = Vector2(target_x, target_y)


func _on_btn_semua_pressed() -> void:
	_pilih_filter("semua")


func _on_btn_taruma_pressed() -> void:
	_pilih_filter("taruma")


func _on_btn_sunda_pressed() -> void:
	_pilih_filter("sunda")


func _on_pin_cangkuang_pressed() -> void:
	_pilih_situs("cangkuang")


func _on_pin_ciaruteun_pressed() -> void:
	_pilih_situs("ciaruteun")


func _on_pin_kebonkopi_pressed() -> void:
	_pilih_situs("kebonkopi")


func _on_pin_tugu_pressed() -> void:
	_pilih_situs("tugu")


func _on_btn_rincian_pressed() -> void:
	if ResourceLoader.exists("res://DetailPrasasti.tscn"):
		get_tree().change_scene_to_file("res://DetailPrasasti.tscn")


func _on_btn_mulai_ar_pressed() -> void:
	if ResourceLoader.exists("res://ARCamera.tscn"):
		get_tree().change_scene_to_file("res://ARCamera.tscn")


func _on_btn_kembali_pressed() -> void:
	if ResourceLoader.exists("res://Home.tscn"):
		get_tree().change_scene_to_file("res://Home.tscn")
	elif ResourceLoader.exists("res://Home (1).tscn"):
		get_tree().change_scene_to_file("res://Home (1).tscn")
