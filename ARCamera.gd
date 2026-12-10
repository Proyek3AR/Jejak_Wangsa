extends Control

const DAFTAR_ARTEFAK := [
	{
		"kode": "ciaruteun",
		"nama": "Prasasti Ciaruteun (Abad V M)",
		"kerajaan": "Tarumanagara",
		"model": "res://assets/models/prasasti_ciaruteun.glb",
		"narasi": "Prasasti Ciaruteun dari Kerajaan Tarumanagara abad kelima Masehi. Prasasti batu andesit ini memuat pahatan sepasang telapak kaki Raja Purnawarman yang dilambangkan seperti telapak kaki Dewa Wisnu."
	},
	{
		"kode": "cangkuang",
		"nama": "Candi Cangkuang (Abad VIII M)",
		"kerajaan": "Sunda Kuno",
		"model": "res://assets/models/candi_cangkuang.glb",
		"narasi": "Candi Cangkuang terletak di Pulau Situ Cangkuang, Leles, Garut. Candi Hindu dari abad kedelapan Masehi ini berdiri harmonis berdampingan dengan makam penyebar Islam Embah Dalem Arief Muhammad."
	},
	{
		"kode": "kebonkopi",
		"nama": "Prasasti Kebon Kopi I (Abad V M)",
		"kerajaan": "Tarumanagara",
		"model": "res://assets/models/prasasti_kebonkopi.glb",
		"narasi": "Prasasti Kebon Kopi Satu atau Prasasti Tapak Gajah memuat pahatan telapak kaki gajah Airawata, kendaraan Dewa Indra, yang melambangkan kekuatan Kerajaan Tarumanagara."
	},
	{
		"kode": "tugu",
		"nama": "Prasasti Tugu (Abad V M)",
		"kerajaan": "Tarumanagara",
		"model": "res://assets/models/prasasti_tugu.glb",
		"narasi": "Prasasti Tugu adalah prasasti terpanjang Kerajaan Tarumanagara. Prasasti ini menceritakan penggalian Sungai Candrabhaga dan Sungai Gomati oleh Raja Purnawarman untuk mencegah banjir dan mengairi pertanian."
	}
]

const FOV_DEFAULT := 70.0
const FOV_MIN := 28.0
const FOV_MAX := 90.0

var indeks_artefak := 0
var audio_aktif := false
var marker_terdeteksi := false
var sedang_drag := false
var fov_aktif := FOV_DEFAULT
var _sentuhan_aktif: Dictionary = {}
var _jarak_pinch_awal := 0.0
var _fov_pinch_awal := FOV_DEFAULT

var camera_rect: TextureRect
var camera_feed: CameraFeed
var ar_viewport: SubViewport
var ar_pivot: Node3D
var ar_camera: Camera3D

@onready var lbl_status_atas: Label = %LblStatusAtas
@onready var lbl_artefak_nama: Label = %LblArtefakNama
@onready var lbl_artefak_kerajaan: Label = %LblArtefakKerajaan
@onready var lbl_status_audio: Label = %LblStatusAudio
@onready var lbl_petunjuk_bawah: Label = %LblPetunjukBawah


func _ready() -> void:
	_siapkan_layer_ar()
	_pasang_tombol_mode_qr()
	ar_pivot.position = Vector3(0, 0.25, 0)

	# Hapus sisa metadata situs_aktif agar tidak memaksa masuk Mode Tanpa Marker
	if get_tree().has_meta("situs_aktif"):
		get_tree().remove_meta("situs_aktif")

	# Langsung siapkan halaman standby dan otomatis buka scanner marker WebAR
	_mode_mencari_marker()
	call_deferred("_buka_scanner_marker")


func _notification(what: int) -> void:
	# Aktifkan lagi kamera Godot hanya saat pengguna kembali dari browser ke aplikasi
	if what == NOTIFICATION_APPLICATION_RESUMED:
		if camera_feed == null:
			_aktifkan_kamera_perangkat()
		else:
			camera_feed.set_active(true)


func _exit_tree() -> void:
	DisplayServer.tts_stop()
	if camera_feed != null:
		camera_feed.set_active(false)


