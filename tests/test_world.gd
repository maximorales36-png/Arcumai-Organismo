# Test de la siembra en Macro (R-33): T-17 y T-23, y de la deriva (R-38): T-27.
# Verifica que n se recorta a [N_MIN, N_MAX] al cambiarlo en vivo, que la
# posición elegida respeta MIN_ORG_DISTANCE cuando hay lugar, que el tope de
# organismos produce rechazo y que la carga de B2 y su enfriamiento se respetan.
# T-27 comprueba que la siembra y la deriva se mantienen en el área central.
# Usa semillas fijas e inyectadas.
# Contrato: `extends RefCounted` con `run() -> Array[Dictionary]`.

extends RefCounted


func run() -> Array[Dictionary]:
	return [_t17(), _t23(), _t27()]


func _t17() -> Dictionary:
	var problem := _clamp_n()
	if problem != "":
		return _fail(problem)
	problem = _position_respects_distance()
	if problem != "":
		return _fail(problem)
	problem = _max_organisms_rejects()
	if problem != "":
		return _fail(problem)
	return _ok("T-17", "n recortado a [2, 8], posición con MIN_ORG_DISTANCE, N_SPAWN y tope de organismos")


func _make_world(seed_value: int) -> World:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return World.new(rng)


# R-33: izq/der cambia n en pasos de 1 y se recorta en los extremos.
func _clamp_n() -> String:
	var world := _make_world(100)
	world.add_organism(Config.N_DEFAULT)
	world.select(0)
	world.b2_pressed()
	if not world.is_spawn_charging():
		return "B2 no arrancó la carga de siembra"
	if world.count() != 1:
		return "la siembra creó el organismo antes de completar la carga"

	world.update(Config.SPAWN_HOLD_MS / 1000.0)
	if world.count() != 2:
		return "la carga de siembra no agregó un organismo"
	var spawned := world.selected_organism()
	if spawned == null or spawned.model.n != Config.N_SPAWN:
		return "la siembra no usó N_SPAWN como default"

	for i in 20:
		world.nav_step(Vector2.LEFT)
	var organism := world.selected_organism()
	if organism == null:
		return "la siembra no dejó un organismo seleccionado"
	if organism.model.n != Config.N_MIN:
		return "n no se recortó a N_MIN: quedó en %d" % organism.model.n
	if organism.model.cycle_ticks != Config.N_MIN * Config.TICKS_PER_BEAT:
		return "el ciclo no se recalculó al cambiar n"

	for i in 20:
		world.nav_step(Vector2.RIGHT)
	organism = world.selected_organism()
	if organism.model.n != Config.N_MAX:
		return "n no se recortó a N_MAX: quedó en %d" % organism.model.n
	if organism.model.cycle_ticks != Config.N_MAX * Config.TICKS_PER_BEAT:
		return "el ciclo no se recalculó al cambiar n"

	world.b2_released()
	if world.is_spawning():
		return "soltar B2 no confirmó la siembra"
	return ""


# R-33: entre 20 candidatas se elige la que maximiza la distancia mínima; con
# lugar de sobra, dos organismos quedan a MIN_ORG_DISTANCE o más.
func _position_respects_distance() -> String:
	for seed_value in range(200, 220):
		var world := _make_world(seed_value)
		world.add_organism(Config.N_DEFAULT)
		world.add_organism(Config.N_DEFAULT)
		var first := world.organisms[0]
		var second := world.organisms[1]
		var distance := first.position.distance_to(second.position)
		if distance < Config.MIN_ORG_DISTANCE - 1e-3:
			return "semilla %d: dos organismos a %.1f (< %.1f)" % [
				seed_value, distance, Config.MIN_ORG_DISTANCE
			]
	return ""


# R-33/R-31: con MAX_ORGANISMS ya sembrados, B2 da rechazo y no agrega nada.
func _max_organisms_rejects() -> String:
	var world := _make_world(300)
	for i in Config.MAX_ORGANISMS:
		world.add_organism(Config.N_DEFAULT)

	var rejected := [false]
	var handler := func() -> void:
		rejected[0] = true
	world.rejected.connect(handler)
	world.b2_pressed()
	world.rejected.disconnect(handler)

	if not rejected[0]:
		return "el tope de organismos no produjo rechazo"
	if world.count() != Config.MAX_ORGANISMS:
		return "el tope agregó un organismo igual"
	return ""


