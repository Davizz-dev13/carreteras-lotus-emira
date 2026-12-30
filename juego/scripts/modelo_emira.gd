## Modelo 3D procedural esculpido del Lotus Emira First Edition (2022) a medidas reales:
## 4412 × 1989 × 1233 mm · batalla 2575 mm · vía 1630 mm · ruedas r=0,336 m (llanta 20").
## Origen en el suelo, centro de la batalla, mirando hacia -Z.
## Expone exactamente los mismos metadatos que el glTF del Arteon (ruedas, radio_rueda, giro_rueda,
## volante, volante_base, volante_ang, espejo, luces_freno, frenando) para que dirección, volante
## animado en cabina, retrovisor interior en vivo y luces de freno funcionen de forma nativa.
class_name ModeloEmira
extends RefCounted

const LARGO := 4.412
const ANCHO := 1.989
const ALTO := 1.233
const BATALLA := 2.575
const VIA_DEL := 1.630
const VIA_TRA := 1.655
const R_RUEDA := 0.336
const R_LLANTA := 0.250
const ANCHO_DEL := 0.245
const ANCHO_TRA := 0.285

const Z_NOSE := -2.206
const Z_TAIL := 2.206
const Z_DEL := -1.2875
const Z_TRA := 1.2875


static func construir(f: Ficha, color: Color, lod: int, mat_pintura: StandardMaterial3D) -> Node3D:
	var raiz := Node3D.new()
	raiz.name = "LotusEmira"
	var cuerpo := Node3D.new()
	cuerpo.name = "carroceria"
	raiz.add_child(cuerpo)

	# --- Materiales PBR ---
	var mat_negro_brillo := _mat(Color(0.032, 0.035, 0.042), 0.18, 0.12, true)
	var mat_negro_mate := _mat(Color(0.048, 0.050, 0.056), 0.08, 0.78, false)
	var mat_carbono := _mat(Color(0.065, 0.070, 0.078), 0.25, 0.36, true)
	var mat_cromo := _mat(Color(0.84, 0.86, 0.90), 0.95, 0.12, false)
	var mat_aluminio := _mat(Color(0.72, 0.75, 0.79), 0.88, 0.22, false)
	var mat_rojo_motor := _mat(Color(0.72, 0.06, 0.06), 0.55, 0.30, true)
	var mat_alcantara := _mat(Color(0.08, 0.083, 0.092), 0.0, 0.92, false)
	var mat_cuero := _mat(Color(0.065, 0.068, 0.075), 0.04, 0.56, false)
	var mat_amarillo_lotus := _mat(Color(0.94, 0.80, 0.08), 0.22, 0.24, true)
	var mat_verde_lotus := _mat(Color(0.03, 0.28, 0.14), 0.28, 0.28, true)

	# Cristales ahumados translúcidos (permite ver el interior y ver la carretera nítida desde cabina)
	var mat_cristal := StandardMaterial3D.new()
	mat_cristal.albedo_color = Color(0.04, 0.06, 0.09, 0.20)
	mat_cristal.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_cristal.metallic = 0.12
	mat_cristal.roughness = 0.05
	mat_cristal.clearcoat_enabled = true
	mat_cristal.clearcoat = 1.0
	mat_cristal.clearcoat_roughness = 0.03
	mat_cristal.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY

	var mat_cristal_motor := StandardMaterial3D.new()
	mat_cristal_motor.albedo_color = Color(0.035, 0.045, 0.065, 0.44)
	mat_cristal_motor.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_cristal_motor.metallic = 0.15
	mat_cristal_motor.roughness = 0.07
	mat_cristal_motor.clearcoat_enabled = true
	mat_cristal_motor.clearcoat = 1.0

	# Faros LED delanteros (blanco frío)
	var mat_faro_led := StandardMaterial3D.new()
	mat_faro_led.albedo_color = Color(0.98, 0.99, 1.0)
	mat_faro_led.emission_enabled = true
	mat_faro_led.emission = Color(0.95, 0.98, 1.0)
	mat_faro_led.emission_energy_multiplier = 2.8
	mat_faro_led.roughness = 0.12

	# Pilotos LED traseros en C (rojo rubí saturado; se intensifica al frenar)
	var mat_piloto := StandardMaterial3D.new()
	mat_piloto.albedo_color = Color(0.75, 0.015, 0.015)
	mat_piloto.emission_enabled = true
	mat_piloto.emission = Color(0.95, 0.02, 0.015)
	mat_piloto.emission_energy_multiplier = 1.8
	mat_piloto.roughness = 0.15

	var mat_tercera_luz := StandardMaterial3D.new()
	mat_tercera_luz.albedo_color = Color(0.55, 0.01, 0.01)
	mat_tercera_luz.emission_enabled = true
	mat_tercera_luz.emission = Color(0.95, 0.015, 0.01)
	mat_tercera_luz.emission_energy_multiplier = 0.35
	mat_tercera_luz.roughness = 0.18

	# 1. CARROCERÍA PRINCIPAL ESCULPIDA (arcos de rueda perfectamente circulares + cintura estrecha + caderas musculosas)
	var mi_chapa := MeshInstance3D.new()
	mi_chapa.name = "chapa"
	mi_chapa.mesh = _construir_chapa(mat_pintura, mat_negro_mate)
	cuerpo.add_child(mi_chapa)

	# 2. TECHO BLACK PACK CONTINUO, PILARES INTEGRADOS, CONTRABUQUES Y CRISTALES
	_construir_habitaculo(cuerpo, mat_pintura, mat_negro_brillo, mat_negro_mate, mat_cristal, mat_cristal_motor)

	# 3. VANOMOTOR V6 3.5 SOBREALIMENTADO VISIBLE BAJO EL CRISTAL TRASERO
	_construir_motor_v6(cuerpo, mat_negro_mate, mat_rojo_motor, mat_aluminio, mat_carbono)

	# 4. DETALLES EXTERIORES ENRASADOS: SPLITTER, FAROS BOOMERANG ENRASADOS, ENTRADA LATERAL CURVA, DIFUSOR, ESCAPES Y MATRÍCULA
	_construir_detalles_ext(cuerpo, mat_pintura, mat_negro_brillo, mat_negro_mate, mat_carbono,
		mat_cromo, mat_faro_led, mat_piloto, mat_tercera_luz, mat_amarillo_lotus, mat_verde_lotus)

	# 5. CABINA INTERIOR (solo LOD0): salpicadero, pantallas, consola, asientos, volante animado y espejo interior
	if lod == 0:
		_construir_cabina(raiz, cuerpo, mat_alcantara, mat_cuero, mat_aluminio, mat_negro_brillo,
			mat_amarillo_lotus, mat_verde_lotus)

	# 6. RUEDAS DE 20" (10 radios en V) + DISCOS + PINZAS DE FRENO
	var color_pinza := Color(0.82, 0.06, 0.06) if (color.r > 0.65 and color.g > 0.55 and color.b < 0.25) else Color(0.92, 0.78, 0.06)
	var mat_pinza := _mat(color_pinza, 0.35, 0.26, true)
	var ruedas := _construir_ruedas(raiz, mat_negro_mate, mat_aluminio, mat_cromo, mat_pinza, mat_amarillo_lotus, lod)

	raiz.set_meta("ruedas", ruedas)
	raiz.set_meta("radio_rueda", R_RUEDA)
	raiz.set_meta("giro_rueda", 0.0)
	raiz.set_meta("luces_freno", [
		[mat_piloto, 1.8, 6.2],
		[mat_tercera_luz, 0.35, 5.5],
	])
	raiz.set_meta("frenando", false)
	return raiz


