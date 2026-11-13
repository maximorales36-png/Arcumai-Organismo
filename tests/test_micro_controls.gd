# Test de los verbos de Micro con el mapeo nuevo (R-19, R-22, R-32, R-35): T-26
# y de la selección al entrar (R-32): T-29.
# Comprueba que B2 arrastra y, si no hubo joystick, marca origen; que B4 ajusta
# el filtro de timbre y deja de responder al soltar; y que la selección nunca
# queda sobre el origen al entrar a Micro. No prueba el cableado de botones de
# main.gd: eso se verifica a ojo.
# Contrato: `extends RefCounted` con `run() -> Array[Dictionary]`.

extends RefCounted


func run() -> Array[Dictionary]:
	return [_t26(), _t29()]


func _t26() -> Dictionary:
	var model := OrganismModel.new(1, 4, 0, _seeded_rng(9))
	var session := MicroSession.new(model)

	# B2 mantenido: el joystick mueve el nodo y no cambia el origen.
	session.selected = 1
	var origin_before := model.origin
	var node_before := model.nodes[1]
	var outward := model.nodes[1].normalized()
	session.begin_drag()
	if not session.is_dragging():
		return _fail("begin_drag no activó el arrastre")
	session.nav_step(Vector2.RIGHT)
	if session.selected != 1:
		return _fail("el joystick navegó durante el arrastre")
	session.update(outward, 0.05)
	session.end_drag()
	if model.nodes[1] == node_before:
		return _fail("el arrastre no movió el nodo")
	if model.origin != origin_before:
		return _fail("el arrastre cambió el origen")

	# B2 tap sin mover: marca el nodo seleccionado como origen.
	session.selected = 2
	session.begin_drag()
	session.end_drag()
	if model.origin != 2:
		return _fail("el tap de B2 no marcó el origen")

	# B4 mantenido: arriba sube el filtro y al soltar deja de responder.
	var brightness_before := session.brightness()
	session.begin_filter()
	session.update(Vector2(0.0, -1.0), 0.1)
	if session.brightness() <= brightness_before:
		return _fail("el filtro no subió el brillo")
	session.end_filter()
	var brightness_after := session.brightness()
	session.update(Vector2(0.0, -1.0), 0.1)
	if not is_equal_approx(session.brightness(), brightness_after):
		return _fail("el filtro siguió actuando después de soltar")

	return _ok("T-26", "B2 arrastra/marca origen y B4 ajusta el filtro")


# R-32: al entrar a Micro la selección no se apoya en el origen. El origen no
# se mueve y, si la selección ya estaba fuera, no cambia.
func _t29() -> Dictionary:
	var model := OrganismModel.new(1, 4, 0, _seeded_rng(11))
	var session := MicroSession.new(model)
	session.selected = model.origin
	session.ensure_selection_off_origin()
	if session.selected == model.origin:
		return _fail_t29("la selección siguió sobre el origen")
	if model.origin != 0:
		return _fail_t29("el origen se movió al entrar a Micro")

	# Si ya está fuera del origen, la entrada no la cambia.
	var before := session.selected
	session.ensure_selection_off_origin()
	if session.selected != before:
		return _fail_t29("la selección cambió sin estar sobre el origen")

	# B2 tap sigue marcando origen; al volver a entrar, la selección se corre.
	session.selected = 2
	session.begin_drag()
	session.end_drag()
	if model.origin != 2:
		return _fail_t29("el tap de B2 dejó de marcar el origen")
	session.ensure_selection_off_origin()
	if session.selected == model.origin:
		return _fail_t29("la selección volvió a quedar sobre el origen")

	return _ok("T-29", "al entrar a Micro la selección no queda sobre el origen")


func _fail_t29(detail: String) -> Dictionary:
	return {"id": "T-29", "ok": false, "detail": detail}


func _seeded_rng(value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = value
	return rng


func _ok(test_id: String, detail: String) -> Dictionary:
	return {"id": test_id, "ok": true, "detail": detail}


func _fail(detail: String) -> Dictionary:
	return {"id": "T-26", "ok": false, "detail": detail}