func _siapkan_layer_ar() -> void:
	# Sembunyikan background solid bawaan jika ada agar kamera & 3D terlihat
	for child in get_children():
		if child is ColorRect and child.name.to_lower().contains("bg"):
			child.visible = false
		elif child is ColorRect and child.name.to_lower().contains("background"):
			child.visible = false

	var layer_ar := Control.new()
	layer_ar.name = "ARLiveLayer"
	layer_ar.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer_ar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer_ar)
	move_child(layer_ar, 0)

	# 1. Latar gelap (fallback untuk laptop Windows tanpa feed kamera)
	var bg_gelap := ColorRect.new()
	bg_gelap.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_gelap.color = Color(0.08, 0.08, 0.1, 1.0)
	bg_gelap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_ar.add_child(bg_gelap)

	# 2. Tampilan Kamera HP (CameraServer)
	camera_rect = TextureRect.new()
	camera_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	camera_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	camera_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	camera_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_ar.add_child(camera_rect)

	# 3. Viewport 3D transparan untuk menampilkan model .glb di atas kamera
	var vp_container := SubViewportContainer.new()
	vp_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	vp_container.stretch = true
	vp_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_ar.add_child(vp_container)

	ar_viewport = SubViewport.new()
	ar_viewport.transparent_bg = true
	ar_viewport.own_world_3d = true
	ar_viewport.msaa_3d = Viewport.MSAA_4X
	vp_container.add_child(ar_viewport)

	# Pencahayaan & lingkungan 3D agar detail pahatan candi/prasasti tegas
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.92, 0.89, 0.85)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	world_env.environment = env
	ar_viewport.add_child(world_env)

	var lampu_utama := DirectionalLight3D.new()
	lampu_utama.rotation_degrees = Vector3(-45, 35, 0)
	lampu_utama.light_energy = 1.15
	ar_viewport.add_child(lampu_utama)

	var lampu_isi := DirectionalLight3D.new()
	lampu_isi.rotation_degrees = Vector3(-20, -145, 0)
	lampu_isi.light_energy = 0.65
	ar_viewport.add_child(lampu_isi)

	ar_camera = Camera3D.new()
	ar_camera.near = 0.05
	ar_camera.fov = FOV_DEFAULT
	ar_viewport.add_child(ar_camera)
	ar_camera.look_at_from_position(Vector3(0, 0.25, 3.2), Vector3.ZERO, Vector3.UP)

	ar_pivot = Node3D.new()
	ar_pivot.name = "ARModelPivot"
	ar_viewport.add_child(ar_pivot)


func _aktifkan_kamera_perangkat() -> void:
	if OS.get_name() == "Android":
		OS.request_permissions()

	if CameraServer.has_method("set_monitoring_feeds"):
		CameraServer.set("monitoring_feeds", true)

	var feeds := CameraServer.feeds()
	if feeds.is_empty():
		return

	# Pilih kamera belakang jika tersedia
	camera_feed = feeds[0]
	for f in feeds:
		if f.get_position() == CameraFeed.FEED_BACK:
			camera_feed = f
			break

	camera_feed.set_active(true)
	var cam_tex := CameraTexture.new()
	cam_tex.camera_feed_id = camera_feed.get_id()
	camera_rect.texture = cam_tex


func _terapkan_fov(fov_baru: float) -> void:
	fov_aktif = clampf(fov_baru, FOV_MIN, FOV_MAX)
	if ar_camera != null:
		ar_camera.fov = fov_aktif