static func _mat(col: Color, met: float, rough: float, cc: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = met
	m.roughness = rough
	if cc:
		m.clearcoat_enabled = true
		m.clearcoat = 0.90
		m.clearcoat_roughness = 0.06
	return m


# ==============================================================================
# 1. CARROCERÍA ESCULPIDA (arcos de rueda circulares sin pliegues)
# ==============================================================================
## Calcula la elevación circular del arco de rueda (suave, radio 0,375 m) en una coordenada z
static func _arco_rueda(z: float, z_eje: float, y_base: float) -> float:
	var dz := absf(z - z_eje)
	var r_arco := 0.378
	if dz >= r_arco:
		return y_base
	var y_circ := R_RUEDA + sqrt(maxf(r_arco * r_arco - dz * dz, 0.0))
	return maxf(y_base, y_circ)


## Estaciones base de la envolvente (sin recortar pasos de rueda; los arcos se tallan analíticamente en 56 anillos)
## [z, y_floor, x_sill, y_sill_base, x_low, y_low_base, x_mid, y_mid, x_sh, y_sh, x_crest, y_crest, y_center]
static func _estaciones_base() -> Array:
	return [
		[-2.206, 0.17, 0.48, 0.17, 0.58, 0.24, 0.63, 0.34, 0.59, 0.44, 0.44, 0.47, 0.45],
		[-2.080, 0.15, 0.72, 0.16, 0.82, 0.24, 0.88, 0.38, 0.85, 0.52, 0.65, 0.57, 0.50],
		[-1.860, 0.15, 0.84, 0.16, 0.92, 0.27, 0.96, 0.46, 0.93, 0.64, 0.73, 0.70, 0.58],
		[-1.560, 0.15, 0.86, 0.16, 0.95, 0.30, 0.985, 0.53, 0.96, 0.74, 0.75, 0.80, 0.66],
		[-1.288, 0.15, 0.86, 0.16, 0.95, 0.31, 0.99, 0.55, 0.96, 0.79, 0.75, 0.83, 0.71],
		[-0.960, 0.15, 0.85, 0.16, 0.93, 0.30, 0.95, 0.53, 0.93, 0.77, 0.74, 0.81, 0.75],
		# Cintura tipo botella de coca-cola a lo largo de las puertas
		[-0.500, 0.15, 0.84, 0.16, 0.87, 0.30, 0.89, 0.53, 0.90, 0.77, 0.74, 0.81, 0.77],
		[ 0.080, 0.15, 0.85, 0.16, 0.88, 0.31, 0.91, 0.54, 0.92, 0.79, 0.75, 0.83, 0.79],
		# Ensanche progresivo hacia las caderas musculosas traseras (1,989 m de ancho)
		[ 0.580, 0.15, 0.87, 0.16, 0.93, 0.33, 0.97, 0.58, 0.97, 0.84, 0.78, 0.88, 0.82],
		[ 0.960, 0.15, 0.88, 0.16, 0.96, 0.34, 0.995, 0.60, 0.985, 0.88, 0.78, 0.91, 0.84],
		[ 1.288, 0.15, 0.88, 0.16, 0.97, 0.35, 0.995, 0.61, 0.985, 0.89, 0.77, 0.92, 0.84],
		[ 1.620, 0.16, 0.86, 0.18, 0.95, 0.36, 0.97, 0.61, 0.95, 0.86, 0.75, 0.89, 0.83],
		[ 1.960, 0.21, 0.80, 0.24, 0.88, 0.40, 0.90, 0.63, 0.87, 0.83, 0.68, 0.86, 0.83],
		[ 2.130, 0.27, 0.72, 0.29, 0.79, 0.44, 0.82, 0.64, 0.79, 0.82, 0.59, 0.85, 0.84],
		[ 2.206, 0.33, 0.63, 0.34, 0.70, 0.47, 0.74, 0.64, 0.71, 0.80, 0.52, 0.83, 0.82],
	]


static func _muestrear_env(ctrl: Array, z: float) -> Array:
	if z <= float(ctrl[0][0]): return ctrl[0]
	var last := ctrl.size() - 1
	if z >= float(ctrl[last][0]): return ctrl[last]
	var idx := 0
	for i in range(last):
		if z >= float(ctrl[i][0]) and z <= float(ctrl[i + 1][0]):
			idx = i
			break
	var z1 := float(ctrl[idx][0])
	var z2 := float(ctrl[idx + 1][0])
	var t := clampf((z - z1) / maxf(z2 - z1, 1e-5), 0.0, 1.0)
	# Interpolación hermite suave (smoothstep) para silueta limpia sin sobreimpulsos
	var u := t * t * (3.0 - 2.0 * t)
	var out := [z]
	for j in range(1, ctrl[idx].size()):
		out.append(lerpf(float(ctrl[idx][j]), float(ctrl[idx + 1][j]), u))
	return out


static func _construir_chapa(mat_pintura: Material, mat_bajos: Material) -> ArrayMesh:
	var ctrl := _estaciones_base()
	# Lista densa de Z con resolución fina alrededor de los dos pasos de rueda
	var zs: Array[float] = []
	var z_cur := Z_NOSE
	while z_cur < Z_TAIL - 0.001:
		zs.append(z_cur)
		var cerca_rueda := absf(z_cur - Z_DEL) < 0.44 or absf(z_cur - Z_TRA) < 0.44
		z_cur += 0.055 if cerca_rueda else 0.14
	zs.append(Z_TAIL)

	var st_paint := SurfaceTool.new()
	st_paint.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_dark := SurfaceTool.new()
	st_dark.begin(Mesh.PRIMITIVE_TRIANGLES)

	var anillos: Array = []
	for z in zs:
		var r := _muestrear_env(ctrl, z)
		var y_sill := float(r[3])
		y_sill = _arco_rueda(z, Z_DEL, y_sill)
		y_sill = _arco_rueda(z, Z_TRA, y_sill)
		var y_low := maxf(float(r[5]), y_sill + 0.045)
		var y_mid := maxf(float(r[7]), y_low + 0.045)
		var y_sh := maxf(float(r[9]), y_mid + 0.03)
		var y_cr := maxf(float(r[11]), y_sh + 0.015)

		# Esculpir un rebaje suave de entrada de aire lateral detrás de la puerta (z = 0.28..0.88)
		var scoop := 0.0
		if z > 0.28 and z < 0.88:
			scoop = sin(PI * (z - 0.28) / 0.60)
		var x_low := float(r[4]) - 0.045 * scoop
		var x_mid := float(r[6]) - 0.065 * scoop

		var pts := PackedVector3Array()
		pts.append(Vector3(0.0, float(r[1]), z))
		pts.append(Vector3(float(r[2]), y_sill, z))
		pts.append(Vector3(x_low, y_low, z))
		pts.append(Vector3(x_mid, y_mid, z))
		pts.append(Vector3(float(r[8]), y_sh, z))
		pts.append(Vector3(float(r[10]), y_cr, z))
		pts.append(Vector3(0.0, float(r[12]), z))
		anillos.append(pts)

	for i in range(anillos.size() - 1):
		var a: PackedVector3Array = anillos[i]
		var b: PackedVector3Array = anillos[i + 1]
		var z_mid := (a[0].z + b[0].z) * 0.5
		var en_cabina := z_mid > -0.88 and z_mid < 0.54
		var en_vano := z_mid > 0.66 and z_mid < 1.62
		for k in range(6):
			if k == 0:
				_quad_espejo(st_dark, a[0], a[1], b[1], b[0])
			elif k == 5 and (en_cabina or en_vano):
				continue
			else:
				_quad_espejo(st_paint, a[k], a[k + 1], b[k + 1], b[k])

	_tapa(st_paint, anillos[0], true)
	_tapa(st_paint, anillos[anillos.size() - 1], false)

	# Pasos de rueda interiores oscuros bien cerrados
	for z_eje: float in [Z_DEL, Z_TRA]:
		_caja_espejo(st_dark, Vector3(0.62, 0.43, z_eje), Vector3(0.46, 0.56, 0.78))

	# Suelo interior de cabina + mamparo trasero
	_caja(st_dark, Vector3(0.0, 0.20, -0.15), Vector3(1.50, 0.06, 1.82))
	_caja(st_dark, Vector3(0.0, 0.67, 0.55), Vector3(1.38, 0.86, 0.08))

	var malla := ArrayMesh.new()
	st_paint.generate_normals()
	st_paint.set_material(mat_pintura)
	st_paint.commit(malla)
	st_dark.generate_normals()
	st_dark.set_material(mat_bajos)
	st_dark.commit(malla)
	return malla


# ==============================================================================
# 2. HABITÁCULO BLACK PACK UNIFICADO (línea de techo continua sin picos ni huecos)
# ==============================================================================
static func _construir_habitaculo(cuerpo: Node3D, mat_pintura: Material, mat_negro: Material,
		mat_mate: Material, mat_cristal: Material, mat_cristal_motor: Material) -> void:
	# Perfil continuo del arco del techo + pilares A + pilares B en una sola malla limpia
	var st_roof := SurfaceTool.new()
	st_roof.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Cúpula del techo (6 estaciones suaves de z = -0.34 a +0.68, altura pico 1,233 m)
	# [z, x_out, y_out, y_mid, y_top]
	var canopy := [
		[-0.34, 0.565, 1.148, 1.170, 1.180],
		[-0.16, 0.580, 1.190, 1.216, 1.226],
		[ 0.06, 0.582, 1.202, 1.226, 1.233],
		[ 0.28, 0.572, 1.194, 1.216, 1.224],
		[ 0.48, 0.550, 1.170, 1.190, 1.198],
		[ 0.68, 0.510, 1.132, 1.150, 1.156],
	]
	for i in range(canopy.size() - 1):
		var a = canopy[i]
		var b = canopy[i + 1]
		var a0 := Vector3(0.0, a[4], a[0])
		var a1 := Vector3(a[1] * 0.58, a[3], a[0])
		var a2 := Vector3(a[1], a[2], a[0])
		var a3 := Vector3(a[1] + 0.015, a[2] - 0.032, a[0])
		var b0 := Vector3(0.0, b[4], b[0])
		var b1 := Vector3(b[1] * 0.58, b[3], b[0])
		var b2 := Vector3(b[1], b[2], b[0])
		var b3 := Vector3(b[1] + 0.015, b[2] - 0.032, b[0])
		# Exterior del techo + canto lateral del larguero sobre la ventanilla
		_quad_espejo(st_roof, a3, a2, b2, b3)
		_quad_espejo(st_roof, a2, a1, b1, b2)
		_quad_espejo(st_roof, a1, a0, b0, b1)
		# Forro interior del techo (sin huecos desde la vista de cabina)
		var off := Vector3(0, -0.026, 0)
		_quad_espejo(st_roof, a1 + off, a2 + off, b2 + off, b1 + off)
		_quad_espejo(st_roof, a0 + off, a1 + off, b1 + off, b0 + off)

	# Traviesa delantera del techo (borde superior del parabrisas, continua con el techo)
	var cf = canopy[0]
	var cb = canopy[canopy.size() - 1]
	_quad_espejo(st_roof, Vector3(cf[1], cf[2] - 0.032, cf[0]), Vector3(cf[1], cf[2], cf[0]),
		Vector3(0.0, cf[4], cf[0]), Vector3(0.0, cf[4] - 0.030, cf[0]))
	_quad_espejo(st_roof, Vector3(0.0, cb[4] - 0.030, cb[0]), Vector3(0.0, cb[4], cb[0]),
		Vector3(cb[1], cb[2], cb[0]), Vector3(cb[1], cb[2] - 0.032, cb[0]))

	# Pilares A esculpidos (bajan exactamente desde canopy[0] hasta la base del parabrisas)
	var ap := [
		[-0.96, 0.72, 0.79, 0.65, 0.79],
		[-0.75, 0.67, 0.92, 0.60, 0.92],
		[-0.54, 0.62, 1.04, 0.55, 1.04],
		[-0.34, 0.58, 1.148, 0.515, 1.148],
	]
	for i in range(ap.size() - 1):
		var a = ap[i]
		var b = ap[i + 1]
		var ao := Vector3(a[1], a[2], a[0])
		var ai := Vector3(a[3], a[4], a[0])
		var bo := Vector3(b[1], b[2], b[0])
		var bi := Vector3(b[3], b[4], b[0])
		var ao_d := ao + Vector3(0.0, -0.030, 0.015)
		var bo_d := bo + Vector3(0.0, -0.030, 0.015)
		_quad_espejo(st_roof, ao, ai, bi, bo)
		_quad_espejo(st_roof, ao_d, ao, bo, bo_d)
		_quad_espejo(st_roof, ai + Vector3(0, -0.025, 0.02), ao_d, bo_d, bi + Vector3(0, -0.025, 0.02))

	# Pilares B elegantes (cierre negro brillante tras la ventanilla lateral)
	var bp := [
		[0.44, 0.74, 0.82, 0.55, 1.155],
		[0.64, 0.75, 0.84, 0.515, 1.125],
	]
	_quad_espejo(st_roof, Vector3(bp[0][1], bp[0][2], bp[0][0]), Vector3(bp[0][3], bp[0][4], bp[0][0]),
		Vector3(bp[1][3], bp[1][4], bp[1][0]), Vector3(bp[1][1], bp[1][2], bp[1][0]))

	st_roof.generate_normals()
	var mi_roof := MeshInstance3D.new()
	mi_roof.name = "techo_black_pack"
	mi_roof.mesh = st_roof.commit()
	mi_roof.material_override = mat_negro
	cuerpo.add_child(mi_roof)

	# --- Contrabuques traseros pintados (flying buttresses del Emira enmarcando el motor V6) ---
	var st_but := SurfaceTool.new()
	st_but.begin(Mesh.PRIMITIVE_TRIANGLES)
	var b_pts := [
		[0.54, 0.50, 0.75, 1.135, 0.85],
		[0.84, 0.48, 0.77, 1.065, 0.88],
		[1.18, 0.46, 0.78, 0.990, 0.90],
		[1.54, 0.45, 0.76, 0.915, 0.88],
		[1.82, 0.46, 0.70, 0.870, 0.86],
	]
	for i in range(b_pts.size() - 1):
		var a = b_pts[i]
		var b = b_pts[i + 1]
		var a_in := Vector3(a[1], a[3], a[0])
		var a_out := Vector3(a[2], a[4], a[0])
		var b_in := Vector3(b[1], b[3], b[0])
		var b_out := Vector3(b[2], b[4], b[0])
		var a_lo := Vector3(a[1], a[4] - 0.14, a[0])
		var b_lo := Vector3(b[1], b[4] - 0.14, b[0])
		_quad_espejo(st_but, a_out, a_in, b_in, b_out)
		_quad_espejo(st_but, a_in, a_lo, b_lo, b_in)
	st_but.generate_normals()
	var mi_but := MeshInstance3D.new()
	mi_but.name = "contrabuques"
	mi_but.mesh = st_but.commit()
	mi_but.material_override = mat_pintura
	cuerpo.add_child(mi_but)

	# --- Parabrisas panorámico y ventanillas laterales ---
	var st_glass := SurfaceTool.new()
	st_glass.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ws := [
		[-0.95, 0.65, 0.79, 0.775],
		[-0.75, 0.60, 0.92, 0.930],
		[-0.54, 0.55, 1.04, 1.060],
		[-0.34, 0.515, 1.148, 1.175],
	]
	for i in range(ws.size() - 1):
		var a = ws[i]
		var b = ws[i + 1]
		var a0 := Vector3(0.0, a[3], a[0])
		var a1 := Vector3(a[1] * 0.55, lerpf(a[3], a[2], 0.35), a[0])
		var a2 := Vector3(a[1], a[2], a[0])
		var b0 := Vector3(0.0, b[3], b[0])
		var b1 := Vector3(b[1] * 0.55, lerpf(b[3], b[2], 0.35), b[0])
		var b2 := Vector3(b[1], b[2], b[0])
		_quad_espejo(st_glass, a2, a1, b1, b2)
		_quad_espejo(st_glass, a1, a0, b0, b1)
	# Ventanillas laterales (encajadas limpiamente bajo el arco del techo)
	var sw := [
		[-0.86, 0.74, 0.80, 0.68, 0.86],
		[-0.34, 0.74, 0.80, 0.57, 1.14],
		[ 0.06, 0.74, 0.81, 0.585, 1.195],
		[ 0.44, 0.74, 0.82, 0.555, 1.155],
	]
	for i in range(sw.size() - 1):
		var a = sw[i]
		var b = sw[i + 1]
		_quad_espejo(st_glass, Vector3(a[1], a[2], a[0]), Vector3(a[3], a[4], a[0]),
			Vector3(b[3], b[4], b[0]), Vector3(b[1], b[2], b[0]))
	st_glass.generate_normals()
	var mi_glass := MeshInstance3D.new()
	mi_glass.name = "cristales"
	mi_glass.mesh = st_glass.commit()
	mi_glass.material_override = mat_cristal
	mi_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cuerpo.add_child(mi_glass)

	# --- Luneta trasera del motor + lamas ---
	var st_gm := SurfaceTool.new()
	st_gm.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rw := [
		[0.68, 0.49, 1.125],
		[1.15, 0.45, 0.990],
		[1.64, 0.44, 0.870],
	]
	for i in range(rw.size() - 1):
		var a = rw[i]
		var b = rw[i + 1]
		_quad_espejo(st_gm, Vector3(a[1], a[2], a[0]), Vector3(0.0, a[2] + 0.015, a[0]),
			Vector3(0.0, b[2] + 0.015, b[0]), Vector3(b[1], b[2], b[0]))
	st_gm.generate_normals()
	var mi_gm := MeshInstance3D.new()
	mi_gm.name = "luneta_motor"
	mi_gm.mesh = st_gm.commit()
	mi_gm.material_override = mat_cristal_motor
	mi_gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cuerpo.add_child(mi_gm)

	var st_louv := SurfaceTool.new()
	st_louv.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(5):
		var z := 0.82 + float(j) * 0.17
		var y := lerpf(1.055, 0.89, float(j) / 4.0)
		_caja_espejo(st_louv, Vector3(0.41, y, z), Vector3(0.08, 0.014, 0.09))
	st_louv.generate_normals()
	var mi_louv := MeshInstance3D.new()
	mi_louv.name = "lamas_motor"
	mi_louv.mesh = st_louv.commit()
	mi_louv.material_override = mat_mate
	cuerpo.add_child(mi_louv)


# ==============================================================================
# 3. MOTOR CENTRAL V6 3.5 SOBREALIMENTADO
# ==============================================================================
static func _construir_motor_v6(cuerpo: Node3D, mat_mate: Material, mat_rojo: Material,
		mat_alum: Material, mat_carb: Material) -> void:
	var st_tray := SurfaceTool.new()
	st_tray.begin(Mesh.PRIMITIVE_TRIANGLES)
	_caja(st_tray, Vector3(0.0, 0.62, 1.15), Vector3(0.92, 0.06, 0.98))
	st_tray.generate_normals()
	var mi_t := MeshInstance3D.new()
	mi_t.mesh = st_tray.commit()
	mi_t.material_override = mat_mate
	cuerpo.add_child(mi_t)

	var st_sc := SurfaceTool.new()
	st_sc.begin(Mesh.PRIMITIVE_TRIANGLES)
	_caja(st_sc, Vector3(0.0, 0.77, 1.12), Vector3(0.30, 0.12, 0.56))
	st_sc.generate_normals()
	var mi_sc := MeshInstance3D.new()
	mi_sc.mesh = st_sc.commit()
	mi_sc.material_override = mat_rojo
	cuerpo.add_child(mi_sc)

	var st_al := SurfaceTool.new()
	st_al.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(3):
		var z := 0.94 + float(j) * 0.17
		_caja_espejo(st_al, Vector3(0.24, 0.75, z), Vector3(0.18, 0.045, 0.07))
	_caja(st_al, Vector3(0.0, 0.84, 1.12), Vector3(0.12, 0.015, 0.44))
	st_al.generate_normals()
	var mi_al := MeshInstance3D.new()
	mi_al.mesh = st_al.commit()
	mi_al.material_override = mat_alum
	cuerpo.add_child(mi_al)

	var st_cb := SurfaceTool.new()
	st_cb.begin(Mesh.PRIMITIVE_TRIANGLES)
	_tubo_espejo(st_cb, Vector3(0.42, 0.87, 0.80), Vector3(0.36, 0.82, 1.50), 0.016, 0.016)
	st_cb.generate_normals()
	var mi_cb := MeshInstance3D.new()
	mi_cb.mesh = st_cb.commit()
	mi_cb.material_override = mat_carb
	cuerpo.add_child(mi_cb)


# ==============================================================================
# 4. DETALLES EXTERIORES ENRASADOS, FAROS BOOMERANG, ENTRADA LATERAL CURVA, PILOTOS Y MATRÍCULA
# ==============================================================================
static func _construir_detalles_ext(cuerpo: Node3D, mat_pintura: Material, mat_negro: Material,
		mat_mate: Material, mat_carb: Material, mat_cromo: Material,
		mat_faro: Material, mat_piloto: Material, mat_3a: Material,
		mat_amarillo: Material, mat_verde: Material) -> void:
	var st_aero := SurfaceTool.new()
	st_aero.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Splitter delantero fino y enrasado con la curva del morro
	_caja(st_aero, Vector3(0.0, 0.145, -2.07), Vector3(1.26, 0.026, 0.22))
	# Boca central del radiador + tomas laterales del parachoques (enrasadas en el morro)
	_caja(st_aero, Vector3(0.0, 0.265, -2.16), Vector3(0.76, 0.16, 0.08))
	_caja_espejo(st_aero, Vector3(0.58, 0.265, -2.07), Vector3(0.32, 0.15, 0.14))

	# Branquias gemelas esculpidas y enrasadas sobre el capó (inclinación -14° siguiendo la caída del capó!)
	_caja_rot_espejo(st_aero, Vector3(0.42, 0.655, -1.52), Vector3(0.14, 0.018, 0.42),
		Vector3(deg_to_rad(-14.0), deg_to_rad(-10.0), deg_to_rad(5.0)))

	# Taloneras inferiores Black Pack finas entre pasos de rueda
	_caja_espejo(st_aero, Vector3(0.84, 0.152, -0.02), Vector3(0.10, 0.042, 1.72))

	# --- ENTRADA DE AIRE LATERAL ENRASADA (curva en forma de lágrima dentro del rebaje del flanco) ---
	var scoop_pts := [
		[0.30, 0.875, 0.56, 0.62],
		[0.48, 0.865, 0.46, 0.69],
		[0.68, 0.885, 0.43, 0.72],
		[0.84, 0.945, 0.48, 0.70],
	]
	for i in range(scoop_pts.size() - 1):
		var a = scoop_pts[i]
		var b = scoop_pts[i + 1]
		_quad_espejo(st_aero, Vector3(a[1], a[2], a[0]), Vector3(a[1] + 0.01, a[3], a[0]),
			Vector3(b[1] + 0.01, b[3], b[0]), Vector3(b[1], b[2], b[0]))

	# --- ALOJAMIENTOS DE FAROS BOOMERANG ENRASADOS SOBRE LA CAÍDA DEL MORRO ---
	# Siguen exactamente la pendiente de la aleta (-15° hacia el morro, cero cajas levantadas!)
	var hl := [
		[-2.02, 0.58, 0.525, 0.74, 0.515],
		[-1.84, 0.62, 0.615, 0.82, 0.595],
		[-1.62, 0.65, 0.705, 0.84, 0.685],
		[-1.48, 0.68, 0.750, 0.81, 0.735],
	]
	for i in range(hl.size() - 1):
		var a = hl[i]
		var b = hl[i + 1]
		_quad_espejo(st_aero, Vector3(a[3], a[4], a[0]), Vector3(a[1], a[2], a[0]),
			Vector3(b[1], b[2], b[0]), Vector3(b[3], b[4], b[0]))

	# Marco trasero negro entre los pilotos + rejillas de evacuación
	_caja(st_aero, Vector3(0.0, 0.72, 2.185), Vector3(1.38, 0.13, 0.05))
	_caja_espejo(st_aero, Vector3(0.58, 0.54, 2.165), Vector3(0.28, 0.11, 0.05))

	# Difusor trasero bien integrado bajo el paragolpes (sin sobresalir en exceso)
	_caja(st_aero, Vector3(0.0, 0.255, 2.135), Vector3(1.22, 0.16, 0.14))
	for x_fin: float in [-0.28, -0.09, 0.09, 0.28]:
		_caja(st_aero, Vector3(x_fin, 0.24, 2.175), Vector3(0.020, 0.145, 0.09))

	# Brazos de retrovisores exteriores
	_caja_espejo(st_aero, Vector3(0.89, 0.805, -0.58), Vector3(0.13, 0.028, 0.055))

	st_aero.generate_normals()
	var mi_aero := MeshInstance3D.new()
	mi_aero.name = "aero_black"
	mi_aero.mesh = st_aero.commit()
	mi_aero.material_override = mat_negro
	cuerpo.add_child(mi_aero)

	# --- Retrovisores pintados + labio spoiler trasero ducktail ---
	var st_extp := SurfaceTool.new()
	st_extp.begin(Mesh.PRIMITIVE_TRIANGLES)
	_caja_espejo(st_extp, Vector3(0.985, 0.845, -0.58), Vector3(0.18, 0.078, 0.13))
	# Labio spoiler ducktail integrado en el borde de la cola
	_caja(st_extp, Vector3(0.0, 0.848, 2.130), Vector3(1.22, 0.032, 0.10))
	st_extp.generate_normals()
	var mi_extp := MeshInstance3D.new()
	mi_extp.name = "detalles_pintados"
	mi_extp.mesh = st_extp.commit()
	mi_extp.material_override = mat_pintura
	cuerpo.add_child(mi_extp)

	# --- Faros LED boomerang delanteros (doble trazo LED blanco frío pegado al faro enrasado) ---
	var st_faro := SurfaceTool.new()
	st_faro.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(hl.size() - 1):
		var a = hl[i]
		var b = hl[i + 1]
		# Hoja LED exterior
		var ao1 := Vector3(a[3] - 0.02, a[4] + 0.008, a[0])
		var ao2 := Vector3(a[3] - 0.055, a[4] + 0.011, a[0])
		var bo1 := Vector3(b[3] - 0.02, b[4] + 0.008, b[0])
		var bo2 := Vector3(b[3] - 0.055, b[4] + 0.011, b[0])
		_quad_espejo(st_faro, ao1, ao2, bo2, bo1)
		# Hoja LED interior (doble hoja Lotus Emira)
		var ai1 := Vector3(a[1] + 0.05, a[2] + 0.007, a[0])
		var ai2 := Vector3(a[1] + 0.02, a[2] + 0.009, a[0])
		var bi1 := Vector3(b[1] + 0.05, b[2] + 0.007, b[0])
		var bi2 := Vector3(b[1] + 0.02, b[2] + 0.009, b[0])
		_quad_espejo(st_faro, ai1, ai2, bi2, bi1)
	st_faro.generate_normals()
	var mi_faro := MeshInstance3D.new()
	mi_faro.name = "faros_led"
	mi_faro.mesh = st_faro.commit()
	mi_faro.material_override = mat_faro
	cuerpo.add_child(mi_faro)

	# --- Pilotos LED traseros en C (rojo rubí) + 3ª luz de freno ---
	var st_pil := SurfaceTool.new()
	st_pil.begin(Mesh.PRIMITIVE_TRIANGLES)
	_caja_espejo(st_pil, Vector3(0.54, 0.760, 2.212), Vector3(0.36, 0.022, 0.024))
	_caja_espejo(st_pil, Vector3(0.56, 0.682, 2.210), Vector3(0.32, 0.020, 0.024))
	_caja_espejo(st_pil, Vector3(0.71, 0.721, 2.200), Vector3(0.026, 0.098, 0.048))
	st_pil.generate_normals()
	var mi_pil := MeshInstance3D.new()
	mi_pil.name = "pilotos_led"
	mi_pil.mesh = st_pil.commit()
	mi_pil.material_override = mat_piloto
	cuerpo.add_child(mi_pil)

	var st_3a := SurfaceTool.new()
	st_3a.begin(Mesh.PRIMITIVE_TRIANGLES)
	_caja(st_3a, Vector3(0.0, 1.132, 0.695), Vector3(0.34, 0.020, 0.028))
	st_3a.generate_normals()
	var mi_3a := MeshInstance3D.new()
	mi_3a.name = "tercera_luz_freno"
	mi_3a.mesh = st_3a.commit()
	mi_3a.material_override = mat_3a
	cuerpo.add_child(mi_3a)

	# --- Doble salida de escape cromada redonda ---
	for lado: float in [-1.0, 1.0]:
		var esc := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.052
		cyl.bottom_radius = 0.052
		cyl.height = 0.12
		cyl.radial_segments = 16
		esc.mesh = cyl
		esc.material_override = mat_cromo
		esc.position = Vector3(lado * 0.48, 0.265, 2.165)
		esc.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		cuerpo.add_child(esc)
		var core := MeshInstance3D.new()
		var ccyl := CylinderMesh.new()
		ccyl.top_radius = 0.041
		ccyl.bottom_radius = 0.041
		ccyl.height = 0.035
		ccyl.radial_segments = 14
		core.mesh = ccyl
		core.material_override = mat_mate
		core.position = Vector3(lado * 0.48, 0.265, 2.215)
		core.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		cuerpo.add_child(core)

	# --- Insignia redonda Lotus (amarillo + centro verde) enrasada en la caída del morro (-15°) ---
	var badge := MeshInstance3D.new()
	var bc := CylinderMesh.new()
	bc.top_radius = 0.038
	bc.bottom_radius = 0.038
	bc.height = 0.008
	bc.radial_segments = 18
	badge.mesh = bc
	badge.material_override = mat_amarillo
	badge.position = Vector3(0.0, 0.512, -2.04)
	badge.rotation_degrees = Vector3(-16.0, 0.0, 0.0)
	cuerpo.add_child(badge)
	var badge_in := MeshInstance3D.new()
	var bci := CylinderMesh.new()
	bci.top_radius = 0.026
	bci.bottom_radius = 0.026
	bci.height = 0.010
	bci.radial_segments = 16
	badge_in.mesh = bci
	badge_in.material_override = mat_verde
	badge_in.position = Vector3(0.0, 0.513, -2.041)
	badge_in.rotation_degrees = Vector3(-16.0, 0.0, 0.0)
	cuerpo.add_child(badge_in)

	# --- Inscripción plateada trasera + matrícula española visible fuera del paragolpes ---
	var strip := MeshInstance3D.new()
	var sb := BoxMesh.new()
	sb.size = Vector3(0.40, 0.016, 0.012)
	strip.mesh = sb
	strip.material_override = mat_cromo
	strip.position = Vector3(0.0, 0.768, 2.214)
	cuerpo.add_child(strip)

	if ResourceLoader.exists("res://modelos/matricula_es.png"):
		var mat_pl := StandardMaterial3D.new()
		mat_pl.albedo_texture = load("res://modelos/matricula_es.png")
		mat_pl.roughness = 0.35
		var pl := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.52, 0.11)
		pl.mesh = qm
		pl.material_override = mat_pl
		pl.position = Vector3(0.0, 0.495, 2.215)
		cuerpo.add_child(pl)


