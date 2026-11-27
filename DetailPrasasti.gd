extends Control

const DATA_PRASASTI := {
	"ciaruteun": {
		"nama_pendek": "Prasasti Ciaruteun",
		"judul": "Prasasti Ciaruteun (Abad V M)",
		"lokasi_singkat": "Ciampea, Bogor",
		"lokasi_lengkap": "Sungai Ciaruteun, Ciampea, Kabupaten Bogor, Jawa Barat",
		"transliterasi": "“vikkrāntasyāvanipateḥ śrīmataḥ pūrṇnavarmmaṇaḥ tārumanagarendrasya viṣṇor-iva padadvayam”",
		"terjemahan": "“Ini adalah sepasang telapak kaki yang seperti kaki Dewa Wisnu, ialah telapak kaki Yang Mulia Purnawarman, raja di negeri Taruma, raja yang gagah berani di dunia.”",
		"penjelasan": "Prasasti batu andesit dari Kerajaan Tarumanagara ini memuat pahatan sepasang telapak kaki Raja Purnawarman yang dilambangkan menyerupai telapak kaki Dewa Wisnu sebagai pelindung rakyat.",
		"chip1": "Makna telapak kaki?",
		"chip2": "Siapa Purnawarman?"
	},
	"kebonkopi": {
		"nama_pendek": "Prasasti Kebon Kopi I",
		"judul": "Prasasti Kebon Kopi I (Abad V M)",
		"lokasi_singkat": "Cibungbulang, Bogor",
		"lokasi_lengkap": "Ciaruteun Ilir, Cibungbulang, Kabupaten Bogor, Jawa Barat",
		"transliterasi": "“jayaviśālasya tārume(ndra)sya ha(st)inaḥ airāvatābhasya vibhātidam padadvayam”",
		"terjemahan": "“Di sini tampak tergambar sepasang telapak kaki yang seperti Airawata, gajah penguasa Taruma yang agung dalam kejayaan.”",
		"penjelasan": "Dikenal juga sebagai Prasasti Tapak Gajah karena memuat pahatan telapak kaki gajah Airawata (kendaraan Dewa Indra), melambangkan kekuatan dan kewibawaan Kerajaan Tarumanagara.",
		"chip1": "Siapa gajah Airawata?",
		"chip2": "Kenapa disebut Tapak Gajah?"
	},
	"tugu": {
		"nama_pendek": "Prasasti Tugu",
		"judul": "Prasasti Tugu (Abad V M)",
		"lokasi_singkat": "Koja, Jakarta Utara",
		"lokasi_lengkap": "Kel. Tugu Selatan, Koja, Jakarta Utara (Wilayah Tarumanagara)",
		"transliterasi": "“...śrīmatā pūrṇṇavarmmaṇā prārabhyā phālgune māse khātā kṛṣṇāṣṭamī tithau...” (5 baris Aksara Pallawa)",
		"terjemahan": "Menceritakan penggalian Sungai Candrabhaga dan Sungai Gomati sepanjang 6.122 busur (±12 km) dalam 21 hari serta pemberian sedekah 1.000 ekor sapi kepada para brahmana.",
		"penjelasan": "Prasasti terpanjang Kerajaan Tarumanagara ini membuktikan kemajuan teknologi tata air kuno untuk mencegah banjir musiman sekaligus mengairi lahan pertanian rakyat.",
		"chip1": "Apa fungsi Sungai Gomati?",
		"chip2": "Berapa panjang salurannya?"
	},
	"cangkuang": {
		"nama_pendek": "Candi Cangkuang",
		"judul": "Candi Cangkuang (Abad VIII M)",
		"lokasi_singkat": "Leles, Garut",
		"lokasi_lengkap": "Pulau Panjang, Situ Cangkuang, Leles, Kabupaten Garut, Jawa Barat",
		"transliterasi": "Arsitektur Candi Hindu (Sunda Kuno): Denah bujur sangkar 4,5 x 4,5 meter, tinggi ±8,5 meter dengan bahan batu andesit.",
		"terjemahan": "Terdiri dari tiga bagian utama: Kaki (Bhurloka), Tubuh (Bhuvarloka), dan Atap (Svarloka) dengan Arca Dewa Siwa di bilik utama.",
		"penjelasan": "Satu-satunya candi Hindu yang masih berdiri di Tatar Sunda, terletak harmonis berdampingan dengan makam penyebar Islam Embah Dalem Arief Muhammad dan Kampung Pulo.",
		"chip1": "Kenapa ada makam Islam?",
		"chip2": "Arti Bhurloka - Svarloka?"
	}
}

var artefak_aktif := "ciaruteun"
var posisi_drag := false
var audio_aktif := false

@onready var model_pivot: Node3D = %ModelPivot
@onready var lbl_judul: Label = %LblJudul
@onready var lbl_lokasi_singkat: Label = %LblLokasiSingkat
@onready var lbl_lokasi_lengkap: Label = %LblLokasiLengkap
@onready var lbl_isi_tab: Label = %LblIsiTab
@onready var btn_play_audio: Button = %BtnPlayAudio
@onready var lbl_audio_sub: Label = %LblAudioSub

