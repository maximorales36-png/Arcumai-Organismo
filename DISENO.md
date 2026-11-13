# DISENO.md — Cultivo (nombre provisorio)

## 1. Qué es

Una instalación musical jugable para el arcumai. Un espacio oscuro donde flotan organismos tipo micelio. Cada organismo es una pequeña red cerrada por la que circula un pulso; cada vez que el pulso llega a un nodo, el nodo suena. La persona deforma los organismos, los conecta entre sí y los hace crecer, y la música emerge de cómo se relacionan.

**La idea central:** un gesto local tiene consecuencias globales. Mover un nodo cambia cómo se reparte el tiempo en todo el organismo, y a través de los puentes eso se propaga a los otros.

**Referencias:** *Electroplankton* (Toshio Iwai), en particular *Hanenbow*, de donde sale la idea de que mover una pieza cambia toda la secuencia. Las redes de micelio y el juego *Spore* para lo visual.

## 2. Contexto de uso

- Una sola persona, sesiones de 2 a 5 minutos, público mayormente estudiantes.
- Sin instrucciones: todo se descubre jugando.
- Hardware: mini PC Linux (Fedora), pantalla, parlante propio, joystick arcade + 4 botones (USB, sin drivers).
- No se premia la práctica ni el conocimiento musical. Se agarra como se agarra un juguete.

## 3. Principios de diseño

1. **Un gesto, consecuencias globales.** Cada acción debe repercutir más allá del elemento que se toca.
2. **El tiempo se ve.** La distancia entre nodos es duración. Se tiene que poder entender mirando, con el sonido apagado.
3. **Descubrir, no explicar.** Toda entrada produce una respuesta visible y audible en menos de 1 segundo. Un botón nunca "no hace nada": si la acción es imposible, hay una respuesta de rechazo (ver ESPECIFICACION, R-31).
4. **Siempre consonante.** Cualquier combinación de notas suena bien (tonalidad fija por sesión y colores compatibles). No hay forma de "hacerlo mal".
5. **Poco y claro.** Cuatro botones y un joystick, verbos fijos. Si una regla necesita explicación, se simplifica la regla.

## 4. Entidades

- **Mundo:** el espacio donde flotan los organismos. Fondo oscuro, partículas lentas (esporas/plancton) con parallax.
- **Organismo:** una red cerrada de N nodos, con N entre 2 y 8. N lo elige la persona al sembrarlo. Un organismo siempre dura exactamente N pulsos por vuelta (ciclo fijo).
- **Nodo:** un punto del organismo. Cuando el pulso llega, suena. Tiene un sonido (variante de la familia del organismo) y una altura (nota).
- **Hifa:** el filamento curvo entre dos nodos consecutivos. Su largo determina cuánto tiempo tarda el pulso en recorrerla (ver ESPECIFICACION, sección 3).
- **Pulso:** la señal que recorre el organismo en una dirección. Cada organismo tiene uno.
- **Nodo origen:** el nodo donde empieza cada vuelta. Cae siempre en el primer tiempo del ciclo.
- **Puente:** filamento dirigido de un organismo A a un organismo B. Cuando el nodo emisor de A suena, el nodo receptor de B suena como eco, un instante después.

## 5. Aspecto visual

### 5.1 Orgánico, no geométrico

- No hay polígonos ni formas regulares. Los nodos se ubican con irregularidad orgánica y las hifas son curvas suaves con curvatura distinta cada una.
- El organismo respira: los nodos oscilan apenas en forma cosmética (esta oscilación **no** entra en el modelo ni altera tiempos).
- El tamaño crece con N (más pulsos = organismo más grande).
- La cantidad de nodos se lee contando los bulbos.
- Cada organismo tiene un matiz visual propio según su familia de sonido. El color pentatónico (R-24) es otra cosa: define las notas, no el matiz.

### 5.2 Cómo se entiende la circulación del pulso (sin formas geométricas)

El pulso es una **cabeza luminosa con cola**. La dirección se lee de cuatro maneras que se refuerzan entre sí:

1. **Cabeza y cola:** punta brillante y estela que se desvanece hacia atrás, como un cometa.
2. **Flujo en las hifas:** motas tenues que derivan por el filamento en el sentido de circulación.
3. **Anticipación en los nodos:** el nodo se hincha levemente en el tick previo a la llegada y estalla (flash y onda) al sonar.
4. **Nodo origen:** más grande y con un halo propio, para que se perciba dónde "empieza" la vuelta.

Criterio de éxito `[OJO]`: con el sonido apagado, una persona que nunca vio el juego puede señalar en menos de 10 segundos hacia dónde circula el pulso.

### 5.3 Dos escalas