# ==============================================================================
# 5. CABINA INTERIOR
# ==============================================================================
static func _construir_cabina(raiz: Node3D, cuerpo: Node3D, mat_alcantara: Material,
		mat_cuero: Material, mat_alum: Material, mat_negro: Material,
		mat_amarillo: Material, mat_verde: Material) -> void:
	var st_dash := SurfaceTool.new()
	st_dash.begin(Mesh.PRIMITIVE_TRIANGLES)
	_caja(st_dash, Vector3(0.0, 0.74, -0.76), Vector3(1.38, 0.12, 0.42))
	_caja(st_dash, Vector3(-0.32, 0.825, -0.66), Vector3(0.36, 0.055, 0.24))
	_caja(st_dash, Vector3(0.0, 0.56, -0.18), Vector3(0.24, 0.22, 0.92))
	_caja_espejo(st_dash, Vector3(0.73, 0.58, -0.15), Vector3(0.08, 0.46, 1.25))
	_caja_espejo(st_dash, Vector3(0.34, 0.66, 0.26), Vector3(0.44, 0.62, 0.14))
	_caja_espejo(st_dash, Vector3(0.34, 0.36, -0.04), Vector3(0.44, 0.14, 0.52))
	st_dash.generate_normals()
	var mi_dash := MeshInstance3D.new()
	mi_dash.name = "interior_cabina"
	mi_dash.mesh = st_dash.commit()
	mi_dash.material_override = mat_alcantara
	cuerpo.add_child(mi_dash)

	var mat_tft := StandardMaterial3D.new()
	mat_tft.albedo_color = Color(0.05, 0.10, 0.16)
	mat_tft.emission_enabled = true
	mat_tft.emission = Color(0.18, 0.45, 0.72)
	mat_tft.emission_energy_multiplier = 0.65
	mat_tft.roughness = 0.15

	var tft := MeshInstance3D.new()
	var q_tft := BoxMesh.new()
	q_tft.size = Vector3(0.28, 0.082, 0.015)
	tft.mesh = q_tft
	tft.material_override = mat_tft
	tft.position = Vector3(-0.32, 0.78, -0.60)
	tft.rotation_degrees = Vector3(-12.0, 0.0, 0.0)
	cuerpo.add_child(tft)

	var infot := MeshInstance3D.new()
	var q_inf := BoxMesh.new()
	q_inf.size = Vector3(0.23, 0.12, 0.016)
	infot.mesh = q_inf
	infot.material_override = mat_negro
	infot.position = Vector3(0.0, 0.775, -0.57)
	infot.rotation_degrees = Vector3(-8.0, 0.0, 0.0)
	cuerpo.add_child(infot)

	var pal := MeshInstance3D.new()
	var pc := CylinderMesh.new()
	pc.top_radius = 0.012
	pc.bottom_radius = 0.018
	pc.height = 0.12
	pal.mesh = pc
	pal.material_override = mat_alum
	pal.position = Vector3(0.0, 0.71, -0.32)
	cuerpo.add_child(pal)
	var pomo := MeshInstance3D.new()
	var ps := SphereMesh.new()
	ps.radius = 0.025
	ps.height = 0.05
	pomo.mesh = ps
	pomo.material_override = mat_alum
	pomo.position = Vector3(0.0, 0.775, -0.32)
	cuerpo.add_child(pomo)

	# --- VOLANTE DEPORTIVO ACHATADO ---
	var pv_vol := Node3D.new()
	pv_vol.name = "volante"
	pv_vol.position = Vector3(-0.32, 0.755, -0.44)
	pv_vol.rotation_degrees = Vector3(-18.0, 0.0, 0.0)
	cuerpo.add_child(pv_vol)

	var mi_vol := MeshInstance3D.new()
	mi_vol.name = "aro_volante"
	mi_vol.mesh = _malla_volante(mat_cuero, mat_alum, mat_amarillo, mat_verde)
	pv_vol.add_child(mi_vol)

	raiz.set_meta("volante", pv_vol)
	raiz.set_meta("volante_base", pv_vol.transform)
	raiz.set_meta("volante_ang", 0.0)

	# --- RETROVISOR INTERIOR FUNCIONAL ---
	var marco_esp := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.22, 0.056, 0.024)
	marco_esp.mesh = bm
	marco_esp.material_override = mat_negro
	marco_esp.position = Vector3(0.0, 1.090, -0.525)
	cuerpo.add_child(marco_esp)

	var tallo := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(0.018, 0.065, 0.022)
	tallo.mesh = tm
	tallo.material_override = mat_negro
	tallo.position = Vector3(0.0, 1.130, -0.515)
	cuerpo.add_child(tallo)

	var espejo := MeshInstance3D.new()
	espejo.name = "espejo_interior"
	var q_esp := QuadMesh.new()
	q_esp.size = Vector2(0.205, 0.046)
	espejo.mesh = q_esp
	espejo.position = Vector3(0.0, 1.090, -0.512)
	cuerpo.add_child(espejo)
	raiz.set_meta("espejo", espejo)


