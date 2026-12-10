extends Control

const JUMLAH_SOAL_KUIS := 10
const MAP_JAWABAN := {"A": 0, "B": 1, "C": 2, "D": 3}

# Soal cadangan jika server backend sedang tidak aktif
var daftar_soal_cadangan := [
	{
		"topik": "Kerajaan Tarumanagara & Candi Cangkuang",
		"pertanyaan": "Candi Cangkuang merupakan peninggalan bersejarah yang unik di Jawa Barat karena memadukan unsur kebudayaan Hindu dan Islam. Di pulau manakah candi ini berada?",
		"pilihan": [
			"Pulau Situ Cangkuang, Leles (Garut, Jawa Barat)",
			"Kepulauan Seribu, Jakarta",
			"Pulau Samosir, Danau Toba",
			"Nusa Penida, Klungkung"
		],
		"jawaban_benar": 0
	},
	{
		"topik": "Kerajaan Tarumanagara",
		"pertanyaan": "Prasasti Ciaruteun di Bogor memuat pahatan sepasang telapak kaki raja yang diibaratkan sebagai telapak kaki Dewa Wisnu. Siapakah nama raja tersebut?",
		"pilihan": [
			"Raja Mulawarman",
			"Raja Purnawarman",
			"Raja Sanjaya",
			"Raja Airlangga"
		],
		"jawaban_benar": 1
	},
	{
		"topik": "Prasasti Tugu",
		"pertanyaan": "Berdasarkan Prasasti Tugu, Raja Purnawarman memerintahkan penggalian Sungai Candrabhaga dan Sungai Gomati sepanjang 6.122 busur. Apa tujuan utama proyek tersebut?",
		"pilihan": [
			"Membangun benteng pertahanan laut",
			"Pengendalian banjir musiman dan saluran irigasi pertanian",
			"Tempat upacara keagamaan kerajaan",
			"Jalur perdagangan khusus kapal asing"
		],
		"jawaban_benar": 1
	}
]

var daftar_soal: Array = []
var indeks_soal := 0
var skor := 0
var jumlah_benar := 0
var pilihan_aktif := -1
var _sedang_memuat := true
var _nama_dikirim := ""
var _posisi_awal_vbox_y := 0.0
var _offset_keyboard_y := 0.0

var http_soal: HTTPRequest
var http_kirim: HTTPRequest

var style_card_normal: StyleBoxFlat
var style_card_active: StyleBoxFlat
var style_badge_normal: StyleBoxFlat
var style_badge_active: StyleBoxFlat

@onready var main_vbox: Control = get_node_or_null("MainVBox")
@onready var lbl_soal_ke: Label = %LblSoalKe
@onready var lbl_skor: Label = %LblSkor
@onready var lbl_persen: Label = %LblPersen
@onready var progress_bar: ProgressBar = %ProgressBar
@onready var lbl_topik: Label = %LblTopik
@onready var lbl_pertanyaan: Label = %LblPertanyaan
@onready var btn_selanjutnya: Button = %BtnSelanjutnya

@onready var quiz_scroll: ScrollContainer = %QuizScroll
@onready var bottom_actions: PanelContainer = %BottomActions
@onready var result_panel: CenterContainer = %ResultPanel
@onready var lbl_skor_akhir: Label = %LblSkorAkhir
@onready var lbl_rincian_benar: Label = %LblRincianBenar
@onready var lbl_predikat: Label = %LblPredikat
@onready var input_nama: LineEdit = %InputNama
@onready var btn_kirim_nilai: Button = %BtnKirimNilai
@onready var lbl_status_kirim: Label = %LblStatusKirim

@onready var kartu_opsi: Array[PanelContainer] = [%CardA, %CardB, %CardC, %CardD]
@onready var badge_opsi: Array[PanelContainer] = [%BadgeA, %BadgeB, %BadgeC, %BadgeD]
@onready var teks_opsi: Array[Label] = [%TxtA, %TxtB, %TxtC, %TxtD]
@onready var radio_opsi: Array[Label] = [%RadioA, %RadioB, %RadioC, %RadioD]


func _ready() -> void:
	_siapkan_style()
	_siapkan_http()
	if main_vbox != null:
		_posisi_awal_vbox_y = main_vbox.position.y
	result_panel.visible = false
	input_nama.add_theme_color_override("caret_color", Color(0.29, 0.145, 0.067, 1))
	input_nama.caret_blink = true
	_muat_soal_dari_api()


func _process(delta: float) -> void:
	# Geser tampilan naik otomatis agar InputNama tidak ketutupan keyboard HP Android
	if main_vbox == null or not result_panel.visible:
		return

	var target_geser := 0.0
	if input_nama.visible and input_nama.has_focus():
		var kb_px := DisplayServer.virtual_keyboard_get_height()
		var vp_h := get_viewport_rect().size.y
		var kb_vp := 0.0
		if kb_px > 0:
			var win_h := maxf(float(DisplayServer.window_get_size().y), 1.0)
			kb_vp = (float(kb_px) / win_h) * vp_h
		elif OS.get_name() == "Android":
			# Fallback jika perangkat Android belum melaporkan tinggi keyboard
			kb_vp = vp_h * 0.36

		if kb_vp > 0.0:
			var batas_aman := vp_h - kb_vp - 96.0
			var posisi_bawah_input := (input_nama.get_global_rect().end.y - _offset_keyboard_y)
			if posisi_bawah_input > batas_aman:
				target_geser = -(posisi_bawah_input - batas_aman)

	_offset_keyboard_y = lerpf(_offset_keyboard_y, target_geser, minf(delta * 12.0, 1.0))
	main_vbox.position.y = _posisi_awal_vbox_y + _offset_keyboard_y


