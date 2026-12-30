## Sonido del motor del coche del jugador, ligado a las rpm reales de la caja (transmision.gd).
## · Lotus Emira 3.5 V6 SC: mezcla real multicapa con los 11 WAV del usuario (datos/emira_sonido/):
##   ralentí (idle_ext) + medio (on_medio_int) + alto A/B (on_alto_int_A/B) + silbido del compresor
##   (whine_loop) + blips en subidas/bajadas de marcha (blip_subida_1..3, blip_bajada_1) + petardeo
##   al soltar gas a altas vueltas (on_alto_int_pops) + empuje del compresor (whine_aceleron_referencia).
## · Otros coches (Arteon TSI/TDI): síntesis v2 por tablas de ciclo (motor_sintesis.gd).
## · Cabina: paso bajo + refuerzo de graves en bus propio ("MotorJugador"); exterior: escape abierto.
## · Cero música y cero ruido ambiente.
class_name SonidoMotor
extends Node3D

const RUTA := "res://datos/sonido/"
const RUTA_EMIRA := "res://datos/emira_sonido/"
const BUS := "MotorJugador"
const DB_BASE := 0.0
const DB_CABINA := -4.5
const CORTE_CABINA := 1100.0
const CORTE_EXTERIOR := 18000.0

var coche: Coche
var cabina := false
var volumen := 0.8               # 0…1
var silencio := false

# estado que se puede leer (pruebas / HUD)
var rpm_sonido := 0.0
var carga_sonido := 0.0
var limitador := false
var turbo := 0.0

var _motor := ""                 # "emira" | "tsi" | "tdi"
var _diesel := false
var _sint := MotorSintesis.new()
var _p: AudioStreamPlayer
var _gen: AudioStreamGenerator
var _pb: AudioStreamGeneratorPlayback
var _buf := PackedVector2Array()
const COLA := 0.05
var _bus := -1
var _lpf: AudioEffectLowPassFilter
var _shelf: AudioEffectLowShelfFilter
var _cab := 0.0
var _fase_lim := 0.0
var _acel_ant := 0.0
var _pausado := false
var _ralenti := 900.0
var _corte := 7200.0

# --- Capas reales WAV del Lotus Emira V6 Supercharged ---
var _em_idle: AudioStreamPlayer
var _em_med: AudioStreamPlayer
var _em_alto_a: AudioStreamPlayer
var _em_alto_b: AudioStreamPlayer
var _em_whine: AudioStreamPlayer
var _em_loops: Array[AudioStreamPlayer] = []
var _em_pool: Array[AudioStreamPlayer] = []
var _em_pool_idx := 0
var _em_blips_up: Array[AudioStream] = []
var _em_blip_dn: AudioStream
var _em_pops: AudioStream
var _em_whine_ref: AudioStream
var _em_marcha_ant := 1
var _em_cd_pops := 0.0
var _em_cd_whine := 0.0
var _em_rng := RandomNumberGenerator.new()


func _ready() -> void:
	_em_rng.seed = 4006500
	_preparar_bus()
	_p = _nuevo_reproductor()
	_gen = AudioStreamGenerator.new()
	_gen.mix_rate = 22050.0
	_gen.buffer_length = 0.15
	_p.stream = _gen
	_p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	_p.volume_db = 0.0
	_cab = 1.0 if cabina else 0.0
	_cargar()


func _nuevo_reproductor() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = BUS if _bus >= 0 else &"Master"
	p.volume_db = -80.0
	add_child(p)
	return p


func _preparar_bus() -> void:
	_bus = AudioServer.get_bus_index(BUS)
	if _bus == -1:
		AudioServer.add_bus()
		_bus = AudioServer.bus_count - 1
		AudioServer.set_bus_name(_bus, BUS)
		AudioServer.set_bus_send(_bus, &"Master")
		var lpf := AudioEffectLowPassFilter.new()
		lpf.cutoff_hz = CORTE_EXTERIOR
		lpf.resonance = 0.6
		AudioServer.add_bus_effect(_bus, lpf)
		var sh := AudioEffectLowShelfFilter.new()
		sh.cutoff_hz = 160.0
		sh.gain = 1.0
		AudioServer.add_bus_effect(_bus, sh)
		var lim := AudioEffectHardLimiter.new()
		lim.ceiling_db = -0.5
		AudioServer.add_bus_effect(_bus, lim)
	_lpf = AudioServer.get_bus_effect(_bus, 0) as AudioEffectLowPassFilter
	_shelf = AudioServer.get_bus_effect(_bus, 1) as AudioEffectLowShelfFilter