- **Macro:** se ven todos los organismos flotando y pulsando. El seleccionado tiene un aura suave. Los puentes se ven como filamentos luminosos tensados entre organismos; los pulsos de eco viajan por ellos.
- **Micro:** zoom al organismo seleccionado, centrado. Los demás quedan fuera de cuadro o desenfocados al fondo.
- La transición entre ambos es una animación de cámara de 0,5 s.

## 6. Sonido

- **Motor:** audio nativo de Godot (muestras con `AudioStreamPlayer`, buses y efectos). No se usa Wwise en esta versión (ver Supuestos).
- **Familias de sonido:** cada organismo pertenece a una familia (3 al inicio, con 4 variantes cada una: nota, cross-stick, bombo y silencio). Maxi aporta las muestras; hasta entonces se usan placeholders sintetizados.
- **Altura (nota):** depende de la altura vertical del nodo dentro del organismo, cuantizada a una escala. Más arriba = más agudo. Las percusiones (cross-stick y bombo) suenan a altura fija; el silencio mutea el nodo.
- **Registro:** más pulsos = organismo más grande = registro más grave. Esto además separa las capas en la mezcla.
- **Tonalidad y color:** cada sesión sortea una tonalidad madre mayor. Cada organismo recibe uno de cinco colores pentatónicos compatibles (por ejemplo, en Do mayor: Do mayor, Re menor, Mi menor, Sol mayor y La menor), distinto de los demás organismos vivos. La tonalidad no cambia durante la sesión.
- **Mezcla por foco:** en Micro, el organismo enfocado suena completo y los demás quedan atrás (menos volumen, más oscuros). En Macro todos suenan por igual. La distancia visual es distancia sonora.

## 7. Controles

El joystick es un control de navegación, no de apuntado. Los botones son verbos fijos: **B1 cambiar de vista**, **B2 crear/mover**, **B3 conectar/cambiar**, **B4 borrar/filtrar**.

### Macro

| Entrada | Efecto |
|---|---|
| Joystick | Selecciona el organismo vecino en esa dirección |
| B1 (tap) | Zoom in al organismo seleccionado (pasa a Micro) |
| B2 (mantener) + Joystick izq/der | Siembra un organismo nuevo. Arranca con N=2 sonando; izq/der cambia N (2 a 8) en vivo; soltar confirma |
| B3 (mantener) + Joystick dirección | Crea (o quita, si ya existe) un puente desde el organismo seleccionado hacia el vecino en esa dirección |
| B4 (mantener 0,6 s) | Disuelve el organismo seleccionado (no se puede disolver el último) |

### Micro

| Entrada | Efecto |
|---|---|
| Joystick | Selecciona el nodo contiguo en esa dirección |
| B1 (tap) | Vuelve a Macro |
| B2 (mantener) + Joystick | Arrastra el nodo seleccionado (cambia altura = nota, y reparte de otra forma el tiempo entre hifas) |
| B2 (tap, sin mover) | Convierte el nodo seleccionado en nodo origen (rota todo el patrón respecto del tiempo fuerte) |
| B3 (tap) | Cambia el sonido del nodo seleccionado: cicla nota → cross-stick → bombo → silencio |
| B4 (mantener) + Joystick arriba/abajo | Filtro de timbre del organismo (más arriba = más brillante). El valor queda donde se lo dejó |

### Cancelar
Con B2 mantenido (sembrando), presionar B4 cancela la siembra.

## 8. Flujo de una sesión

1. **Estado inicial:** vista Micro, un organismo (N=4) ya vivo y sonando con una sola familia. No hay pantalla de título ni instrucciones.
2. La persona juega. No hay fin: la sesión termina cuando se va.
3. **Reinicio por inactividad:** tras 90 s sin ninguna entrada, el juego se reinicia al estado inicial con un fundido. Mientras tanto la música sigue sonando (es una instalación).
4. Cada sesión sortea de nuevo la tonalidad madre; los organismos reciben colores pentatónicos compatibles.

## 9. Decisiones

### Tomadas por Maxi
- Juego completamente nuevo, en proyecto nuevo, con la misma forma de input que el primero.
- Ciclo fijo: cada organismo dura siempre N pulsos; mover nodos reparte el tiempo entre tramos. El ciclo elástico queda como experimento posterior.
- Organismos de 2 a 8 pulsos, elegidos por la persona.
- Interacción entre organismos por puentes.
- Visual orgánico, sin formas geométricas.
- Mapeo de teclado para desarrollo: W A S D = joystick, H J K L = botones 1 a 4.

### Supuestos de diseño (propuestos por el análisis; confirmar o ajustar a oído)
- Audio con Godot nativo, sin Wwise.
- Altura de la nota = posición vertical del nodo (un mismo gesto cambia nota y ritmo interno).
- Arranque con un organismo ya sonando en Micro, no con pantalla vacía.
- Los puentes son de **eco** (el receptor suena pero el pulso no se propaga). El eco no dispara otros puentes.
- Tempo inicial 100 BPM, máximo 5 organismos, máximo 6 puentes, 16 voces simultáneas (todos valores ajustables, ver `config.gd`).
- Gesto "nodo origen" (B2 tap en Micro) incluido en v1.
- Reinicio por inactividad a los 90 s.