func _siapkan_http() -> void:
	http_soal = HTTPRequest.new()
	add_child(http_soal)
	http_soal.request_completed.connect(_on_soal_diterima)

	http_kirim = HTTPRequest.new()
	add_child(http_kirim)
	http_kirim.request_completed.connect(_on_nilai_terkirim)


func _muat_soal_dari_api() -> void:
	_sedang_memuat = true
	btn_selanjutnya.disabled = true
	lbl_topik.text = "Topik: Memuat..."
	lbl_pertanyaan.text = "Sedang mengambil soal acak dari server Jejak Wangsa..."
	for i in range(4):
		teks_opsi[i].text = "..."
	_perbarui_tampilan_opsi()

	var url := "%s/api/quiz/random?limit=%d" % [ApiConfig.BASE_URL, JUMLAH_SOAL_KUIS]
	var err := http_soal.request(url)
	if err != OK:
		_gunakan_soal_cadangan()


func _on_soal_diterima(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
		var json = JSON.parse_string(body.get_string_from_utf8())
		if json is Dictionary and json.get("status") == "success" and json.get("data") is Array and json["data"].size() > 0:
			daftar_soal.clear()
			for item in json["data"]:
				var kunci: String = str(item.get("correct_answer", "A")).strip_edges().to_upper()
				daftar_soal.append({
					"topik": str(item.get("category", "Sejarah Jawa Barat")),
					"pertanyaan": str(item.get("question_text", "")),
					"pilihan": [
						str(item.get("option_a", "")),
						str(item.get("option_b", "")),
						str(item.get("option_c", "")),
						str(item.get("option_d", ""))
					],
					"jawaban_benar": MAP_JAWABAN.get(kunci, 0)
				})
			_mulai_kuis()
			return

	push_warning("Gagal mengambil soal dari server, menggunakan soal cadangan.")
	_gunakan_soal_cadangan()


func _gunakan_soal_cadangan() -> void:
	daftar_soal = daftar_soal_cadangan.duplicate(true)
	daftar_soal.shuffle()
	_mulai_kuis()


func _mulai_kuis() -> void:
	_sedang_memuat = false
	indeks_soal = 0
	skor = 0
	jumlah_benar = 0
	_tampilkan_soal()


func _siapkan_style() -> void:
	style_card_normal = StyleBoxFlat.new()
	style_card_normal.bg_color = Color(1, 1, 1, 1)
	style_card_normal.border_width_left = 2
	style_card_normal.border_width_top = 2
	style_card_normal.border_width_right = 2
	style_card_normal.border_width_bottom = 2
	style_card_normal.border_color = Color(0.92, 0.89, 0.84, 1)
	style_card_normal.set_corner_radius_all(20)
	style_card_normal.content_margin_left = 16
	style_card_normal.content_margin_top = 16
	style_card_normal.content_margin_right = 16
	style_card_normal.content_margin_bottom = 16

	style_card_active = style_card_normal.duplicate()
	style_card_active.bg_color = Color(0.349, 0.788, 0.729, 0.16)
	style_card_active.border_color = Color(0.349, 0.788, 0.729, 1)

	style_badge_normal = StyleBoxFlat.new()
	style_badge_normal.bg_color = Color(0.96, 0.94, 0.90, 1)
	style_badge_normal.set_corner_radius_all(22)

	style_badge_active = StyleBoxFlat.new()
	style_badge_active.bg_color = Color(0.349, 0.788, 0.729, 1)
	style_badge_active.set_corner_radius_all(22)


func _tampilkan_soal() -> void:
	pilihan_aktif = -1
	btn_selanjutnya.disabled = true

	var total := daftar_soal.size()
	var soal: Dictionary = daftar_soal[indeks_soal]

	lbl_soal_ke.text = "Soal %d/%d" % [indeks_soal + 1, total]
	lbl_skor.text = "Skor: %d" % skor

	var persen := int(round(float(indeks_soal + 1) / float(total) * 100.0))
	lbl_persen.text = "%d%%" % persen
	progress_bar.max_value = total
	progress_bar.value = indeks_soal + 1

	lbl_topik.text = "Topik: " + soal["topik"]
	lbl_pertanyaan.text = soal["pertanyaan"]

	for i in range(4):
		teks_opsi[i].text = soal["pilihan"][i]
	_perbarui_tampilan_opsi()

	if indeks_soal == total - 1:
		btn_selanjutnya.text = "Selesai ✓"
	else:
		btn_selanjutnya.text = "Selanjutnya →"


func _perbarui_tampilan_opsi() -> void:
	for i in range(4):
		var aktif := (i == pilihan_aktif)
		kartu_opsi[i].add_theme_stylebox_override("panel", style_card_active if aktif else style_card_normal)
		badge_opsi[i].add_theme_stylebox_override("panel", style_badge_active if aktif else style_badge_normal)
		radio_opsi[i].text = "●" if aktif else "○"
		radio_opsi[i].add_theme_color_override("font_color", Color(0.09, 0.45, 0.41, 1) if aktif else Color(0.65, 0.58, 0.52, 1))


func _pilih_jawaban(indeks: int) -> void:
	if _sedang_memuat:
		return
	pilihan_aktif = indeks
	btn_selanjutnya.disabled = false
	_perbarui_tampilan_opsi()


func _on_btn_a_pressed() -> void:
	_pilih_jawaban(0)


func _on_btn_b_pressed() -> void:
	_pilih_jawaban(1)


func _on_btn_c_pressed() -> void:
	_pilih_jawaban(2)


func _on_btn_d_pressed() -> void:
	_pilih_jawaban(3)


func _on_btn_selanjutnya_pressed() -> void:
	if _sedang_memuat or pilihan_aktif == -1:
		return

	var soal: Dictionary = daftar_soal[indeks_soal]
	if pilihan_aktif == soal["jawaban_benar"]:
		jumlah_benar += 1
		skor = int(round(float(jumlah_benar) / float(daftar_soal.size()) * 100.0))

	indeks_soal += 1
	if indeks_soal < daftar_soal.size():
		_tampilkan_soal()
	else:
		_tampilkan_hasil()


func _tampilkan_hasil() -> void:
	quiz_scroll.visible = false
	bottom_actions.visible = false
	result_panel.visible = true
	lbl_skor_akhir.text = "%d" % skor
	lbl_rincian_benar.text = "Benar %d dari %d Soal" % [jumlah_benar, daftar_soal.size()]
	if skor >= 80:
		lbl_predikat.text = "Luar Biasa! Penguasaan materi sangat baik."
	elif skor >= 60:
		lbl_predikat.text = "Bagus! Terus pelajari modul & AR-nya ya."
	else:
		lbl_predikat.text = "Yuk baca lagi Modul Materi & coba AR-nya!"
	lbl_status_kirim.text = ""


func _on_btn_kirim_nilai_pressed() -> void:
	var nama := input_nama.text.strip_edges()
	if nama.is_empty():
		lbl_status_kirim.text = "Isi nama kamu dulu ya sebelum mengirim nilai."
		return

	input_nama.release_focus()
	DisplayServer.virtual_keyboard_hide()
	_nama_dikirim = nama
	btn_kirim_nilai.disabled = true
	lbl_status_kirim.text = "Mengirim nilai ke server guru..."

	var payload := {
		"student_name": nama,
		"student_class": "X Fase E",
		"score": skor,
		"total_questions": daftar_soal.size()
	}
	var headers := ["Content-Type: application/json"]
	var err := http_kirim.request(
		ApiConfig.BASE_URL + "/api/quiz/submit",
		headers,
		HTTPClient.METHOD_POST,
		JSON.stringify(payload)
	)
	if err != OK:
		btn_kirim_nilai.disabled = false
		lbl_status_kirim.text = "Gagal terhubung ke server backend (kode %d)." % err


func _on_nilai_terkirim(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text := body.get_string_from_utf8().strip_edges()
	var json: Variant = null
	if not response_text.is_empty():
		json = JSON.parse_string(response_text)
	var status_api := "success"
	if json is Dictionary:
		status_api = str(json.get("status", "success")).to_lower()

	if result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300 and status_api == "success":
		var lbl_instruksi := get_node_or_null("MainVBox/ResultPanel/ResultCard/RVBox/LblInstruksiNama")
		if lbl_instruksi:
			lbl_instruksi.visible = false
		input_nama.visible = false
		btn_kirim_nilai.visible = false
		lbl_status_kirim.add_theme_font_size_override("font_size", 18)
		lbl_status_kirim.text = "✓ Nilai atas nama '%s' (%d / 100) berhasil tercatat di rekap guru!" % [_nama_dikirim, skor]
		return

	btn_kirim_nilai.disabled = false
	var detail := "kode koneksi %d" % result if result != HTTPRequest.RESULT_SUCCESS else "HTTP %d" % response_code
	if result == HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR:
		detail = "TLS handshake gagal (kode %d)" % result
	var pesan_server := ""
	if json is Dictionary:
		pesan_server = str(json.get("message", json.get("error", ""))).strip_edges()
		if pesan_server.is_empty() and status_api != "success":
			pesan_server = "status: " + status_api
	lbl_status_kirim.text = "Gagal mengirim nilai (%s)." % detail
	if not pesan_server.is_empty():
		lbl_status_kirim.text += " " + pesan_server


func _on_btn_kembali_pressed() -> void:
	if ResourceLoader.exists("res://Home.tscn"):
		get_tree().change_scene_to_file("res://Home.tscn")
	elif ResourceLoader.exists("res://Home (1).tscn"):
		get_tree().change_scene_to_file("res://Home (1).tscn")