func _input(event: InputEvent) -> void:
	# Pintasan keyboard 1-4 untuk simulasi scan kartu QR saat tes di laptop
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: proses_hasil_qr("ciaruteun")
			KEY_2: proses_hasil_qr("cangkuang")
			KEY_3: proses_hasil_qr("kebonkopi")
			KEY_4: proses_hasil_qr("tugu")

	if not marker_terdeteksi or ar_pivot == null:
		return

	# Geser jari/mouse untuk putar 360 derajat, cubit 2 jari/scroll untuk zoom (via Camera FOV)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			sedang_drag = event.pressed
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_terapkan_fov(fov_aktif - 5.0)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_terapkan_fov(fov_aktif + 5.0)
	elif event is InputEventMagnifyGesture:
		if event.factor > 0.0:
			_terapkan_fov(fov_aktif / event.factor)
	elif event is InputEventMouseMotion and sedang_drag:
		ar_pivot.rotate_y(event.relative.x * 0.01)
		ar_pivot.rotate_x(clampf(event.relative.y * 0.008, -0.5, 0.5))
	elif event is InputEventScreenTouch:
		if event.pressed:
			_sentuhan_aktif[event.index] = event.position
			sedang_drag = true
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
			if _sentuhan_aktif.is_empty():
				sedang_drag = false
	elif event is InputEventScreenDrag:
		_sentuhan_aktif[event.index] = event.position
		if _sentuhan_aktif.size() >= 2:
			var titik: Array = _sentuhan_aktif.values()
			var p0: Vector2 = titik[0]
			var p1: Vector2 = titik[1]
			var jarak_kini: float = p0.distance_to(p1)
			if _jarak_pinch_awal > 10.0 and jarak_kini > 10.0:
				_terapkan_fov(_fov_pinch_awal * (_jarak_pinch_awal / jarak_kini))
		else:
			ar_pivot.rotate_y(event.relative.x * 0.01)
			ar_pivot.rotate_x(clampf(event.relative.y * 0.008, -0.5, 0.5))


func _process(delta: float) -> void:
	# Rotasi lambat otomatis saat tidak disentuh agar model 3D terasa hidup
	if marker_terdeteksi and not sedang_drag and ar_pivot != null:
		ar_pivot.rotate_y(delta * 0.35)


# Panggil fungsi ini dari plugin scanner QR Android maupun simulasi desktop
func proses_hasil_qr(teks_qr: String) -> void:
	var kode_bersih := teks_qr.strip_edges().to_lower()
	kode_bersih = kode_bersih.replace("jejakwangsa:", "")

	for i in range(DAFTAR_ARTEFAK.size()):
		if DAFTAR_ARTEFAK[i]["kode"] == kode_bersih:
			_hentikan_audio()
			indeks_artefak = i
			marker_terdeteksi = true
			_perbarui_info_artefak()
			_atur_tampil_kartu(true)
			_tampilkan_model_ar(DAFTAR_ARTEFAK[i])
			lbl_status_atas.text = "Marker Terdeteksi ✓"
			lbl_petunjuk_bawah.text = "Geser untuk putar & cubit/scroll untuk zoom " + DAFTAR_ARTEFAK[i]["nama"]
			return

	lbl_status_atas.text = "QR tidak dikenali"
	lbl_petunjuk_bawah.text = "Gunakan kartu Marker resmi Jejak Wangsa"


func _mode_mencari_marker() -> void:
	_hentikan_audio()
	marker_terdeteksi = false
	_bersihkan_model_ar()
	_atur_tampil_kartu(false)
	lbl_status_atas.text = "Siap Scan Marker"
	lbl_artefak_nama.text = "Belum ada objek terpilih"
	lbl_artefak_kerajaan.text = "Siap Scan"
	lbl_petunjuk_bawah.text = "Klik Scan Marker untuk memindai kartu, atau Pilih untuk lihat 3D tanpa marker"


func _bersihkan_model_ar() -> void:
	if ar_pivot == null:
		return
	for child in ar_pivot.get_children():
		child.queue_free()
	ar_pivot.rotation = Vector3.ZERO
	ar_pivot.scale = Vector3.ONE
	_terapkan_fov(FOV_DEFAULT)


func _tampilkan_model_ar(item: Dictionary) -> void:
	_bersihkan_model_ar()

	var wadah := Node3D.new()
	var path: String = item.get("model", "")

	if not path.is_empty() and ResourceLoader.exists(path):
		var scene_model := load(path) as PackedScene
		if scene_model != null:
			wadah.add_child(scene_model.instantiate())
			ar_pivot.add_child(wadah)
			_sesuaikan_ukuran_model(wadah, 1.6)
			_perbaiki_material_model(wadah)
	else:
		# Placeholder 3D batu prasasti/candi sementara jika file .glb belum ditambahkan
		var mesh_node := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.9, 1.25, 0.45) if item["kode"] != "cangkuang" else Vector3(1.1, 1.4, 1.1)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.58, 0.49, 0.41)
		mat.roughness = 0.85
		box.material = mat
		mesh_node.mesh = box
		wadah.add_child(mesh_node)
		ar_pivot.add_child(wadah)

	# Animasi muncul (pop-in) saat marker terdeteksi
	_terapkan_fov(FOV_DEFAULT)
	ar_pivot.scale = Vector3(0.05, 0.05, 0.05)
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(ar_pivot, "scale", Vector3.ONE, 0.35)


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

			# Paksa shading aktif dan matikan emission agar model tidak putih rata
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