### Registro de cambios

**2026-11-04**
- Correcciones a `ESPECIFICACION.md` pedidas por Maxi: T-07 aplica solo a ediciones de **posición** (el cambio de origen lo cubre T-10); R-33 define que al cambiar `n` durante la siembra se recalculan `C`, `t` y `S`, el ancla se recalcula como en R-17 y se reinician los `fired`. Se agregan T-19 (R-21) y T-20 (R-13/R-20).
- Consecuencia audible de la corrección de R-33: cambiar `n` durante la siembra reinicia la fase del organismo. Se evalúa a oído en M6.
- Entorno de desarrollo: Godot 4.7.2; los tests se corren con `tools\run_tests.ps1`, que es el único archivo con la ruta del binario.
- Proceso: repositorio git con un commit por hito; `config.gd` es `class_name Config` con `const`; el azar se inyecta por constructor.

**2026-11-04 (M0)**
- Renderer `gl_compatibility`: la mini PC del arcumai no es de alta gama y el juego es 2D; es el que menos riesgo tiene en Fedora.
- Resolución base 1280×720 con `canvas_items` + `expand`: el layout se adapta al viewport, la resolución real se fija en M9.
- Input mapeado por `physical_keycode`: funciona igual con cualquier distribución de teclado.
- Contrato de tests: cada `tests/test_*.gd` extiende `RefCounted` y expone `run() -> Array[Dictionary]`; `run_tests.gd` los descubre solo.

**2026-11-04 (M1)**
- Hardware del arcumai: Intel i3, 8 GB de RAM y GPU **AMD Radeon HD 7770 GHz** (2012). No tiene Vulkan confiable en Linux, así que `gl_compatibility` no es una preferencia sino una necesidad; el juego no debe depender de una GPU moderna.
- El click del metrónomo de M1 se genera en memoria (`src/audio/click_stream.gd`), sin archivos binarios. Las muestras definitivas llegan en M3 (R-25).
- Beat en base 1: el tick 1 abre el primer beat; el tick 0 es el instante cero y no suena.
- El wrapper de tests importa el proyecto en cada corrida: sin eso un `class_name` nuevo no se registra y los tests no compilan.

**2026-11-04 (M2)**
- R-20 y R-12 no fijan magnitudes de geometría (jitter angular/radial, curvatura). Quedaron como constantes ajustables en `Config`: jitter angular 3°–12°, radial 8 % de `R_MAX`, curvatura 0,10–0,25 de la cuerda (n=2: 0,25–0,35). Confirmar a ojo en M4.
- Los signos del jitter angular alternan por índice: garantiza "nunca polígono regular" en vez de depender de que dos jitters al azar no se cancelen (en n=2 eso pasaba seguido).
- Las hifas se modelan como Bézier cúbica con los dos manejadores corridos al mismo lado; el largo sale de `Curve2D.get_baked_length()` (R-13).
- `distribute_ticks` es una función pura estática: el reparto de R-14 se testea sin geometría real.
- Los tests de geometría usan tolerancia de 1e-3: `Vector2` es float de 32 bits y normalizar deja ~2e-5 de error, que no es violar la regla.

**2026-11-04 (M3)**
- La tonalidad madre se sortea una vez por sesión con el RNG de la sesión y los colores se reparten entre los organismos vivos (R-24). `PitchMapping` recibe la escala y la raíz del color como parámetros: el mapeo no guarda estado ni conoce escenas.
- `PitchMapping` reproduce la fórmula de R-23 tal cual. `BASE_MIDI(n)` solo cambia de octava (C4, C3, C2) para no sacar a ningún organismo de la tonalidad madre; con la raíz del color sumada, el extremo superior (n=2, raíz 11, grado 7) llega a midi 88 y el inferior (n=8, raíz 0, grado 0) a midi 36. El registro por N se evalúa a oído en V-06.
- `VoiceAllocator` (política pura, testeable headless) está separado de `VoicePool` (Node con los `AudioStreamPlayer`). T-14 testea la política, que es donde vive la regla de R-29.
- Los placeholders de R-25 se generan con `tools/generate_placeholders.gd` y se versionan en `audio/placeholder/` con el nombre `family_<familia>_<variante>.wav`. Las muestras reales irán en `audio/<familia>/<variante>.wav`.
- La escena de depuración usa una semilla fija (`DEV_SEED`) para que la geometría, la tonalidad y los colores sean los mismos en cada arranque. La vista dibuja puntos y hifas sin animación: el pulso y el flash son de M4.

