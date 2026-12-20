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
		"chip2": "Siapa Purnawarman?",
		"model": "res://assets/models/prasasti_ciaruteun.glb"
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
		"chip2": "Kenapa disebut Tapak Gajah?",
		"model": "res://assets/models/prasasti_kebonkopi.glb"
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
		"chip2": "Berapa panjang salurannya?",
		"model": "res://assets/models/prasasti_tugu.glb"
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
		"chip2": "Arti Bhurloka - Svarloka?",
		"model": "res://assets/models/candi_cangkuang.glb"
	}
}

const FOV_DEFAULT := 65.0
const FOV_MIN := 28.0
const FOV_MAX := 88.0

var artefak_aktif := "ciaruteun"
var posisi_drag := false
var audio_aktif := false
var _sedang_memproses_ai := false
var fov_aktif := FOV_DEFAULT
var _sentuhan_aktif: Dictionary = {}
var _jarak_pinch_awal := 0.0
var _fov_pinch_awal := FOV_DEFAULT
var _posisi_awal_vbox_y := 0.0
var _offset_keyboard_y := 0.0

var http_ai: HTTPRequest
var viewer_camera: Camera3D

@onready var main_vbox: Control = get_node_or_null("MainVBox")
@onready var scroll_area: ScrollContainer = get_node_or_null("MainVBox/ScrollArea") as ScrollContainer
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
	_siapkan_http()
	_siapkan_pencahayaan_dan_kamera()
	if main_vbox != null:
		_posisi_awal_vbox_y = main_vbox.position.y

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
	if not input_tanya_ai.text_submitted.is_connected(_on_input_ai_submitted):
		input_tanya_ai.text_submitted.connect(_on_input_ai_submitted)

	_muat_model_3d(str(info.get("model", "")))
	_pilih_tab("transliterasi")

	lbl_jawaban_ai.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_jawaban_ai.clip_text = false
	lbl_jawaban_ai.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_aktifkan_touch_scroll(self)


func _aktifkan_touch_scroll(node: Node) -> void:
	if node is ScrollContainer:
		node.mouse_filter = Control.MOUSE_FILTER_PASS
		node.scroll_deadzone = 15
		_atur_mouse_filter_anak_scroll(node)
	for child in node.get_children():
		_aktifkan_touch_scroll(child)


func _atur_mouse_filter_anak_scroll(node: Node) -> void:
	for child in node.get_children():
		if child is ScrollBar or child is ScrollContainer or child is SubViewportContainer:
			continue
		if child is Control:
			# Biarkan area 3D viewer tetap menangkap sentuhan untuk putar 360° & pinch-zoom
			if child.gui_input.is_connected(_on_viewer_gui_input):
				continue
			if child is BaseButton or child is LineEdit or child is TextEdit:
				child.mouse_filter = Control.MOUSE_FILTER_PASS
			else:
				child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_atur_mouse_filter_anak_scroll(child)


func _gulir_ke_bawah_ai() -> void:
	if scroll_area == null:
		return
	await get_tree().process_frame
	var vbar := scroll_area.get_v_scroll_bar()
	if vbar != null:
		scroll_area.scroll_vertical = int(vbar.max_value)


func _process(delta: float) -> void:
	# Geser tampilan naik otomatis agar kolom Tanya AI tidak ketutupan keyboard HP Android
	if main_vbox == null or input_tanya_ai == null:
		return

	var target_geser := 0.0
	if input_tanya_ai.visible and input_tanya_ai.has_focus():
		var kb_px := DisplayServer.virtual_keyboard_get_height()
		var vp_h := get_viewport_rect().size.y
		var kb_vp := 0.0
		if kb_px > 0:
			var win_h := maxf(float(DisplayServer.window_get_size().y), 1.0)
			kb_vp = (float(kb_px) / win_h) * vp_h
		elif OS.get_name() == "Android":
			kb_vp = vp_h * 0.38

		if kb_vp > 0.0:
			var batas_aman := vp_h - kb_vp - 32.0
			var posisi_bawah_input := (input_tanya_ai.get_global_rect().end.y - _offset_keyboard_y)
			if posisi_bawah_input > batas_aman:
				target_geser = -(posisi_bawah_input - batas_aman)

	_offset_keyboard_y = lerpf(_offset_keyboard_y, target_geser, minf(delta * 12.0, 1.0))
	main_vbox.position.y = _posisi_awal_vbox_y + _offset_keyboard_y