func _es_emira() -> bool:
	return coche != null and coche.ficha != null and (
		coche.ficha.modelo_id == "lotus_emira" or str(coche.ficha.datos.get("sonido", "")) == "emira_v6_sc"
	)


func _cargar() -> void:
	if coche == null or coche.caja == null:
		return
	_ralenti = coche.caja.ralenti
	_corte = coche.caja.corte
	if _es_emira():
		if _motor == "emira":
			return
		_preparar_emira()
		_motor = "emira"
		rpm_sonido = _ralenti
		_em_marcha_ant = coche.caja.marcha
		if _p.playing:
			_p.stop()
		return
	_diesel = coche.caja.diesel
	var m := "tdi" if _diesel else "tsi"
	if m == _motor:
		return
	_parar_emira()
	if not _sint.cargar(m):
		push_warning("SonidoMotor: faltan las tablas del motor " + m)
		return
	rpm_sonido = _ralenti
	_motor = m
	if is_inside_tree():
		_p.play()
		_pb = _p.get_stream_playback() as AudioStreamGeneratorPlayback


func _cargar_wav(nombre: String, bucle: bool) -> AudioStream:
	var ruta := RUTA_EMIRA + nombre
	if not ResourceLoader.exists(ruta):
		return null
	var st := load(ruta) as AudioStream
	if st is AudioStreamWAV and bucle:
		var w := (st as AudioStreamWAV).duplicate() as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = -1
		return w
	return st


func _preparar_emira() -> void:
	if not _em_loops.is_empty():
		for lp in _em_loops:
			if not lp.playing:
				lp.play()
		return
	_em_idle = _crear_capa_emira("idle_ext.wav")
	_em_med = _crear_capa_emira("on_medio_int.wav")
	_em_alto_a = _crear_capa_emira("on_alto_int_A.wav")
	_em_alto_b = _crear_capa_emira("on_alto_int_B.wav")
	_em_whine = _crear_capa_emira("whine_loop.wav")
	for p in [_em_idle, _em_med, _em_alto_a, _em_alto_b, _em_whine]:
		if p != null:
			_em_loops.append(p)
	_em_blips_up.clear()
	for i in [1, 2, 3]:
		var s := _cargar_wav("blip_subida_%d_ext.wav" % i, false)
		if s != null:
			_em_blips_up.append(s)
	_em_blip_dn = _cargar_wav("blip_bajada_1_ext.wav", false)
	_em_pops = _cargar_wav("on_alto_int_pops.wav", false)
	_em_whine_ref = _cargar_wav("whine_aceleron_referencia.wav", false)
	for i in range(4):
		_em_pool.append(_nuevo_reproductor())


func _crear_capa_emira(nombre: String) -> AudioStreamPlayer:
	var p := _nuevo_reproductor()
	var st := _cargar_wav(nombre, true)
	if st != null:
		p.stream = st
		p.volume_db = -80.0
		p.play()
	return p


func _parar_emira() -> void:
	for lp in _em_loops:
		lp.stop()
	for sp in _em_pool:
		sp.stop()


func _disparar_emira(st: AudioStream, vol_lin: float, pitch := 1.0) -> void:
	if st == null or _em_pool.is_empty() or silencio or volumen <= 0.001:
		return
	var p: AudioStreamPlayer = _em_pool[_em_pool_idx]
	_em_pool_idx = (_em_pool_idx + 1) % _em_pool.size()
	p.stream = st
	p.pitch_scale = clampf(pitch, 0.7, 1.5)
	p.volume_db = _db(vol_lin * volumen) + DB_BASE + DB_CABINA * _cab
	p.play()


func _rellenar() -> void:
	if _pb == null:
		if not _p.playing:
			_p.play()
		_pb = _p.get_stream_playback() as AudioStreamGeneratorPlayback
		if _pb == null:
			return
	var libre := _pb.get_frames_available()
	var cap := int(_gen.buffer_length * _gen.mix_rate)
	var en_cola := cap - libre
	var k := mini(libre, int(COLA * _gen.mix_rate) - en_cola + 256)
	if k <= 0:
		return
	if _buf.size() != k:
		_buf.resize(k)
	_sint.generar(k, _buf)
	_pb.push_buffer(_buf)