**2026-11-04 (M4)**
- R-21 se implementa como `OrganismModel.pulse_at(phi_f)`: lectura pura de `S`, `t`, `origin` y el ciclo, sin nodos ni efectos. Devuelve la hifa en curso y el progreso `u`; T-19 lo verifica en todo el ciclo, incluida la fracción de tick, y contra los disparos reales.
- La fracción de tick sale de `Clock.fraction()`, el mismo acumulador que decide los ticks: la vista no lleva un tiempo paralelo. El `delta` solo mueve el suavizado de 80 ms, el brillo y las motas.
- El suavizado de R-21 se aplica a la posición 2D de la cabeza, no a `phi`: así absorbe tanto el cruce de fin de ciclo como los saltos por ediciones, sin tocar el tiempo musical.
- La vista de depuración usa escala fija 3×: a 1:1 el organismo mide ~130 px y el pulso no se puede juzgar. El zoom animado con cámara es M7; esto es solo para poder evaluar V-01 y V-02.
- Las constantes visuales (radios, respiración, anticipación, flash, velocidad de las motas, colores por familia) viven en `organism_view.gd`: son cosméticas y se ajustan a ojo.
- Las motas de flujo usan fases fijas por índice en vez de RNG: son puramente visuales y así la vista es estable sin inyectar azar.
- `VoicePool._exit_tree` corta las voces al desmontarse. Sin eso, una nota sonando al cerrar deja vivo el `AudioStreamWAV` y ensucia la consola de salida.

**2026-11-04 (M5)**
- La navegación por vecindad (R-30) es una función pura (`Selection.pick`), compartida por nodos y organismos: recibe la referencia, la dirección y los candidatos, y devuelve el índice. La usa Micro ahora y Macro en M6.
- El auto-repetición del joystick se mide en segundos con el `delta` de la escena, no con `Timer` ni con ticks: es una regla de entrada, no de tiempo musical. `NAV_REPEAT_FIRST_MS` y `NAV_REPEAT_MS` ya estaban en `Config`; el router solo los consume.
- Los botones se procesan antes que el joystick en cada frame: si B1 y un empuje llegan juntos, el gesto ya está activo y el empuje cuenta como arrastre, no como navegación (R-32).
- R-32 se interpreta sobre el joystick, no sobre la posición: si el joystick estuvo fuera de cero en algún momento de la pulsación, fue arrastre aunque la geometría haya impedido mover el nodo. Así un tap nunca cambia el origen por accidente.
- El tap de B1 se decide al soltar (R-32). No hay umbral de tiempo: lo que distingue tap de arrastre es si hubo empuje.
- B2 toca de inmediato la variante nueva con el mismo camino que un disparo normal. La especificación no pide un preview, pero sin él el cambio no tendría respuesta audible hasta el próximo ciclo (criterio `[OJO]` de M5: menos de 1 s).
- El brillo (R-26, R-35) vive en la sesión y se aplica al bus del organismo (`OrganismBus`), no a las voces: cuando haya varios organismos cada uno tendrá su bus y su filtro. El mapeo `cutoff_hz = 800 * 20 ^ brillo` es el de la especificación.
- B4 todavía no cambia de vista (Macro es M6): por ahora produce rechazo (R-31), que es lo que el plan permite.
- El rechazo usa el mismo pool de voces que las notas, a -18 dB, y el temblor de 150 ms se dibuja en la vista sobre el nodo seleccionado. Ningún botón queda sin respuesta.
- La selección se dibuja como un anillo alrededor del nodo; el temblor es cosmético y no toca la geometría del modelo.

**2026-11-04 (M6)**
- El mundo Macro vive en `World` (`RefCounted`): lista de `OrganismState`, selección por vecindad, siembra, disolución y deriva. La escena solo traduce gestos y dibuja; las reglas quedan testables headless.
- `OrganismModel` guarda una semilla propia de geometría y `rebuild(n, tick)` regenera la forma con esa semilla, recalcula `C`, `t` y `S`, mueve el ancla al próximo múltiplo de `TICKS_PER_BEAT` y reinicia los disparos (R-33). Así cambiar N y volver no deja un organismo distinto.
- Las familias se asignan por turno (R-25), no al azar: con tres organismos siempre hay una de cada una y la polimetría se puede juzgar.
- La posición de siembra sale de 20 candidatas al azar; se elige la que maximiza la distancia mínima a los organismos existentes (R-33). Si el mundo está lleno, B2 rechaza (R-31) y no se crea nada.
- La deriva (R-38) es cosmética: velocidad y rumbo se resortean cada 2–5 s con el RNG inyectado y solo se mueve la posición de mundo; no toca modelo, tiempos ni audio. El delta solo anima.
- Macro y Micro son estados de la escena, con corte directo (la cámara animada es M7). B1 entra a Micro y B4 vuelve; al cambiar de vista se cortan los gestos a medias (`reset_gestures`).
- B4 en Macro mantiene la disolución: a 1 s se elimina el organismo; soltar antes lo recupera. El desvanecimiento es visual (`modulate.a`), no cambia el modelo.
- `VoicePool` enruta cada voz al bus de su organismo y `stop_bus` corta sus voces antes de `OrganismBus.dispose()`, para no dejar canales ni notas colgando al disolver.
- La vista Macro usa `MACRO_ORG_SCALE` de la especificación multiplicada por una constante cosmética de depuración (`MACRO_DEBUG_SCALE = 2.5`): a escala 0.3 los nodos medirían 1–2 px. La cámara de M7 reemplaza ese multiplicador.
- La escena de depuración arranca en Macro con tres organismos (N = 3, 4, 5) para juzgar V-02 y la polimetría. El estado inicial definitivo (uno solo en Micro) es M9.
- B3 en Macro (puentes) todavía produce rechazo: los puentes son M8.
- Al salir con notas sonando, Godot puede reportar `AudioStreamWAV`/`AudioStreamPlaybackWAV` filtrados: es el bug conocido del `AudioServer`, que retiene el playback hasta el próximo mix y al cerrar no lo hay. No es un ciclo del proyecto y no afecta al runner.

