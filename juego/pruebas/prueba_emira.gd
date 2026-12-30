extends Node

class Plano extends Superficie:
	var pend := 0.0
	func consultar(_x: float, z: float, _y: float) -> Vector3:
		return Vector3(-z * pend, 1.0, 0.0)

func _ready() -> void:
	call_deferred("_correr")

func _correr() -> void:
	var sup := Plano.new()
	Ajustes.superficie = sup
	var dt := 1.0 / 60.0
	Catalogo.elegir_id("lotus_emira_v6_fe")
	var fi := Catalogo.ficha_elegida()
	print("EMIRA_SPEC id=%s nombre=%s masa=%.0f cv=%.0f par=%.0f vmax=%.0f rwd=%s marchas=%d colores=%d trafico=%s" % [
		fi.id, fi.nombre, fi.masa, fi.potencia_cv, fi.par, fi.v_max_kmh, fi.es_trasera(),
		Transmision.new(fi).num_marchas, Catalogo.colores(fi).size(), Catalogo.ficha_trafico().id])

	# 1. Acceleration 0-100, 0-200, Vmax
	var c := Coche.new(fi)
	add_child(c)
	c.colocar(Vector3.ZERO, Vector3(0, 0, -1))
	c.acelerador = 1.0
	var t100 := -1.0
	var t200 := -1.0
	var vmax := 0.0
	for i in 10800:
		c.paso_fisica(dt)
		var kmh := c.v * 3.6
		vmax = maxf(vmax, kmh)
		if t100 < 0.0 and kmh >= 100.0: t100 = (i + 1) * dt
		if t200 < 0.0 and kmh >= 200.0: t200 = (i + 1) * dt
	print("EMIRA_PERF 0_100=%.2fs 0_200=%.2fs vmax=%.1fkmh gear=%s rpm=%d" % [t100, t200, vmax, c.caja.texto_marcha(), roundi(c.caja.rpm)])

	# 2. RWD stability tests (keyboard full steer at 60/100/140 km/h on flat/downhill, plus full brake+steer, plus full throttle+steer)
	var spins := 0
	for caso in [
		["steer_flat_90", 0.0, 90.0, 0.3, 0.0, 1.0],
		["steer_down_100", -0.07, 100.0, 0.0, 0.0, 1.0],
		["steer_up_120", 0.07, 120.0, 1.0, 0.0, 1.0],
		["wot_corner_80", 0.0, 80.0, 1.0, 0.0, 1.0],
		["brake_turn_110", 0.0, 110.0, 0.0, 1.0, 1.0],
		["brake_turn_150", 0.0, 150.0, 0.0, 1.0, 1.0],
	]:
		sup.pend = float(caso[1])
		c.colocar(Vector3.ZERO, Vector3(0, 0, -1))
		c.v = float(caso[2]) / 3.6
		c.giro_directo = false
		c.entrada_digital = true
		for i in 40:
			c.acelerador = 0.25; c.freno = 0.0; c.volante = 0.0
			c.paso_fisica(dt)
		c.v = float(caso[2]) / 3.6
		var max_beta := 0.0
		var max_r := 0.0
		for i in 240:
			c.acelerador = float(caso[3]) if i < 150 else 0.0
			c.freno = float(caso[4]) if i < 120 else 0.0
			c.volante = float(caso[5]) if i < 150 else 0.0
			c.paso_fisica(dt)
			if absf(c.v) > 8.0:
				var b := atan2(c.vy, c.v) - atan2(fi.batalla * c.reparto() * c.r_yaw, c.v)
				max_beta = maxf(max_beta, absf(b))
			max_r = maxf(max_r, absf(c.r_yaw))
		var spin := max_beta > deg_to_rad(18.0)
		if spin: spins += 1
		print("EMIRA_STAB %-16s max_beta=%.1fdeg max_r=%.2f spin=%s" % [caso[0], rad_to_deg(max_beta), max_r, spin])

	# 3. Audio check (all 11 WAVs loaded into SonidoMotor)
	var snd := SonidoMotor.new()
	snd.coche = c
	c.add_child(snd)
	snd.control(0.016)
	print("EMIRA_AUDIO motor=%s loops=%d blips_up=%d blip_dn=%s pops=%s whine_ref=%s" % [
		snd._motor, snd._em_loops.size(), snd._em_blips_up.size(),
		snd._em_blip_dn != null, snd._em_pops != null, snd._em_whine_ref != null])

	# 4. Model metadata check (wheels, steering wheel, interior mirror, brake lights)
	print("EMIRA_MODEL ruedas=%d volante=%s espejo=%s luces_freno=%d" % [
		c.modelo.get_meta("ruedas", []).size(),
		c.modelo.has_meta("volante"),
		c.modelo.has_meta("espejo"),
		c.modelo.get_meta("luces_freno", []).size()])

	print("EMIRA_SUMMARY spins=%d" % spins)
	c.free()
	get_tree().quit()