static func _malla_volante(mat_cuero: Material, mat_alum: Material, mat_amarillo: Material, mat_verde: Material) -> ArrayMesh:
	var st_rim := SurfaceTool.new()
	st_rim.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_top := SurfaceTool.new()
	st_top.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_sp := SurfaceTool.new()
	st_sp.begin(Mesh.PRIMITIVE_TRIANGLES)

	var r_aro := 0.160
	var r_tubo := 0.0175
	var n_seg := 28
	var n_sec := 8
	var centros: Array[Vector3] = []
	for i in range(n_seg):
		var ang := TAU * float(i) / float(n_seg)
		var x := r_aro * sin(ang)
		var y := r_aro * cos(ang)
		if y < -r_aro * 0.78:
			y = -r_aro * 0.78
		centros.append(Vector3(x, y, 0.0))

	for i in range(n_seg):
		var c0 := centros[i]
		var c1 := centros[(i + 1) % n_seg]
		var t0 := (centros[(i + 1) % n_seg] - centros[(i - 1 + n_seg) % n_seg]).normalized()
		var t1 := (centros[(i + 2) % n_seg] - centros[i]).normalized()
		var n0 := t0.cross(Vector3.BACK).normalized()
		var n1 := t1.cross(Vector3.BACK).normalized()
		var es_marca := (i == 0 or i == n_seg - 1)
		var st_use := st_top if es_marca else st_rim
		for k in range(n_sec):
			var a0 := TAU * float(k) / float(n_sec)
			var a1 := TAU * float((k + 1) % n_sec) / float(n_sec)
			var p00 := c0 + (n0 * cos(a0) + Vector3.BACK * sin(a0)) * r_tubo
			var p01 := c0 + (n0 * cos(a1) + Vector3.BACK * sin(a1)) * r_tubo
			var p10 := c1 + (n1 * cos(a0) + Vector3.BACK * sin(a0)) * r_tubo
			var p11 := c1 + (n1 * cos(a1) + Vector3.BACK * sin(a1)) * r_tubo
			_quad(st_use, p00, p01, p11, p10)

	_caja(st_sp, Vector3(-0.085, -0.008, -0.006), Vector3(0.13, 0.030, 0.016))
	_caja(st_sp, Vector3(0.085, -0.008, -0.006), Vector3(0.13, 0.030, 0.016))
	_caja(st_sp, Vector3(0.0, -0.075, -0.006), Vector3(0.038, 0.11, 0.016))
	_caja(st_sp, Vector3(-0.095, 0.032, -0.032), Vector3(0.032, 0.082, 0.008))
	_caja(st_sp, Vector3(0.095, 0.032, -0.032), Vector3(0.032, 0.082, 0.008))
	_caja(st_rim, Vector3(0.0, -0.005, 0.006), Vector3(0.105, 0.095, 0.038))
	_caja(st_top, Vector3(0.0, -0.005, 0.028), Vector3(0.030, 0.030, 0.006))

	var malla := ArrayMesh.new()
	st_rim.generate_normals()
	st_rim.set_material(mat_cuero)
	st_rim.commit(malla)
	st_sp.generate_normals()
	st_sp.set_material(mat_alum)
	st_sp.commit(malla)
	st_top.generate_normals()
	st_top.set_material(mat_amarillo)
	st_top.commit(malla)
	return malla