**2026-11-04 (M7)**
- La cámara es un parámetro `_zoom` de 0 a 1 que avanza en `ZOOM_TIME_S`; la escena interpola el encuadre entre el mundo entero (Macro) y el organismo seleccionado centrado (Micro). No se mueve ningún nodo: cambia la transformación de `WorldLayer`.
- La escala de dibujo de los organismos no cambia entre vistas: `MACRO_ORG_SCALE` (con el multiplicador de legibilidad de la escena de desarrollo) y la cámara hacen el resto. Así el zoom es continuo y no hay saltos de escala.
- El encuadre usa una curva suave solo para la cámara; el parámetro llega a los extremos en 0,5 s. El modo de input cambia en el acto, así B1/B4 responden aunque la cámara esté a mitad de camino; si se cambia de idea, la cámara reorienta sin saltar.
- El aura del organismo seleccionado se apaga en la primera mitad del zoom para que no quede un círculo enorme alrededor del organismo agrandado.
- R-36 vive en `OrganismBus`: volumen de bus y corte del pasabajos con fundido de `FOCUS_FADE_S`. El volumen se interpola en dB y el corte en escala logarítmica (en Hz lineales el cierre se siente de golpe al final).
- En Macro todos los buses quedan a 0 dB y con su corte propio; en Micro solo el enfocado, y los demás a `FOCUS_OTHERS_DB` y `min(corte propio, FOCUS_OTHERS_LPF_HZ)`. El brillo sigue mandando sobre el corte propio (R-26).
- El bus de cada organismo ya existía desde M6; M7 le agrega el estado de foco y el fundido. El metrónomo y el rechazo siguen en Master, fuera de la mezcla por foco.
- Se mantiene `MACRO_DEBUG_SCALE` de la escena de desarrollo: a `MACRO_ORG_SCALE = 0.3` y 1280x720 los nodos quedan en ~1,4 px y V-02 no se lee. La calibración final depende de la resolución del arcumai (M9).
- M7 no tiene criterio `[SCRIPT]`; la cámara y la mezcla se verificaron con un script temporal (borrado) y quedan para V-03/V-09. Si se quiere cubrir R-36 por script, propongo `T-21`.

**2026-11-05 (corrección de R-30)**
- La selección por vecindad elige, dentro del cono de 60°, el organismo **más cercano**; a igual distancia, el mejor alineado. Antes ganaba siempre el de menor ángulo y con 5 organismos podía quedar uno inalcanzable: desde otro, en las 8 direcciones, siempre había un tercero un poco más alineado. Reproducido en 5 de 900 disposiciones reales (3 iniciales + 2 siembras con deriva).
- La regla anterior era literal a R-30, así que el cambio es de especificación: R-30 pasa a "el candidato más cercano dentro del cono de 60°; en empate, el de menor ángulo". Queda pendiente que Maxi actualice `ESPECIFICACION.md`.
- T-16 se reescribió para la regla nueva e incluye una disposición real de 5 organismos donde todos deben ser alcanzables desde todos.