# R-33 (nuevo): soltar B2 antes de SPAWN_HOLD_MS no crea nada; durante el
# enfriamiento B2 cambia los nodos del organismo seleccionado en vez de crear
# otro, y al terminar el enfriamiento arranca la carga.
func _t23() -> Dictionary:
	var world := _make_world(400)
	world.add_organism(Config.N_DEFAULT)
	world.select(0)

	world.b2_pressed()
	world.update(Config.SPAWN_HOLD_MS / 2000.0)
	if not world.is_spawn_charging():
		return _fail_t23("la carga terminó antes de SPAWN_HOLD_MS")
	world.b2_released()
	if world.count() != 1:
		return _fail_t23("soltar B2 antes de la carga creó un organismo")
	if world.is_spawn_charging():
		return _fail_t23("soltar B2 no canceló la carga")

	world.b2_pressed()
	world.update(Config.SPAWN_HOLD_MS / 1000.0)
	world.b2_released()
	if world.count() != 2:
		return _fail_t23("la carga completa no creó el organismo")

	# Durante el enfriamiento B2 no crea nada: cambia los nodos del organismo
	# que quedó seleccionado.
	var selected := world.selected_organism()
	var n_before := selected.model.n
	world.b2_pressed()
	if not world.is_adjusting():
		return _fail_t23("B2 durante el enfriamiento no entró en modo ajuste")
	if world.count() != 2:
		return _fail_t23("B2 durante el enfriamiento creó un organismo")
	world.nav_step(Vector2.RIGHT)
	if world.selected_organism().model.n != n_before + 1:
		return _fail_t23("el modo ajuste no cambió la cantidad de nodos")
	world.b2_released()
	if world.is_adjusting():
		return _fail_t23("soltar B2 no terminó el modo ajuste")

	# Si B2 sigue apretado cuando termina el enfriamiento, arranca la carga.
	world.b2_pressed()
	world.update(Config.SPAWN_COOLDOWN_S + 0.01)
	if not world.is_spawn_charging():
		return _fail_t23("el enfriamiento no terminó en una carga")
	world.b2_released()

	return {
		"id": "T-23",
		"ok": true,
		"detail": "la carga cancela al soltar y el enfriamiento deja ajustar los nodos",
	}


# R-38: la siembra y la deriva viven en el área central, no en todo el mundo.
# Se simulan 120 s con tres organismos para que la caminata aleatoria recorra
# el rectángulo y no se acerque a los bordes.
func _t27() -> Dictionary:
	var rect := Config.world_safe_rect()
	var rng := RandomNumberGenerator.new()
	rng.seed = 500
	for i in 2000:
		if not _inside_rect(rect, World.random_world_point(rng)):
			return _fail_t27("random_world_point salió del área central")

	var world := _make_world(501)
	world.add_organism(Config.N_DEFAULT, rect.position + rect.size * Vector2(0.2, 0.2))
	world.add_organism(Config.N_DEFAULT, rect.position + rect.size * Vector2(0.8, 0.2))
	world.add_organism(Config.N_DEFAULT, rect.position + rect.size * Vector2(0.5, 0.8))
	var before: Array[Vector2] = []
	for organism in world.organisms:
		if not _inside_rect(rect, organism.position):
			return _fail_t27("la siembra puso un organismo fuera del área central")
		before.append(organism.position)

	for i in 120 * 60:
		world.update(1.0 / 60.0)

	var moved := false
	for i in world.organisms.size():
		var organism := world.organisms[i]
		if not _inside_rect(rect, organism.position):
			return _fail_t27("la deriva sacó un organismo del área central")
		if not organism.position.is_equal_approx(before[i]):
			moved = true
		for j in range(i + 1, world.organisms.size()):
			var distance := organism.position.distance_to(world.organisms[j].position)
			if distance < Config.MIN_ORG_DISTANCE - 1e-3:
				return _fail_t27("la deriva acercó dos organismos a %.1f (< %.1f)" % [
					distance, Config.MIN_ORG_DISTANCE
				])
	if not moved:
		return _fail_t27("la deriva no movió ningún organismo")

	return _ok("T-27", "la siembra y la deriva se mantienen en el área central y respetan MIN_ORG_DISTANCE")


func _inside_rect(rect: Rect2, point: Vector2) -> bool:
	var eps := 1e-3
	return (
		point.x >= rect.position.x - eps and point.x <= rect.end.x + eps
		and point.y >= rect.position.y - eps and point.y <= rect.end.y + eps
	)


func _fail_t27(detail: String) -> Dictionary:
	return {"id": "T-27", "ok": false, "detail": detail}


func _fail_t23(detail: String) -> Dictionary:
	return {"id": "T-23", "ok": false, "detail": detail}


func _ok(test_id: String, detail: String) -> Dictionary:
	return {"id": test_id, "ok": true, "detail": detail}


func _fail(detail: String) -> Dictionary:
	return {"id": "T-17", "ok": false, "detail": detail}