func _perbarui_info_artefak() -> void:
	var item: Dictionary = DAFTAR_ARTEFAK[indeks_artefak]
	lbl_artefak_nama.text = item["nama"]
	lbl_artefak_kerajaan.text = item["kerajaan"]


func _atur_tampil_kartu(tampil: bool) -> void:
	var node: Node = lbl_artefak_nama
	while node != null and node != self:
		if node is PanelContainer or node is Panel:
			node.visible = tampil
			return
		node = node.get_parent()


func _cari_suara_tts() -> String:
	var suara_id := DisplayServer.tts_get_voices_for_language("id")
	if not suara_id.is_empty():
		return suara_id[0]
	var semua_suara := DisplayServer.tts_get_voices()
	if not semua_suara.is_empty():
		return str(semua_suara[0].get("id", ""))
	return ""


func _hentikan_audio() -> void:
	DisplayServer.tts_stop()
	audio_aktif = false
	if lbl_status_audio:
		lbl_status_audio.text = "Audio Narasi"


func _on_btn_audio_pressed() -> void:
	if not marker_terdeteksi:
		lbl_petunjuk_bawah.text = "Munculkan objek 3D dulu (scan marker atau klik Pilih Artefak)"
		return

	audio_aktif = not audio_aktif
	if audio_aktif:
		var item: Dictionary = DAFTAR_ARTEFAK[indeks_artefak]
		var voice_id := _cari_suara_tts()
		if voice_id.is_empty():
			audio_aktif = false
			lbl_petunjuk_bawah.text = "Suara TTS tidak tersedia di perangkat ini."
			return
		DisplayServer.tts_stop()
		DisplayServer.tts_speak(item["narasi"], voice_id)
		lbl_status_audio.text = "Hentikan"
		lbl_petunjuk_bawah.text = "Memutar narasi " + item["nama"]
	else:
		_hentikan_audio()
		lbl_petunjuk_bawah.text = "Geser untuk putar & cubit/scroll untuk zoom 3D"


func _on_btn_reset_pressed() -> void:
	_mode_mencari_marker()


func _on_btn_pilih_pressed() -> void:
	if not marker_terdeteksi:
		indeks_artefak = 0
	else:
		indeks_artefak = (indeks_artefak + 1) % DAFTAR_ARTEFAK.size()
	proses_hasil_qr(DAFTAR_ARTEFAK[indeks_artefak]["kode"])


func _on_btn_kembali_pressed() -> void:
	_hentikan_audio()
	if ResourceLoader.exists("res://Home.tscn"):
		get_tree().change_scene_to_file("res://Home.tscn")
	elif ResourceLoader.exists("res://Home (1).tscn"):
		get_tree().change_scene_to_file("res://Home (1).tscn")


func _buka_scanner_marker() -> void:
	_hentikan_audio()
	# Matikan feed kamera Godot dulu agar tidak bentrok dengan kamera browser WebAR
	if camera_feed != null:
		camera_feed.set_active(false)
	var url_ar := ApiConfig.BASE_URL.trim_suffix("/") + "/ar/"
	OS.shell_open(url_ar)


func _pasang_tombol_mode_qr() -> void:
	for node in find_children("*", "Label", true, false):
		if node.text.contains("Mode Marker"):
			node.text = "Scan Ulang"
			var kotak := node.get_parent() as Control
			if kotak != null:
				var btn := Button.new()
				btn.flat = true
				btn.set_anchors_preset(Control.PRESET_FULL_RECT)
				btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				btn.pressed.connect(_buka_scanner_marker)
				kotak.add_child(btn)
			break
