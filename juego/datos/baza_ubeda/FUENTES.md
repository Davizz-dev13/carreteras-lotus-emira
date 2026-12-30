# Zona baza_ubeda · Baza – Úbeda (A-315 · JA-7201 · A-322 · A-401)

Ruta 1:1 continua de **112.315 km** entre Baza (Granada) y Úbeda (Jaén), siguiendo el corredor real:
- **A-4201** y enlace **A-92NR3** (~4,1 km): salida oeste de Baza hasta el inicio de la A-315 junto a la A-92N.
- **A-315** (~55,6 km): Baza → Zújar → Embalse del Negratín → Cuevas del Campo → Pozo Alcón → Huesa.
- **JA-7201** (~13,4 km): Huesa (Calle Úbeda) → enlace con la A-322.
- **A-322** (~17,2 km) + travesía secundaria de Jódar (~1,4 km: Ctra. de Jódar a Cazorla → Calle Olivo → Calle Juan Martín).
- **A-401** (~20,0 km): Jódar → Puente de Calancha sobre el río Guadalquivir → Glorieta de Jódar → entrada de Úbeda.

Altitud real: **327.0–980.0 m** · pendiente máxima en 100 m: **-11.2 %** · radio mínimo: **6.0 m**.

## Fuentes (todo real salvo lo marcado)
- **Trazado y red viaria:** © colaboradores de OpenStreetMap (ODbL), extracto de Andalucía (2026-11-23). Encadenado dirigido continuo sin huecos ni retrocesos (0 uniones inventadas).
  - *Nota Puente de Calancha (A-401, río Guadalquivir):* en el extracto OSM del 2026-11-23 los 11 tramos del puente y sus accesos figuraban temporalmente como `highway=construction` (`opening_date=2026-12-07`, obras de emergencia de la Junta de Andalucía en fase de reapertura). Se han restaurado a `primary` (`ref=A-401`) conservando su geometría y rasante reales de puente para mantener transitable la A-401 sin desvíos por caminos sin asfaltar.
- **Vías secundarias:** 1.143 vías asfaltadas reales de OSM (`motorway`..`unclassified` y `*_link`, sin calles `residential` urbanas) dentro de un corredor de 1,8 km a cada lado de la ruta, divididas en `vias_1.json` y `vias_2.json` (≤ 3 MB por archivo). 23 puentes/túneles suavizados entre estribos (`pipeline/rasante_puentes.py`).
- **Glorietas:** 40 anillos continuos reales de OSM completados con `pipeline/glorietas_completas.py` (34 arcos completados).
- **Relieve (MDT):** IGN MDT05 (CNIG/IGN, LiDAR PNOA, malla 5 m, WCS `servicios.idee.es`) — CC BY 4.0 scne.es. En el juego: 273 teselas de 2×2 km a paso de 20 m cubriendo el corredor real (±3,8 km alrededor de la ruta, evitando teselas vacías en las esquinas del rectángulo).
- **Paisaje lejano (solo escritorio, Gráficos alto):** IGN MDT25 remuestreado a 100 m (20 km de margen alrededor del corredor, 245–2.375 m: Sierra de Baza, Sierra de Cazorla y Sierra Mágina) + ortofoto real IGN PNOA máxima actualidad (`orto_cerca.jpg` y `orto_lejos.jpg`, ≤ 3 MB cada una). Cota de nieve de invierno SUPUESTA (~1.800 m).
- **Límites de velocidad, carriles 2+1 y adelantamiento:** `pipeline/extras_zona.py` a partir de `maxspeed`, `lanes` y `landuse=residential` de OSM (6 tramos reales con carril adicional 2+1; genéricos legales marcados con `fuente="por_defecto_legal"` → `*` en el juego).
- **Señales de tráfico:** 138 señales reales de STOP (16) y Ceda el Paso (122) + marcas viales colocadas en accesos reales y glorietas (`pipeline/senales_cruces.py`, verificadas con `senales_comprobar.py`: 0 incidencias).
- **Quitamiedos:** extracción OSM (`pipeline/quitamiedos.py`); en el juego `quitamiedos.gd` genera además bionda continua en todos los km respetando cruces y glorietas.
- **Árboles:**
  - Web / Gráficos bajo (`arboles/`): 45.600 árboles dentro de bosques reales de OSM (`landuse=forest` / `natural=wood`), despejados ≥ 6 m de cualquier calzada.
  - Escritorio Gráficos alto (`paisaje/arboles/`): 393.920 árboles donde ESA WorldCover 10 m 2021 v200 marca cubierta arbórea (46,0 % del entorno: olivares de Jaén y pinares de montaña), © ESA WorldCover project / Contains modified Copernicus Sentinel data (2021), CC BY 4.0. Densidad aproximada (25 % junto a la ruta ≤ 300 m, 6 % más lejos; siempre ≥ 6 m de cualquier calzada).
