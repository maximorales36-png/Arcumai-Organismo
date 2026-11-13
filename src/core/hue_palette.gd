# Paleta visual de la sesión (R-24): reparte un matiz distinto a cada organismo
# y no reutiliza ninguno hasta el próximo reinicio. Avanza por ángulo áureo para
# que los matices queden bien separados sin repetirse. Recibe el matiz inicial
# ya sorteado y no conoce escenas ni audio: la vista consume `take_hue()` y el
# destello de siembra consulta `next_hue()`.

class_name HuePalette
extends RefCounted

# Fracción áurea: cada paso cae lo más lejos posible de todos los anteriores.
const GOLDEN_STEP := 0.6180339887498949

var _start: float
var _count := 0


func _init(start_hue: float) -> void:
	_start = fposmod(start_hue, 1.0)


# Matiz que le tocaría al próximo organismo, sin consumirlo. El destello de
# siembra lo usa para anticipar el color sin gastar el turno.
func next_hue() -> float:
	return hue_at(_count)


# Consume el matiz para un organismo nuevo. Al no liberarse nunca durante la
# sesión, dos organismos no pueden compartir color aunque uno se disuelva.
func take_hue() -> float:
	var hue := hue_at(_count)
	_count += 1
	return hue


# Matiz del turno `index` de la sesión. Separado de `take_hue()` para poder
# previsualizar sin alterar la secuencia.
func hue_at(index: int) -> float:
	return fposmod(_start + float(index) * GOLDEN_STEP, 1.0)