**2026-11-05 (M8)**
- `Bridge` es solo el dato del puente (ids de origen/destino e índices de nodo emisor/receptor) y `BridgeNetwork` guarda la lista y la cola FIFO de ecos. Ambos son `RefCounted` y viven en `World`, así T-11/T-12 corren headless.
- Los nodos del puente se fijan al crearlo: el emisor es el nodo de A más cercano al centro de B y el receptor el de B más cercano al centro de A (coordenadas de mundo, menor índice en empate). La vista recalcula la posición de esos índices cada frame, así la deriva y el arrastre mueven el filamento sin tocar el núcleo.
- El eco se encola al disparar el nodo emisor y vence a `T + BRIDGE_DELAY_TICKS`. Se entrega en `World.flush_echoes` después de que todos los organismos evaluaron sus disparos (R-04) y se descarta si A o B ya no existen. Un eco no encola otros ecos: sin contagio.
- Quitar un puente con B3 cancela sus ecos pendientes; disolver un organismo elimina sus puentes y ecos recién cuando se elimina de verdad, no al empezar el desvanecimiento. Ambas cosas fueron consultadas a Maxi.
- El gesto de B3 usa el **cambio de dirección** del joystick (sin auto-repetición) mientras B3 está apretado, y el joystick no navega en ese lapso. Si B3 se aprieta con el joystick ya inclinado, espera al próximo cambio de dirección.
- El eco se dibuja como un punto que recorre la misma curva que el filamento durante los dos ticks de retardo, usando `Clock.tick` + `Clock.fraction()`: la vista no lleva un tiempo propio. El color sale de la familia del organismo de origen.
- `OrganismModel.emit_echo` emite `node_fired(..., is_echo = true)` sin tocar `fired`, el origen ni el ancla: un eco suena pero no altera el ciclo del receptor.
- La escena de depuración muestra la cantidad de puentes en el overlay.

**2026-11-05 (M9)**
- El estado inicial de una sesión es un organismo `N_DEFAULT` de la familia 0 en Micro, ya sonando y sin puentes. La escena arranca con la cámara ya en Micro (`_zoom = 1`) y el modo de input en Micro.
- Cada sesión sortea la tonalidad madre y los colores con una semilla nueva (`Time.get_ticks_usec()`): la instalación no repite la misma pieza. No se usa el RNG global; el `RandomNumberGenerator` se inyecta igual que en el resto del núcleo.
- R-37 vive en `SessionReset` (`RefCounted`): acumula tiempo sin entrada y dispara un fundido de 2 s. Avisa `reset_due` en el punto negro (1 s) para reconstruir el mundo mientras la pantalla está tapada; a los 2 s el velo vuelve a transparente. El reloj no se detiene.
- El reinicio crea un `World` nuevo con el tick actual (para anclar bien el organismo), reconecta las señales, reusa la vista de puentes y descarta las vistas y buses anteriores. Vuelve a Micro con un solo organismo.
- Una entrada sostenida (joystick inclinado o botón apretado) cuenta como actividad: `InputRouter.is_any_active()` evita que la instalación se reinicie mientras alguien interactúa sin generar flancos nuevos.
- El overlay de depuración se oculta en el export (`OS.is_debug_build()`): en la instalación no se ve tick, FPS ni estado interno. En el editor sigue visible para probar.
- Revisión de rechazos: B2 durante una disolución ahora rechaza (antes quedaba en silencio). El resto de las acciones imposibles ya respondían por R-31.
- El preset de export excluye `tests/`, `tools/` y `build/`. Se generó `build/linux/cultivo.x86_64` + `cultivo.pck` con Godot 4.7.2 en Windows; queda probarlo en Fedora y con el input real del arcumai.
- Se actualizó `ESPECIFICACION.md` R-30 y T-16 a la regla "más cercano dentro del cono", como pidió Maxi.
- R-37 quedó cubierto por **T-22** en `ESPECIFICACION.md` (aprobado por Maxi); el test se llama `test_session_reset.gd`.

**2026-11-05 (M9, ajuste de mezcla)**
- El limitador que se había puesto en el Master no estaba en el proyecto: `default_bus_layout.tres` existía vacío (Master con 0 efectos), por eso no hacía nada. Ahora el layout está versionado con un `AudioEffectHardLimiter` en el Master, techo −1 dB y pre-gain 0.
- `NODE_SAMPLE_DB` bajó de −6 a −9 dB para dejar 3 dB de headroom por voz. Medición fuera de línea con los WAV crudos (40 s): el peor caso de 5 organismos con ancla coincidente y 6 puentes pasaba de 1.67 de pico (4.4 dBFS, 1.83 % de muestras clipadas); con −9 dB queda en 1.18 (1.4 dBFS) y el limitador lo mantiene por debajo de −1 dBFS.
- R-36 no cambia: los buses de organismo siguen en 0 dB en Macro y en `FOCUS_OTHERS_DB` en Micro. El limitador es del Master, después de la suma de todos los buses.
- V-11 ("con 5 organismos y varios puentes la mezcla no se satura ni se vuelve barro") queda para probar a oído con el volumen real del arcumai.
- Se agregó `INSTRUCTIVO.md`: qué es el juego, qué hace cada botón, qué puede cambiar el jugador, cómo se reparte el tiempo y qué pasa en una sesión. Está pensado para explicar la instalación, no como pantalla de instrucciones.