func _process(dt: float) -> void:
	if coche == null or coche.caja == null:
		return
	var quiero_emira := _es_emira()
	if _motor == "" or (quiero_emira and _motor != "emira") or (not quiero_emira and (_motor == "emira" or coche.caja.diesel != _diesel)):
		_cargar()
		if _motor == "":
			return
	var mudo := silencio or volumen <= 0.001
	if mudo != _pausado:
		_pausado = mudo
		if _motor == "emira":
			for lp in _em_loops:
				lp.stream_paused = mudo
			for sp in _em_pool:
				sp.stream_paused = mudo
		else:
			_p.stream_paused = mudo
	if mudo:
		return
	control(dt)
	if _motor != "emira":
		_rellenar()


func control(dt: float) -> void:
	if _motor == "":
		_cargar()
		if _motor == "":
			return
	dt = minf(dt, 0.1)
	var caja := coche.caja
	var acel := clampf(coche.acelerador, 0.0, 1.0)

	# --- rpm del sonido con inercia realista y limitador ---
	var rpm_obj := clampf(caja.rpm, _ralenti * 0.9, _corte + 50.0)
	var carga_obj := acel
	limitador = acel > 0.3 and caja.cambio_t <= 0.0 and caja.rpm >= _corte - 30.0
	if limitador:
		_fase_lim = fmod(_fase_lim + dt * (5.0 if _diesel else 11.5), 1.0)
		if _diesel:
			rpm_obj = _corte - 60.0 - 60.0 * sin(_fase_lim * TAU)
			carga_obj = 0.75 + 0.25 * sin(_fase_lim * TAU)
		else:
			var corte_fase := _fase_lim < 0.35
			rpm_obj = _corte - 240.0 * (_fase_lim / 0.35 if corte_fase else (1.0 - _fase_lim) / 0.65)
			carga_obj = 0.08 if corte_fase else 1.0
	else:
		_fase_lim = 0.0
		if caja.corte_inyeccion:
			carga_obj = 0.0
		elif caja.rpm < _ralenti + 250.0:
			carga_obj = maxf(acel, 0.35)
		if caja.cambio_t > 0.0 and caja.rpm_antes > caja.rpm:
			carga_obj *= 0.3
	var sube := 10500.0 if _motor == "emira" else (9000.0 if not _diesel else 6000.0)
	var baja := 8000.0 if _motor == "emira" else (7000.0 if not _diesel else 5000.0)
	if limitador:
		rpm_sonido = rpm_obj
	else:
		rpm_sonido = clampf(rpm_obj, rpm_sonido - baja * dt, rpm_sonido + sube * dt)
	carga_sonido += (carga_obj - carga_sonido) * (1.0 - exp(-dt / (0.03 if limitador else 0.06)))

	# --- cabina / exterior (mismo bus con LPF + bass shelf + limitador) ---
	_cab += ((1.0 if cabina else 0.0) - _cab) * (1.0 - exp(-dt / 0.15))
	if _lpf != null:
		_lpf.cutoff_hz = lerpf(CORTE_EXTERIOR, CORTE_CABINA, sqrt(_cab))
	if _shelf != null:
		_shelf.gain = lerpf(1.0, 1.65, _cab)
	var db_gen := _db(volumen) + DB_BASE + DB_CABINA * _cab

	if _motor == "emira":
		_control_emira(dt, caja, acel, db_gen)
		_acel_ant = acel
		return

	# --- motor TSI/TDI (síntesis por tablas) ---
	var t_obj := carga_sonido * clampf((rpm_sonido - (1300.0 if _diesel else 1500.0)) / 1000.0, 0.0, 1.0)
	turbo += (t_obj - turbo) * (1.0 - exp(-dt / (0.35 if t_obj > turbo else 0.25)))
	if not _diesel and acel < 0.1 and _acel_ant >= 0.5 and turbo > 0.45:
		_sint.soplo(0.9 * turbo)
		turbo *= 0.4
	_acel_ant = acel
	_sint.rpm = rpm_sonido
	_sint.carga = clampf(carga_sonido, 0.0, 1.0)
	_sint.turbo = clampf(turbo, 0.0, 1.0)
	_sint.ganancia = db_to_linear(db_gen) * 0.65