func _exit_tree() -> void:
	DisplayServer.tts_stop()


func _siapkan_http() -> void:
	http_ai = HTTPRequest.new()
	add_child(http_ai)
	http_ai.request_completed.connect(_on_jawaban_ai_diterima)


func _siapkan_pencahayaan_dan_kamera() -> void:
	if model_pivot == null:
		return
	var vp := model_pivot.get_parent() as SubViewport
	if vp == null:
		return

	vp.own_world_3d = true
	viewer_camera = vp.get_node_or_null("Camera3D") as Camera3D
	if viewer_camera != null:
		viewer_camera.near = 0.05
		viewer_camera.fov = FOV_DEFAULT
		fov_aktif = FOV_DEFAULT

	# Tambahkan WorldEnvironment + lampu isi agar model 3D tidak pernah menghitam saat diputar/zoom
	if vp.get_node_or_null("AutoWorldEnv") == null:
		var world_env := WorldEnvironment.new()
		world_env.name = "AutoWorldEnv"
		var env := Environment.new()
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.95, 0.92, 0.88)
		env.ambient_light_energy = 0.75
		env.tonemap_mode = Environment.TONE_MAPPER_ACES
		world_env.environment = env
		vp.add_child(world_env)

	if vp.get_node_or_null("LampuIsiBelakang") == null:
		var lampu_isi := DirectionalLight3D.new()
		lampu_isi.name = "LampuIsiBelakang"
		lampu_isi.rotation_degrees = Vector3(-25, -145, 0)
		lampu_isi.light_energy = 0.75
		vp.add_child(lampu_isi)


func _muat_model_3d(path: String) -> void:
	if model_pivot == null or path.is_empty() or not ResourceLoader.exists(path):
		return

	var scene_model := load(path) as PackedScene
	if scene_model == null:
		return

	for child in model_pivot.get_children():
		child.queue_free()

	var wadah := Node3D.new()
	wadah.add_child(scene_model.instantiate())
	model_pivot.add_child(wadah)
	_sesuaikan_ukuran_model(wadah, 1.6)
	_perbaiki_material_model(wadah)
	model_pivot.scale = Vector3.ONE
	_terapkan_fov(FOV_DEFAULT)


func _perbaiki_material_model(node: Node) -> void:
	var mesh_node := node as MeshInstance3D
	if mesh_node != null and mesh_node.mesh != null:
		for i in range(mesh_node.mesh.get_surface_count()):
			var punya_vertex_color := false
			var arrays: Array = mesh_node.mesh.surface_get_arrays(i)
			if arrays.size() > Mesh.ARRAY_COLOR and arrays[Mesh.ARRAY_COLOR] != null:
				punya_vertex_color = true

			var mat_lama: Material = mesh_node.get_active_material(i)
			var mat_baru: StandardMaterial3D

			if mat_lama is StandardMaterial3D:
				mat_baru = mat_lama.duplicate() as StandardMaterial3D
			else:
				mat_baru = StandardMaterial3D.new()

			mat_baru.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
			mat_baru.emission_enabled = false
			mat_baru.metallic = minf(mat_baru.metallic, 0.15)
			mat_baru.roughness = maxf(mat_baru.roughness, 0.75)

			if mat_baru.albedo_texture != null:
				mat_baru.albedo_color = Color.WHITE
			elif punya_vertex_color:
				mat_baru.vertex_color_use_as_albedo = true
				mat_baru.albedo_color = Color.WHITE
			else:
				mat_baru.albedo_color = Color(0.56, 0.52, 0.47)

			mesh_node.set_surface_override_material(i, mat_baru)

	for child in node.get_children():
		_perbaiki_material_model(child)


