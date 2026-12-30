# Carreteras — Lotus Emira (escala 1:1)

Edición dedicada de **Carreteras de España 1:1** protagonizada por el **Lotus Emira First Edition (2022) 3.5 V6 Supercharged (400 CV, 430 Nm, 1.525 kg, tracción trasera RWD)**, sobre todas las carreteras reales del proyecto (trazado real de OpenStreetMap + relieve real LiDAR MDT05 del IGN + ortofoto PNOA, tráfico, glorietas, biondas, señalización y piloto automático con adelantamientos).

## ▶ Jugar online (GitHub Pages)
**[https://davizz-dev13.github.io/carreteras-lotus-emira/](https://davizz-dev13.github.io/carreteras-lotus-emira/)**

## ▶ Descargar versión completa para Windows (.exe)
**[Carreteras-Lotus-Emira-windows.zip](https://github.com/Davizz-dev13/carreteras-lotus-emira/releases/download/windows-latest/Carreteras-Lotus-Emira-windows.zip)**
(Incluye todas las zonas con paisaje PNOA y el mapa abierto de la Comunidad de Madrid. Descomprime el zip y ejecuta `Carreteras-Lotus-Emira.exe`.)

## Especificaciones integradas del Lotus Emira First Edition
- **Motor:** 3.5 L V6 sobrealimentado (Toyota 2GR-FES), central longitudinal, **400 CV (294 kW) @ 6.500 rpm**, **430 Nm @ 2.800–6.200 rpm**, ralentí 900 rpm, limitador 7.200 rpm.
- **Prestaciones calibradas:** 0–100 km/h en ~4,2–4,5 s · velocidad máxima ~290 km/h (sin limitador).
- **Transmisión:** Caja de 6 velocidades + marcha atrás (`3.538 / 1.913 / 1.407 / 1.091 / 0.831 / 0.738`, R `-3.831`, grupo final `3.777`), tracción trasera RWD con control de tracción y ESC deportivo.
- **Cotas y masas reales:** 4.412 × 1.989 × 1.233 mm · batalla 2.575 mm · 1.525 kg · ruedas r = 0,336 m (llanta 20").
- **6 colores oficiales:** Seneca Blue (`#0a2a6e`), Hethel Yellow (`#c7a518`), Magma Red (`#6e1010`), Pearl White (`#f2f6f8`), Shadow Grey (`#646b71`) y Dark Verdant (`#2e4f4b`).
- **Sonido real V6 Supercharged:** Mezcla multicapa en tiempo real con los 11 samples WAV del Lotus Emira (ralentí, medio, alto A/B, silbido del compresor, blips en cambios de marcha y petardeo en retención alta), filtrado en cabina y abierto en exterior.
- **Modelo 3D esculpido:** Carrocería de motor central con paquete Black Pack, entradas laterales, vano motor V6 visible bajo la luneta, llantas forjadas de 10 radios con pinzas de freno, pilotos LED de freno, cabina interior con volante animado y retrovisor interior funcional.

## Zonas incluidas
- **Puerto de Navacerrada** (M-601 / CL-601 y entorno, Madrid/Segovia)
- **A-308** Iznalloz – Darro (Granada)
- **GR-8101** Sierra de Baza (Granada)
- **Baza – Úbeda** (A-315 · JA-7201 · A-322 · A-401, 112,3 km)
- **M-406**
- **Comunidad de Madrid · mapa abierto** (solo versión `.exe` Windows)

## Mandos
- **Teclado:** `W`/`↑` acelerar · `S`/`↓` frenar (parado: marcha atrás) · `A`/`D` o `←`/`→` girar · `G`/`T` bajar/subir marcha (cambio manual secuencial; mantener `T` vuelve a automático) · `P` piloto automático · `O` adelantar · `V` cámara (persecución / cabina) · `R` volver a la carretera · `N` silenciar motor · `Esc` pausa.
- **Mando PS4 / Gamepad:** `R2` acelerar · `L2` frenar · stick izq. dirección · stick der. mirar alrededor · `L1`/`R1` levas · `△` piloto · `□` adelantar · `○` cámara.

## Abrir en Godot
Probado con **Godot 4.7.2 estable** (renderer Compatibility / OpenGL 3.3). Importa `juego/project.godot` y pulsa `F5`.