**2026-11-05 (ajustes de Macro y Micro)**
- Macro: los organismos se dibujan 20 % más grandes (`MACRO_DEBUG_SCALE` de 2.5 a 3.0); el zoom de Micro no cambia.
- El tope de organismos sube de 5 a 6.
- R-33 cambia: B2 mantiene una carga de 2 s con un destello que crece en el punto de aparición. Al completarse nace el organismo y sigue el ajuste de `n` hasta soltar; soltar antes no crea nada. Después de crear uno hay un enfriamiento de 5 s antes de poder sembrar otro.
- Las siembras nacen con `N_SPAWN = 2`; el primer organismo de la sesión sigue siendo `N_DEFAULT = 4`.
- R-34: la disolución baja a 600 ms y muestra «borrando» abajo al centro, con el color del organismo.
- Micro: mientras B1 está apretado, el nodo seleccionado muestra flechas en las cuatro direcciones (ayuda visual de R-22).
- La cámara de Micro centra el centro visual del organismo (la caja que encierra sus nodos), no el origen, para que un nodo arrastrado lejos no lo saque de cuadro.
- Queda pendiente que Maxi actualice `ESPECIFICACION.md`: `MAX_ORGANISMS`, `N_SPAWN`, `SPAWN_HOLD_MS`, `SPAWN_COOLDOWN_S`, `DISSOLVE_HOLD_MS`, R-33/R-34 y T-17; se propone T-23 para la carga y el enfriamiento.
- Riesgo con 6 organismos y `MIN_ORG_DISTANCE = 350` en `WORLD_SIZE`: la deriva puede quedar trabada si dos organismos ya están más cerca que la distancia mínima. Se evalúa al probar.

**2026-11-05 (segunda tanda de ajustes de Macro y Micro)**
- El tope de organismos vuelve a 5 (Maxi cambió de idea sobre los 6).
- La carga de siembra baja de 2 s a 1,2 s: el destello llega antes y el organismo aparece más rápido.
- Durante el enfriamiento de 5 s, B2 ya no se rechaza: entra en "modo ajuste" y el joystick cambia la cantidad de nodos del organismo seleccionado. Si B2 sigue apretado cuando termina el enfriamiento, la carga arranca sola (si el mundo está lleno, rechaza).
- La cámara de Micro se aleja cuando el organismo no entra en cuadro: se calcula el radio de la caja de nodos y la escala baja hasta que el organismo completo entre (`MICRO_FIT_MARGIN = 0.8`). El encuadre de siempre no cambia; solo retrocede cuando un nodo se arrastra al borde.
- El brillo ahora es visual además de sonoro: bajar el parámetro de R-26/R-35 oscurece los nodos y apaga los brillos; subirlo por encima de 0.75 abre el halo. `BRIGHTNESS_DEFAULT` pasa de 0.7 a 0.8.
- El aviso de abajo al centro ahora tiene dos estados: «borrando» al disolver y «sembrando» mientras se carga o se ajusta el organismo nuevo. Ambos en el color del organismo.
- El metrónomo queda en −80 dB (inaudible) hasta que Maxi decida si se queda.
- `main.gd` carga `spawn_view.gd` por `preload` en vez de por `class_name`: así la escena no depende de que el editor haya registrado la clase global del script nuevo.
- Queda pendiente que Maxi actualice `ESPECIFICACION.md`: `MAX_ORGANISMS` (5), `SPAWN_HOLD_MS` (1200), `BRIGHTNESS_DEFAULT` (0.8) y el texto de R-33 (carga, enfriamiento y modo ajuste).

**2026-11-06 (variantes de nodo y escala única)**
- B2 en Micro pasa de 3 variantes a 4: `nota` (la afinada de la familia), `cross-stick`, `bombo` y `silencio`. El silencio mutea el nodo: sigue haciendo el flash visual pero no gasta voz.
- Las percusiones no se transponen con la altura del nodo: suenan siempre a la misma altura. La nota afinada sigue usando R-23.
- La escala deja de sortearse entre tres: toda la instalación usa la pentatónica menor (0, 3, 5, 7, 10). La tónica se sigue sorteando por sesión.
- Los placeholders se regeneran con 4 variantes por familia (`tools/generate_placeholders.gd`); la variante 3 se escribe en silencio a propósito.
- `ESPECIFICACION.md` queda actualizada con los cambios de esta tanda y de la anterior: `MAX_ORGANISMS` (5), `N_SPAWN`, `SPAWN_HOLD_MS` (1200), `SPAWN_COOLDOWN_S` (5), `DISSOLVE_HOLD_MS` (600), `BRIGHTNESS_DEFAULT` (0.8), R-24, R-25, R-33, T-17, T-23 y T-24.