# ==============================================================================
# 6. RUEDAS FORJADAS DE 20" (10 RADIOS EN V) + DISCOS + PINZAS
# ==============================================================================
static func _construir_ruedas(raiz: Node3D, mat_goma: Material, mat_llanta: Material,
		mat_disco: Material, mat_pinza: Material, mat_centro: Material, lod: int) -> Array:
	var segs := 24 if lod == 0 else 14
	var malla_del_izq := _malla_rueda(ANCHO_DEL, -1.0, segs, mat_goma, mat_llanta, mat_disco, mat_centro)
	var malla_del_der := _malla_rueda(ANCHO_DEL,  1.0, segs, mat_goma, mat_llanta, mat_disco, mat_centro)
	var malla_tra_izq := _malla_rueda(ANCHO_TRA, -1.0, segs, mat_goma, mat_llanta, mat_disco, mat_centro)
	var malla_tra_der := _malla_rueda(ANCHO_TRA,  1.0, segs, mat_goma, mat_llanta, mat_disco, mat_centro)

	var specs := [
		["del_izq", -VIA_DEL * 0.5, Z_DEL, true,  -1.0, malla_del_izq],
		["del_der",  VIA_DEL * 0.5, Z_DEL, true,   1.0, malla_del_der],
		["tra_izq", -VIA_TRA * 0.5, Z_TRA, false, -1.0, malla_tra_izq],
		["tra_der",  VIA_TRA * 0.5, Z_TRA, false,  1.0, malla_tra_der],
	]
	var ruedas := []
	for sp in specs:
		var piv := Node3D.new()
		piv.name = "eje_" + sp[0]
		piv.position = Vector3(float(sp[1]), R_RUEDA, float(sp[2]))
		raiz.add_child(piv)

		var pinza := MeshInstance3D.new()
		var pb := BoxMesh.new()
		pb.size = Vector3(0.068, 0.14, 0.085)
		pinza.mesh = pb
		pinza.material_override = mat_pinza
		var lado: float = float(sp[4])
		var z_p := 0.155 if bool(sp[3]) else -0.155
		pinza.position = Vector3(lado * 0.025, 0.03, z_p)
		piv.add_child(pinza)

		var rodar := Node3D.new()
		rodar.name = "rodar"
		piv.add_child(rodar)
		var mi := MeshInstance3D.new()
		mi.name = "rueda_" + sp[0]
		mi.mesh = sp[5]
		rodar.add_child(mi)
		ruedas.append({"pivote": piv, "rueda": rodar, "delantera": bool(sp[3]), "malla": mi})
	return ruedas


