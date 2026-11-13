# Test de los matices visuales de la sesión (R-24): T-28.
# Comprueba que la secuencia de matices no se repite, que el destello de
# siembra puede anticipar el próximo sin consumirlo y que World no libera el
# matiz de un organismo disuelto.
# Contrato: `extends RefCounted` con `run() -> Array[Dictionary]`.

extends RefCounted


func run() -> Array[Dictionary]:
	return [_t28()]


func _t28() -> Dictionary:
	# Veinte turnos seguidos: todos los matices tienen que ser distintos.
	var palette := HuePalette.new(0.2)
	var seen: Array[float] = []
	for i in 20:
		var hue := palette.take_hue()
		if _repeats(seen, hue):
			return _fail("el turno %d repitió un matiz" % (i + 1))
		seen.append(hue)

	# Previsualizar no consume: el turno siguiente es el que se vio.
	var preview := palette.next_hue()
	if not _same_hue(preview, palette.next_hue()):
		return _fail("previsualizar consumió el matiz")
	if not _same_hue(preview, palette.take_hue()):
		return _fail("el matiz tomado no era el previsualizado")

	# Disolver no libera el matiz: el siguiente organismo usa uno nuevo.
	var world := World.new(_seeded_rng(77))
	world.set_tick(0)
	var used: Array[float] = []
	for i in 3:
		used.append(world.add_organism(Config.N_DEFAULT).hue)
	world.select(0)
	world.b4_pressed()
	world.update(Config.DISSOLVE_HOLD_MS / 1000.0 + 0.1)
	if world.count() != 2:
		return _fail("la disolución no eliminó el organismo")
	if _repeats(used, world.add_organism(Config.N_DEFAULT).hue):
		return _fail("el matiz de un organismo disuelto volvió a usarse")

	return _ok("T-28", "los matices visuales no se repiten en la sesión, ni al disolver")


func _repeats(seen: Array[float], hue: float) -> bool:
	for other in seen:
		if _same_hue(other, hue):
			return true
	return false


# Compara matices en el círculo cromático; el ángulo áureo nunca repite un
# valor exacto, así que el margen solo absorbe el redondeo de coma flotante.
func _same_hue(a: float, b: float) -> bool:
	return absf(fposmod(a - b + 0.5, 1.0) - 0.5) < 1e-9


func _seeded_rng(value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = value
	return rng


func _ok(test_id: String, detail: String) -> Dictionary:
	return {"id": test_id, "ok": true, "detail": detail}


func _fail(detail: String) -> Dictionary:
	return {"id": "T-28", "ok": false, "detail": detail}