func _sesuaikan_ukuran_model(wadah: Node3D, ukuran_target: float) -> void:
	var aabb := _hitung_aabb_gabungan(wadah, Transform3D.IDENTITY)
	if aabb.size == Vector3.ZERO:
		return
	var max_dim := maxf(aabb.size.x, maxf(aabb.size.y, aabb.size.z))
	if max_dim <= 0.0:
		return
	var skala := ukuran_target / max_dim
	wadah.scale = Vector3.ONE * skala
	var pusat := aabb.position + aabb.size * 0.5
	wadah.position = -pusat * skala


func _hitung_aabb_gabungan(node: Node, xform: Transform3D) -> AABB:
	var hasil := AABB()
	var punya_mesh := false
	var current_xform := xform
	if node is Node3D:
		current_xform = xform * node.transform
	if node is MeshInstance3D and node.mesh != null:
		hasil = current_xform * node.mesh.get_aabb()
		punya_mesh = true
	for child in node.get_children():
		var child_aabb := _hitung_aabb_gabungan(child, current_xform)
		if child_aabb.size != Vector3.ZERO:
			if punya_mesh:
				hasil = hasil.merge(child_aabb)
			else:
				hasil = child_aabb
				punya_mesh = true
	return hasil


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


func _cari_suara_tts() -> String:
	var suara_id := DisplayServer.tts_get_voices_for_language("id")
	if not suara_id.is_empty():
		return suara_id[0]
	var semua_suara := DisplayServer.tts_get_voices()
	if not semua_suara.is_empty():
		return str(semua_suara[0].get("id", ""))
	return ""


func _on_btn_play_audio_pressed() -> void:
	audio_aktif = not audio_aktif
	if audio_aktif:
		var voice_id := _cari_suara_tts()
		if voice_id.is_empty():
			audio_aktif = false
			lbl_audio_sub.text = "Suara TTS tidak tersedia di perangkat ini"
			return
		var info: Dictionary = DATA_PRASASTI[artefak_aktif]
		var teks_narasi := "%s. %s %s" % [info["judul"], info["terjemahan"], info["penjelasan"]]
		DisplayServer.tts_stop()
		DisplayServer.tts_speak(teks_narasi, voice_id)
		btn_play_audio.text = "❚❚"
		lbl_audio_sub.text = "Sedang memutar narasi..."
	else:
		DisplayServer.tts_stop()
		btn_play_audio.text = "▶"
		lbl_audio_sub.text = "02:14 • Kajian Epigrafi & Sejarah"


func _terapkan_fov(fov_baru: float) -> void:
	fov_aktif = clampf(fov_baru, FOV_MIN, FOV_MAX)
	if viewer_camera != null:
		viewer_camera.fov = fov_aktif