@onready var btn_transliterasi: Button = %BtnTransliterasi
@onready var btn_terjemahan: Button = %BtnTerjemahan
@onready var btn_penjelasan: Button = %BtnPenjelasan

@onready var btn_chip_1: Button = $MainVBox/ScrollArea/Margin/VBox/AICard/AIVBox/ChipRow/BtnChip1
@onready var btn_chip_2: Button = $MainVBox/ScrollArea/Margin/VBox/AICard/AIVBox/ChipRow/BtnChip2
@onready var input_tanya_ai: LineEdit = %InputTanyaAI
@onready var lbl_jawaban_ai: Label = %LblJawabanAI


func _ready() -> void:
	if get_tree().has_meta("situs_aktif"):
		var kode := str(get_tree().get_meta("situs_aktif"))
		if DATA_PRASASTI.has(kode):
			artefak_aktif = kode

	var info: Dictionary = DATA_PRASASTI[artefak_aktif]
	lbl_judul.text = info["judul"]
	lbl_lokasi_singkat.text = info["lokasi_singkat"]
	lbl_lokasi_lengkap.text = info["lokasi_lengkap"]
	btn_chip_1.text = info["chip1"]
	btn_chip_2.text = info["chip2"]
	lbl_jawaban_ai.text = "Halo! Ada yang ingin kamu tanyakan tentang %s?" % info["nama_pendek"]

	input_tanya_ai.add_theme_color_override("caret_color", Color(0.29, 0.145, 0.067, 1))
	input_tanya_ai.caret_blink = true

	_pilih_tab("transliterasi")


func _pilih_tab(nama_tab: String) -> void:
	var info: Dictionary = DATA_PRASASTI[artefak_aktif]
	lbl_isi_tab.text = info[nama_tab]
	btn_transliterasi.button_pressed = (nama_tab == "transliterasi")
	btn_terjemahan.button_pressed = (nama_tab == "terjemahan")
	btn_penjelasan.button_pressed = (nama_tab == "penjelasan")


func _on_btn_transliterasi_pressed() -> void:
	_pilih_tab("transliterasi")


func _on_btn_terjemahan_pressed() -> void:
	_pilih_tab("terjemahan")


func _on_btn_penjelasan_pressed() -> void:
	_pilih_tab("penjelasan")


func _on_btn_play_audio_pressed() -> void:
	audio_aktif = not audio_aktif
	if audio_aktif:
		btn_play_audio.text = "❚❚"
		lbl_audio_sub.text = "Sedang memutar narasi..."
	else:
		btn_play_audio.text = "▶"
		lbl_audio_sub.text = "02:14 • Kajian Epigrafi & Sejarah"


func _on_viewer_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		posisi_drag = event.pressed
	elif event is InputEventMouseMotion and posisi_drag:
		model_pivot.rotate_y(event.relative.x * 0.01)
		model_pivot.rotate_x(event.relative.y * 0.01)
	elif event is InputEventScreenDrag:
		model_pivot.rotate_y(event.relative.x * 0.01)
		model_pivot.rotate_x(event.relative.y * 0.01)


func _on_btn_reset_3d_pressed() -> void:
	model_pivot.rotation = Vector3.ZERO


func _kirim_ke_ai(pertanyaan: String) -> void:
	if pertanyaan.is_empty():
		lbl_jawaban_ai.text = "Tulis pertanyaanmu dulu ya, atau klik salah satu pertanyaan cepat di atas."
		return
	var nama: String = DATA_PRASASTI[artefak_aktif]["nama_pendek"]
	# Nanti disambungkan ke HTTPRequest API Gemini Flash (Yasmin) di sini
	lbl_jawaban_ai.text = "Pertanyaan tentang %s (\"%s\") siap dikirim ke Gemini Flash!" % [nama, pertanyaan]


func _on_btn_tanya_ai_pressed() -> void:
	_kirim_ke_ai(input_tanya_ai.text.strip_edges())


func _on_chip_1_pressed() -> void:
	var tanya := btn_chip_1.text
	input_tanya_ai.text = tanya
	_kirim_ke_ai(tanya)


func _on_chip_2_pressed() -> void:
	var tanya := btn_chip_2.text
	input_tanya_ai.text = tanya
	_kirim_ke_ai(tanya)


func _on_btn_buka_ar_pressed() -> void:
	get_tree().set_meta("situs_aktif", artefak_aktif)
	get_tree().change_scene_to_file("res://ARCamera.tscn")


func _on_btn_kembali_pressed() -> void:
	if ResourceLoader.exists("res://Home.tscn"):
		get_tree().change_scene_to_file("res://Home.tscn")
	elif ResourceLoader.exists("res://Home (1).tscn"):
		get_tree().change_scene_to_file("res://Home (1).tscn")
