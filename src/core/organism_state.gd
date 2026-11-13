# Estado de un organismo dentro del mundo Macro: su modelo temporal, su sesión
# de interacción Micro, su familia de sonido, su color pentatónico y su posición
# de mundo (R-24, R-38). No conoce escenas ni audio: la vista y el sonido lo leen
# desde la escena. La deriva es cosmética y no toca el modelo ni el audio.

class_name OrganismState
extends RefCounted

var id: int = 0
var family: int = 0
# Color pentatónico asignado por World: índice 0..COLOR_COUNT-1, su raíz
# absoluta y su escala de semitonos. La nota del nodo sale de estos dos.
var color: int = 0
var color_tonic: int = 0
var color_scale: Array = []
# R-24: matiz visual propio de la sesión. Es independiente del color
# pentatónico y no se repite entre organismos, aunque uno se disuelva.
var hue: float = 0.38
var model: OrganismModel
var session: MicroSession
var position := Vector2.ZERO
var drift_velocity := Vector2.ZERO
var drift_timer := 0.0