func _control_emira(dt: float, caja: Transmision, acel: float, db_gen: float) -> void:
	# Reactivar bucles si en Web el AudioContext arrancó suspendido antes del primer clic/tecla
	for lp in _em_loops:
		if lp.stream != null and not lp.playing:
			lp.play()

	var rpm_n := clampf((rpm_sonido - _ralenti) / maxf(_corte - _ralenti, 1.0), 0.0, 1.0)
	var load_w := 0.55 + 0.45 * carga_sonido
	var sc_obj := clampf((rpm_sonido - 1800.0) / 4800.0, 0.0, 1.0) * (0.28 + 0.72 * carga_sonido)
	turbo += (sc_obj - turbo) * (1.0 - exp(-dt / 0.12))

	# Pesos solapados suaves por régimen (ralentí -> medio -> alto A + alto B + silbido compresor)
	var w_idle := clampf(1.0 - rpm_n / 0.28, 0.0, 1.0) * (0.65 + 0.35 * (1.0 - carga_sonido))
	var w_med := clampf(1.0 - absf(rpm_n - 0.42) / 0.36, 0.0, 1.0) * load_w
	var w_alto_a := clampf((rpm_n - 0.46) / 0.42, 0.0, 1.0) * (0.55 + 0.45 * carga_sonido)
	var w_alto_b := clampf((rpm_n - 0.62) / 0.38, 0.0, 1.0) * (0.35 + 0.65 * carga_sonido)
	var w_whine := (0.04 + 0.44 * turbo) * clampf(rpm_n * 1.4, 0.0, 1.0)

	# Limitador: modula brevemente las capas altas al cortar encendido a 7200 rpm
	var lim_m := 0.45 if (limitador and _fase_lim < 0.35) else 1.0

	if _em_idle != null:
		_em_idle.volume_db = db_gen + _db(maxf(w_idle * 0.65, 0.002))
		_em_idle.pitch_scale = clampf(0.94 + rpm_n * 0.45, 0.85, 1.45)
	if _em_med != null:
		_em_med.volume_db = db_gen + _db(maxf(w_med * 0.82 * lim_m, 0.001))
		_em_med.pitch_scale = clampf(0.76 + rpm_n * 0.68, 0.70, 1.50)
	if _em_alto_a != null:
		_em_alto_a.volume_db = db_gen + _db(maxf(w_alto_a * 0.85 * lim_m, 0.001))
		_em_alto_a.pitch_scale = clampf(0.78 + rpm_n * 0.56, 0.75, 1.40)
	if _em_alto_b != null:
		_em_alto_b.volume_db = db_gen + _db(maxf(w_alto_b * 0.52 * lim_m, 0.001))
		_em_alto_b.pitch_scale = clampf(0.82 + rpm_n * 0.52, 0.78, 1.42)
	if _em_whine != null:
		_em_whine.volume_db = db_gen + _db(maxf(w_whine, 0.001))
		_em_whine.pitch_scale = clampf(0.72 + rpm_n * 0.96, 0.70, 1.75)

	# --- One-shots: cambios de marcha, petardeo en retención alta y tirón de compresor ---
	_em_cd_pops = maxf(0.0, _em_cd_pops - dt)
	_em_cd_whine = maxf(0.0, _em_cd_whine - dt)

	if caja.marcha != _em_marcha_ant and caja.marcha > 0 and _em_marcha_ant > 0:
		if caja.marcha > _em_marcha_ant and acel > 0.35 and not _em_blips_up.is_empty():
			var idx := _em_rng.randi() % _em_blips_up.size()
			_disparar_emira(_em_blips_up[idx], 0.30 + 0.18 * acel, 0.95 + 0.10 * rpm_n)
		elif caja.marcha < _em_marcha_ant and rpm_sonido > 2300.0 and _em_blip_dn != null:
			_disparar_emira(_em_blip_dn, 0.38, 0.95 + 0.12 * rpm_n)
	_em_marcha_ant = caja.marcha

	# Petardeo del escape al soltar gas a altas vueltas (>4400 rpm)
	if acel < 0.08 and _acel_ant >= 0.45 and rpm_sonido > 4400.0 and _em_cd_pops <= 0.0 and _em_pops != null:
		_disparar_emira(_em_pops, 0.46, 0.95 + 0.10 * rpm_n)
		_em_cd_pops = 1.4

	# Silbido de referencia al pisar a fondo de golpe (kickdown / acelerón deportivo)
	if acel >= 0.88 and _acel_ant < 0.45 and rpm_sonido > 3000.0 and _em_cd_whine <= 0.0 and _em_whine_ref != null:
		_disparar_emira(_em_whine_ref, 0.28, 0.92 + 0.18 * rpm_n)
		_em_cd_whine = 2.2


func generar(k: int, out: PackedVector2Array) -> void:
	_sint.generar(k, out)


static func _db(lin: float) -> float:
	return linear_to_db(lin) if lin > 0.0001 else -80.0