static func _malla_rueda(ancho: float, lado: float, segs: int, mat_goma: Material,
		mat_llanta: Material, mat_disco: Material, mat_centro: Material) -> ArrayMesh:
	var st_goma := SurfaceTool.new()
	st_goma.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_rim := SurfaceTool.new()
	st_rim.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_disc := SurfaceTool.new()
	st_disc.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_cap := SurfaceTool.new()
	st_cap.begin(Mesh.PRIMITIVE_TRIANGLES)

	var hw := ancho * 0.5
	var prof := [
		[-hw * 0.94, R_LLANTA * 0.96],
		[-hw,        R_LLANTA + 0.035],
		[-hw * 0.96, R_RUEDA - 0.012],
		[-hw * 0.80, R_RUEDA],
		[ hw * 0.80, R_RUEDA],
		[ hw * 0.96, R_RUEDA - 0.012],
		[ hw,        R_LLANTA + 0.035],
		[ hw * 0.94, R_LLANTA * 0.96],
	]
	for k in range(segs):
		var a0 := TAU * float(k) / float(segs)
		var a1 := TAU * float((k + 1) % segs) / float(segs)
		var c0 := cos(a0); var s0 := sin(a0)
		var c1 := cos(a1); var s1 := sin(a1)
		for j in range(prof.size() - 1):
			var x0 := float(prof[j][0]); var r0 := float(prof[j][1])
			var x1 := float(prof[j + 1][0]); var r1 := float(prof[j + 1][1])
			var p00 := Vector3(x0, r0 * c0, r0 * s0)
			var p01 := Vector3(x1, r1 * c0, r1 * s0)
			var p11 := Vector3(x1, r1 * c1, r1 * s1)
			var p10 := Vector3(x0, r0 * c1, r0 * s1)
			_quad(st_goma, p00, p10, p11, p01)

	var r_out := R_LLANTA
	var r_in := R_LLANTA - 0.022
	var x_face := lado * (hw * 0.93)
	var x_in := -lado * (hw * 0.86)
	for k in range(segs):
		var a0 := TAU * float(k) / float(segs)
		var a1 := TAU * float((k + 1) % segs) / float(segs)
		var c0 := cos(a0); var s0 := sin(a0)
		var c1 := cos(a1); var s1 := sin(a1)
		var q00 := Vector3(x_face, r_out * c0, r_out * s0)
		var q01 := Vector3(x_face, r_in * c0, r_in * s0)
		var q11 := Vector3(x_face, r_in * c1, r_in * s1)
		var q10 := Vector3(x_face, r_out * c1, r_out * s1)
		if lado > 0.0:
			_quad(st_rim, q00, q10, q11, q01)
		else:
			_quad(st_rim, q00, q01, q11, q10)
		var b00 := Vector3(x_face, r_in * c0, r_in * s0)
		var b01 := Vector3(x_in,   r_in * c0, r_in * s0)
		var b11 := Vector3(x_in,   r_in * c1, r_in * s1)
		var b10 := Vector3(x_face, r_in * c1, r_in * s1)
		if lado > 0.0:
			_quad(st_rim, b00, b01, b11, b10)
		else:
			_quad(st_rim, b00, b10, b11, b01)

	var x_hub := lado * (hw * 0.62)
	var x_rim_sp := lado * (hw * 0.88)
	for i in range(5):
		var ang_base := TAU * float(i) / 5.0
		for dir_v: float in [-1.0, 1.0]:
			var a_hub: float = ang_base + dir_v * 0.10
			var a_rim: float = ang_base + dir_v * 0.25
			var p_a := Vector3(x_hub, 0.052 * cos(a_hub), 0.052 * sin(a_hub))
			var p_b := Vector3(x_rim_sp, (r_in + 0.008) * cos(a_rim), (r_in + 0.008) * sin(a_rim))
			_tubo(st_rim, p_a, p_b, 0.011, 0.012)

	_caja(st_rim, Vector3(lado * (hw * 0.68), 0.0, 0.0), Vector3(0.035, 0.10, 0.10))
	_caja(st_cap, Vector3(lado * (hw * 0.84), 0.0, 0.0), Vector3(0.012, 0.056, 0.056))

	var x_d := lado * (hw * 0.28)
	var r_d := 0.190
	for k in range(segs):
		var a0 := TAU * float(k) / float(segs)
		var a1 := TAU * float((k + 1) % segs) / float(segs)
		var c := Vector3(x_d, 0.0, 0.0)
		var p0 := Vector3(x_d, r_d * cos(a0), r_d * sin(a0))
		var p1 := Vector3(x_d, r_d * cos(a1), r_d * sin(a1))
		if lado > 0.0:
			_tri(st_disc, c, p1, p0)
		else:
			_tri(st_disc, c, p0, p1)

	var malla := ArrayMesh.new()
	st_goma.generate_normals()
	st_goma.set_material(mat_goma)
	st_goma.commit(malla)
	st_rim.generate_normals()
	st_rim.set_material(mat_llanta)
	st_rim.commit(malla)
	st_disc.generate_normals()
	st_disc.set_material(mat_disco)
	st_disc.commit(malla)
	st_cap.generate_normals()
	st_cap.set_material(mat_centro)
	st_cap.commit(malla)
	return malla


