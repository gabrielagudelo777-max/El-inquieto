extends "res://juan/enemigo_isometrico.gd"
class_name EnemigoArea

const RADIO_ATAQUE_BASE := 150.0
const TIEMPO_AVISO := 0.95
const DISTANCIA_ATAQUE := 360.0
const ENFRIAMIENTO_ATAQUE := 7.5
const DANO_AREA_BASE := 14.0

var _radio_ataque := RADIO_ATAQUE_BASE
var _dano_area := DANO_AREA_BASE
var _enfriamiento_area := ENFRIAMIENTO_ATAQUE
var _aviso_restante := 0.0
var _centro_ataque := Vector2.ZERO
var _aviso: Node2D
var _relleno_aviso: Polygon2D


func _ready() -> void:
	super._ready()
	if is_instance_valid(_sprite):
		_sprite.modulate = _color_de_mejora(Color(1.0, 0.48, 0.22))


func _physics_process(delta: float) -> void:
	if _procesar_aturdimiento(delta):
		_cancelar_ataque()
		return
	if not is_instance_valid(_jugador):
		_jugador = get_tree().get_first_node_in_group("jugador") as CharacterBody2D
		return
	if _director != null and _director.estado != DirectorCampana.Estado.COMBATE:
		velocity = Vector2.ZERO
		_cancelar_ataque()
		return

	_enfriamiento_area = maxf(_enfriamiento_area - delta, 0.0)
	if _aviso_restante > 0.0:
		_aviso_restante -= delta
		velocity = Vector2.ZERO
		if is_instance_valid(_aviso):
			var progreso := 1.0 - _aviso_restante / TIEMPO_AVISO
			_aviso.scale = Vector2.ONE * lerpf(0.12, 1.0, progreso)
			_aviso.rotation += delta * 1.9
			if is_instance_valid(_relleno_aviso):
				_relleno_aviso.color.a = 0.16 + absf(sin(progreso * TAU * 2.0)) * 0.2
		if _aviso_restante <= 0.0:
			_detonar_ataque()
		return

	var diferencia := _jugador.global_position - global_position
	var distancia := diferencia.length()
	var direccion := diferencia.normalized()
	if distancia > DISTANCIA_ATAQUE * 0.45:
		velocity = direccion * velocidad
		move_and_slide()
		_fila = (roundi(direccion.angle() / (TAU / 8.0)) + 12) % 8
		_tiempo_animacion += delta
		if _tiempo_animacion >= 0.14:
			_tiempo_animacion = 0.0
			_cuadro = (_cuadro + 1) % 4
		_sprite.region_rect = Rect2(_cuadro * TAMANO_CELDA, _fila * TAMANO_CELDA, TAMANO_CELDA, TAMANO_CELDA)
	else:
		velocity = Vector2.ZERO
		if distancia <= DISTANCIA_ATAQUE and _enfriamiento_area <= 0.0:
			_iniciar_ataque()


func _iniciar_ataque() -> void:
	_centro_ataque = _jugador.global_position
	var contenedor := get_tree().get_first_node_in_group("contenedor_entidades")
	if contenedor == null:
		return
	_aviso = Node2D.new()
	_aviso.name = "AvisoAtaqueDeArea"
	_aviso.position = contenedor.to_local(_centro_ataque)
	_aviso.scale = Vector2.ONE * 0.12
	_aviso.z_index = 5
	_relleno_aviso = Polygon2D.new()
	_relleno_aviso.name = "Relleno"
	_relleno_aviso.polygon = _circulo(_radio_ataque, 40)
	_relleno_aviso.color = Color(1.0, 0.12, 0.04, 0.25)
	_aviso.add_child(_relleno_aviso)
	var borde := Line2D.new()
	borde.points = _circulo(_radio_ataque, 40, true)
	borde.width = 7.0
	borde.default_color = Color(1.0, 0.28, 0.08, 0.9)
	_aviso.add_child(borde)
	contenedor.add_child(_aviso)
	_aviso_restante = TIEMPO_AVISO


func _detonar_ataque() -> void:
	var explosion := _aviso
	_aviso = null
	_relleno_aviso = null
	if is_instance_valid(_jugador) and _jugador.global_position.distance_to(_centro_ataque) <= _radio_ataque:
		_jugador.call("recibir_dano", _dano_area)
	if is_instance_valid(explosion):
		var tween := explosion.create_tween()
		tween.tween_property(explosion, "scale", Vector2.ONE * 1.3, 0.16)
		tween.parallel().tween_property(explosion, "modulate:a", 0.0, 0.16)
		tween.tween_callback(explosion.queue_free)
	_enfriamiento_area = ENFRIAMIENTO_ATAQUE


func _aplicar_mejora_dano(multiplicador: float) -> void:
	_dano_area *= multiplicador


func _aplicar_mejora_alcance(multiplicador: float) -> void:
	_radio_ataque *= multiplicador


func _cancelar_ataque() -> void:
	if is_instance_valid(_aviso):
		_aviso.queue_free()
	_aviso = null
	_relleno_aviso = null
	_aviso_restante = 0.0


func _circulo(radio: float, lados: int, cerrar: bool = false) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for indice in lados:
		var angulo := TAU * float(indice) / float(lados)
		puntos.append(Vector2(cos(angulo), sin(angulo)) * radio)
	if cerrar:
		puntos.append(puntos[0])
	return puntos