**2026-11-07 (tonalidad madre y colores pentatónicos)**
- Se corrige el choque de escalas: `BASE_MIDI(n)` ahora cambia solo por octavas enteras (n=2..4 C4, n=5..7 C3, n=8 C2). Antes la interpolación por semitonos hacía que dos organismos con distinto n cayeran en tonalidades distintas (por ejemplo, Mi menor pentatónica contra Sol♯ menor pentatónica).
- Cada sesión sortea una tonalidad madre mayor. Cada organismo recibe uno de cinco colores pentatónicos compatibles (grados 1.º, 2.º, 3.º, 5.º y 6.º de la madre), distinto del de los demás organismos vivos; al disolverse, el color queda libre.
- El overlay muestra `tonalidad: Do mayor   color: Mi pentatónica menor` en vez de la tónica global.
- `ESPECIFICACION.md` queda actualizada: `BASE_MIDI(n)`, R-23, R-24, R-37, T-13, T-25 y V-05.

**2026-11-12 (remapeo de controles de Micro)**
- Micro cambia de botones para espejar los verbos de Macro: B1 vuelve a Macro, B2 mueve el nodo (tap sin mover marca origen), B3 cambia el instrumento del nodo y B4 ajusta el filtro de timbre.
- Macro queda igual: B1 entra a Micro, B2 crea con N en vivo, B3 une o quita puentes y B4 borra; B4 durante la siembra sigue cancelando.
- El overlay muestra `filtro` en vez de `brillo`; el parámetro interno sigue siendo `brightness`.
- Se agrega T-26 para cubrir los verbos de Micro (arrastre, origen y filtro) con el nuevo mapeo.

**2026-11-13 (centrado, flotación y trazo en Macro)**
- Los organismos viven en el 70 % central del mundo (`WORLD_SAFE_MARGIN = 0.15`): la siembra y la deriva ya no se acercan a los bordes de la pantalla.
- En Macro se agrega un balanceo sinusoidal lento (±10 unidades de mundo, ~14 s, fase distinta por organismo) que es solo de dibujo: no cambia la posición lógica, la selección, el modelo ni el audio. En Micro se apaga con el zoom.
- Los puentes reciben el mismo offset visual que los organismos para que el filamento no se despegue de los nodos.
- Hifas y puentes más gruesos: `EDGE_WIDTH` de 1.6 a 2.2 y `FILAMENT_WIDTH` de 1.8 a 2.4.
- Se agrega T-27 para verificar que la siembra y la deriva se mantienen en el área central y respetan `MIN_ORG_DISTANCE`.

**2026-11-13 (organismos y trazos más grandes)**
- Los organismos se agrandan en Macro (`MACRO_DEBUG_SCALE` de 3.0 a 3.8) y en Micro (`MICRO_VIEW_SCALE` de 3.0 a 3.6). El tamaño aparente de Micro queda 20 % más grande; la cámara se ajusta sola.
- Como el organismo más grande ocupa más mundo, `WORLD_SAFE_MARGIN` sube de 0.15 a 0.18 para que siga sin tocar los bordes.
- Suben todos los trazos: hifas (`EDGE_WIDTH` 3.4), puentes (`FILAMENT_WIDTH` 3.6), anillo de selección, flechas de arrastre, aura, onda de disparo, anillo de siembra y radio de los ecos.
- También crecen nodos, origen, cabeza del pulso y motas de flujo.

**2026-11-13 (puentes sin tope, colores únicos y selección en Micro)**
- Los puentes ya no tienen tope global: se puede conectar cualquier par ordenado nuevo, aunque la red ya tenga muchos filamentos. Sigue vigente un solo puente por par (A, B) y repetir el gesto lo quita.
- El matiz visual deja de depender de la familia de sonido (eran 3 matices para hasta 5 organismos). Ahora cada organismo recibe un matiz propio de una secuencia de ángulo áureo y ningún matiz se reutiliza hasta el reinicio, aunque el organismo se disuelva. Los puentes y el destello de siembra usan ese mismo matiz. Esto reemplaza el criterio de DISENO 5.1 («matiz visual según familia»); la familia sigue definiendo el sonido.
- Al entrar a Micro, si el nodo seleccionado es el origen, la selección pasa al nodo siguiente. Así el anillo de selección no tapa la marca del origen y el origen no se mueve solo. El tap de B2 sigue marcando origen.
- Se agregan T-28 (matices únicos por sesión) y T-29 (selección fuera del origen al entrar a Micro).

## 10. Fuera de alcance v1

- Ciclo elástico (el ciclo dura lo que dicta la geometría).
- Puentes de contagio (el pulso entra y circula por el organismo receptor).
- Metabolismo (los organismos no atendidos se simplifican).
- Guardar o exportar la pieza.
- Control USB adicional (giroscopio, sensores).
- Wwise.
- Dos jugadores.

## 11. Preguntas abiertas

- ¿Se confirma el audio con Godot nativo?
- ¿La altura del nodo debe separarse del reparto de tiempo (nota con B3+Y y posición solo para tiempo)? Se decide después de probar a oído.
- ¿Familias de sonido definitivas y cantidad de variantes?
- ¿Resolución y relación de aspecto de la pantalla del arcumai?
