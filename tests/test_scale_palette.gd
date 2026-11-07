# Tests de la paleta armónica (R-24): T-25.
# Verifica que los cinco colores pentatónicos y todas sus notas pertenezcan a
# la tonalidad madre mayor, y que World reparta colores únicos entre los
# organismos vivos, liberándolos al disolver.
# Contrato: `extends RefCounted` con `run() -> Array[Dictionary]`.

extends RefCounted


func run() -> Array[Dictionary]:
	return [_t25()]


func _t25() -> Dictionary:
	if ScalePalette.COLOR_COUNT != Config.MAX_ORGANISMS:
		return _fail("hay %d colores para %d organismos" % [
			ScalePalette.COLOR_COUNT, Config.MAX_ORGANISMS
		])
	var problem := _colors_belong_to_parent()
	if problem != "":
		return _fail(problem)
	problem = _midi_belongs_to_parent()
	if problem != "":
		return _fail(problem)
	problem = _colors_are_unique_and_freed()
	if problem != "":
		return _fail(problem)
	return _ok("T-25", "los 5 colores y sus notas pertenecen a la tonalidad madre; no se repiten entre organismos vivos")


# Cada intervalo de cada color, transportado a la tonalidad madre, tiene que
# caer dentro de la escala mayor. Es la garantía de consonancia de R-24.
func _colors_belong_to_parent() -> String:
	for parent_tonic in 12:
		var palette := ScalePalette.new(parent_tonic)
		for color in ScalePalette.COLOR_COUNT:
			var scale: Array = palette.scale_for(color)
			var root := palette.root_for(color)
			for interval in scale:
				var degree := posmod(root + int(interval) - parent_tonic, 12)
				if not Config.MAJOR_SCALE.has(degree):
					return "%s / %s: la nota %d sale de la madre" % [
						palette.parent_name(), palette.color_name(color), degree
					]
	return ""


# La nota MIDI real de cualquier n, color y grado también tiene que pertenecer
# a la madre: BASE_MIDI(n) solo cambia de octava y no altera la clase de altura.
func _midi_belongs_to_parent() -> String:
	for parent_tonic in 12:
		var palette := ScalePalette.new(parent_tonic)
		for color in ScalePalette.COLOR_COUNT:
			var scale: Array = palette.scale_for(color)
			var root := palette.root_for(color)
			for n in range(Config.N_MIN, Config.N_MAX + 1):
				for degree in Config.PITCH_SPAN_DEGREES:
					var midi := Config.base_midi(n) + root + PitchMapping.semitones_for_degree(degree, scale)
					var degree_in_parent := posmod(midi - parent_tonic, 12)
					if not Config.MAJOR_SCALE.has(degree_in_parent):
						return "n=%d %s / %s grado %d dio midi %d, fuera de la madre" % [
							n, palette.parent_name(), palette.color_name(color), degree, midi
						]
	return ""


# R-24: con MAX_ORGANISMS vivos no hay dos colores iguales. Al disolver uno,
# su color queda libre y el siguiente organismo lo recibe.
func _colors_are_unique_and_freed() -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = 500
	var world := World.new(rng)
	for i in Config.MAX_ORGANISMS:
		world.add_organism(Config.N_DEFAULT)

	var colors := {}
	for organism in world.organisms:
		if colors.has(organism.color):
			return "dos organismos comparten el color %d" % organism.color
		colors[organism.color] = true

	var removed := world.organisms[0].color
	world.select(0)
	world.b4_pressed()
	world.update(Config.DISSOLVE_HOLD_MS / 1000.0)
	if world.count() != Config.MAX_ORGANISMS - 1:
		return "la disolución no quitó el organismo"
	world.add_organism(Config.N_DEFAULT)
	if world.count() != Config.MAX_ORGANISMS:
		return "no se pudo reponer el organismo disuelto"

	colors.clear()
	for organism in world.organisms:
		if colors.has(organism.color):
			return "después de reponer, dos organismos comparten el color %d" % organism.color
		colors[organism.color] = true
	if not colors.has(removed):
		return "el color liberado (%d) no volvió a usarse" % removed
	return ""


func _ok(test_id: String, detail: String) -> Dictionary:
	return {"id": test_id, "ok": true, "detail": detail}


func _fail(detail: String) -> Dictionary:
	return {"id": "T-25", "ok": false, "detail": detail}