# ==============================================================================
# UTILIDADES GEOMÉTRICAS
# ==============================================================================
static func _tri(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	s.add_vertex(a)
	s.add_vertex(b)
	s.add_vertex(c)


static func _quad(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	if a.distance_squared_to(b) + a.distance_squared_to(d) < 1e-9:
		return
	for p in [a, c, b, a, d, c]:
		s.add_vertex(p)


static func _quad_espejo(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_quad(s, a, b, c, d)
	var m := Vector3(-1, 1, 1)
	_quad(s, d * m, c * m, b * m, a * m)


static func _tapa(s: SurfaceTool, anillo: PackedVector3Array, delantera: bool) -> void:
	var c := Vector3.ZERO
	for p in anillo: c += p
	c /= anillo.size()
	var m := Vector3(-1, 1, 1)
	for k in range(anillo.size() - 1):
		var p := anillo[k]
		var q := anillo[k + 1]
		if delantera:
			for v in [c, p, q, c, q * m, p * m]: s.add_vertex(v)
		else:
			for v in [c, q, p, c, p * m, q * m]: s.add_vertex(v)


static func _caja(s: SurfaceTool, c: Vector3, t: Vector3) -> void:
	var h := t * 0.5
	var v := [
		c + Vector3(-h.x, -h.y, -h.z), c + Vector3(h.x, -h.y, -h.z),
		c + Vector3(h.x,  h.y, -h.z),  c + Vector3(-h.x, h.y, -h.z),
		c + Vector3(-h.x, -h.y,  h.z), c + Vector3(h.x, -h.y,  h.z),
		c + Vector3(h.x,  h.y,  h.z),  c + Vector3(-h.x, h.y,  h.z),
	]
	for q in [[0, 3, 2, 1], [4, 5, 6, 7], [0, 4, 7, 3], [1, 2, 6, 5], [3, 7, 6, 2], [0, 1, 5, 4]]:
		_quad(s, v[q[0]], v[q[1]], v[q[2]], v[q[3]])


static func _caja_espejo(s: SurfaceTool, c: Vector3, t: Vector3) -> void:
	_caja(s, c, t)
	_caja(s, Vector3(-c.x, c.y, c.z), t)


static func _caja_rot(s: SurfaceTool, c: Vector3, t: Vector3, rot: Vector3) -> void:
	var b := Basis.from_euler(rot)
	var h := t * 0.5
	var loc := [
		Vector3(-h.x, -h.y, -h.z), Vector3(h.x, -h.y, -h.z),
		Vector3(h.x,  h.y, -h.z),  Vector3(-h.x, h.y, -h.z),
		Vector3(-h.x, -h.y,  h.z), Vector3(h.x, -h.y,  h.z),
		Vector3(h.x,  h.y,  h.z),  Vector3(-h.x, h.y,  h.z),
	]
	var v := []
	for p in loc: v.append(c + b * p)
	for q in [[0, 3, 2, 1], [4, 5, 6, 7], [0, 4, 7, 3], [1, 2, 6, 5], [3, 7, 6, 2], [0, 1, 5, 4]]:
		_quad(s, v[q[0]], v[q[1]], v[q[2]], v[q[3]])


static func _caja_rot_espejo(s: SurfaceTool, c: Vector3, t: Vector3, rot: Vector3) -> void:
	_caja_rot(s, c, t, rot)
	_caja_rot(s, Vector3(-c.x, c.y, c.z), t, Vector3(rot.x, -rot.y, -rot.z))


static func _tubo(s: SurfaceTool, a: Vector3, b: Vector3, rx: float, ry: float) -> void:
	var d := b - a
	if d.length() < 1e-4:
		return
	var dir := d.normalized()
	var up := Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT
	var side := dir.cross(up).normalized() * rx
	var perp := side.normalized().cross(dir).normalized() * ry
	var ra := [a - side - perp, a + side - perp, a + side + perp, a - side + perp]
	var rb := [b - side - perp, b + side - perp, b + side + perp, b - side + perp]
	for k in range(4):
		var k2 := (k + 1) % 4
		_quad(s, ra[k], ra[k2], rb[k2], rb[k])
	_quad(s, ra[0], ra[3], ra[2], ra[1])
	_quad(s, rb[0], rb[1], rb[2], rb[3])


static func _tubo_espejo(s: SurfaceTool, a: Vector3, b: Vector3, rx: float, ry: float) -> void:
	_tubo(s, a, b, rx, ry)
	_tubo(s, Vector3(-a.x, a.y, a.z), Vector3(-b.x, b.y, b.z), rx, ry)