func _on_viewer_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			posisi_drag = event.pressed
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_terapkan_fov(fov_aktif - 5.0)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_terapkan_fov(fov_aktif + 5.0)
			accept_event()
	elif event is InputEventMagnifyGesture:
		if event.factor > 0.0:
			_terapkan_fov(fov_aktif / event.factor)
		accept_event()
	elif event is InputEventMouseMotion and posisi_drag:
		model_pivot.rotate_y(event.relative.x * 0.01)
		model_pivot.rotate_x(event.relative.y * 0.01)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_sentuhan_aktif[event.index] = event.position
			if _sentuhan_aktif.size() == 2:
				var titik: Array = _sentuhan_aktif.values()
				var p0: Vector2 = titik[0]
				var p1: Vector2 = titik[1]
				_jarak_pinch_awal = p0.distance_to(p1)
				_fov_pinch_awal = fov_aktif
		else:
			_sentuhan_aktif.erase(event.index)
			if _sentuhan_aktif.size() < 2:
				_jarak_pinch_awal = 0.0
	elif event is InputEventScreenDrag:
		_sentuhan_aktif[event.index] = event.position
		if _sentuhan_aktif.size() >= 2:
			var titik: Array = _sentuhan_aktif.values()
			var p0: Vector2 = titik[0]
			var p1: Vector2 = titik[1]
			var jarak_kini: float = p0.distance_to(p1)
			if _jarak_pinch_awal > 10.0 and jarak_kini > 10.0:
				_terapkan_fov(_fov_pinch_awal * (_jarak_pinch_awal / jarak_kini))
			accept_event()
		else:
			model_pivot.rotate_y(event.relative.x * 0.01)
			model_pivot.rotate_x(event.relative.y * 0.01)


func _on_btn_reset_3d_pressed() -> void:
	model_pivot.rotation = Vector3.ZERO
	_terapkan_fov(FOV_DEFAULT)


func _kirim_ke_ai(pertanyaan: String) -> void:
	if pertanyaan.is_empty():
		lbl_jawaban_ai.text = "Tulis pertanyaanmu dulu ya, atau klik salah satu pertanyaan cepat di atas."
		return

	input_tanya_ai.release_focus()
	DisplayServer.virtual_keyboard_hide()

	if _sedang_memproses_ai:
		http_ai.cancel_request()

	var nama: String = DATA_PRASASTI[artefak_aktif]["nama_pendek"]
	_sedang_memproses_ai = true
	lbl_jawaban_ai.text = "Sedang menghubungi Pemandu Sejarah AI untuk %s..." % nama

	var base_url := ApiConfig.BASE_URL.trim_suffix("/")
	var url := "%s/api/ai/ask?prasasti=%s&question=%s" % [
		base_url,
		nama.uri_encode(),
		pertanyaan.uri_encode()
	]

	print("Mengirim ke URL: ", url)
	var err := http_ai.request(url)
	if err != OK:
		_sedang_memproses_ai = false
		print("Gagal start HTTPRequest, error code: ", err)
		lbl_jawaban_ai.text = "Gagal mengirim permintaan ke server backend."


func _on_jawaban_ai_diterima(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_sedang_memproses_ai = false
	var teks_respons := body.get_string_from_utf8()
	print("AI Result: ", result, " | HTTP Code: ", response_code)
	print("AI Body: ", teks_respons)

	if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
		var json = JSON.parse_string(teks_respons)
		if json is Dictionary and json.get("status") == "success":
			var jawaban: String = str(json.get("answer", "")).replace("**", "").strip_edges()
			if not jawaban.is_empty():
				lbl_jawaban_ai.text = jawaban
				_gulir_ke_bawah_ai()
				return
		elif json is Dictionary and json.has("message"):
			lbl_jawaban_ai.text = "AI gagal menjawab: " + str(json["message"])
			return
		else:
			lbl_jawaban_ai.text = "Format respons tidak sesuai: " + teks_respons.left(120)
			return

	lbl_jawaban_ai.text = "Gagal terhubung (Result: %d | HTTP: %d). Cek server & internet." % [result, response_code]


func _on_input_ai_submitted(teks: String) -> void:
	_kirim_ke_ai(teks.strip_edges())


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
	DisplayServer.tts_stop()
	get_tree().set_meta("situs_aktif", artefak_aktif)
	get_tree().change_scene_to_file("res://ARCamera.tscn")


func _on_btn_kembali_pressed() -> void:
	DisplayServer.tts_stop()
	if ResourceLoader.exists("res://Home.tscn"):
		get_tree().change_scene_to_file("res://Home.tscn")
	elif ResourceLoader.exists("res://Home (1).tscn"):
		get_tree().change_scene_to_file("res://Home (1).tscn")
