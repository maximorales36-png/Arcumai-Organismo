# Paleta armónica de una sesión (R-24): una tonalidad madre mayor y cinco
# colores pentatónicos compatibles. Recibe la tónica de la madre y expone,
# para cada color, su raíz absoluta, su escala y su nombre. No conoce escenas
# ni audio: World reparte los colores y main.gd los usa para afinar.

class_name ScalePalette
extends RefCounted

# Los cinco colores caen en los grados 1.º, 2.º, 3.º, 5.º y 6.º de la madre.
# Son los únicos grados donde la pentatónica (mayor o menor) no sale de la
# escala mayor; por eso cualquier combinación queda consonante.
const COLOR_COUNT := 5
const ROOT_OFFSETS := [0, 2, 4, 7, 9]
const SCALES := [
	[0, 2, 4, 7, 9],   # pentatónica mayor sobre el 1.er grado
	[0, 3, 5, 7, 10],  # pentatónica menor sobre el 2.º grado
	[0, 3, 5, 7, 10],  # pentatónica menor sobre el 3.er grado
	[0, 2, 4, 7, 9],   # pentatónica mayor sobre el 5.º grado
	[0, 3, 5, 7, 10],  # pentatónica menor sobre el 6.º grado
]
const COLOR_KINDS := ["mayor", "menor", "menor", "mayor", "menor"]

var parent_tonic: int


func _init(tonic: int) -> void:
	parent_tonic = posmod(tonic, 12)


# La sesión sortea la tónica de la madre con el RNG inyectado.
static func random(rng: RandomNumberGenerator) -> ScalePalette:
	return ScalePalette.new(rng.randi_range(0, 11))


# Clase de altura de la raíz del color, absoluta (0..11).
func root_for(color: int) -> int:
	return posmod(parent_tonic + int(ROOT_OFFSETS[color]), 12)


func scale_for(color: int) -> Array:
	return SCALES[color]


func parent_name() -> String:
	return "%s mayor" % Config.note_name(parent_tonic)


# Nombre del color para el overlay: raíz absoluta y tipo de pentatónica.
func color_name(color: int) -> String:
	return "%s pentatónica %s" % [Config.note_name(root_for(color)), COLOR_KINDS[color]]
