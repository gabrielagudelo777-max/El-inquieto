extends CharacterBody2D

signal integridad_cambiada(actual: float)
signal murio
## Se emite cuando cambia la recarga de Q, la carga de E o el tiempo activo del súper.
signal habilidades_cambiadas(recarga_area: float, carga_super: float, duracion_super: float)

const PROYECTIL = preload("res://juan/proyectil_isometrico.tscn")
const TAMANO_CELDA := 256
const CUADROS_CAMINATA := 4
const INTERVALO_ANIMACION := 0.14
# Parámetros del ataque de área (Q): estallido cercano con enfriamiento fijo.
const RADIO_ATAQUE_AREA := 270.0
const DANO_ATAQUE_AREA := 3
const DURACION_ATURDIMIENTO_AREA := 0.7
const RECARGA_ATAQUE_AREA := 10.0
# Parámetros del súper (E): se carga al derrotar enemigos y potencia al jugador.
const RADIO_SUPER := 390.0
const DANO_SUPER := 15
const DURACION_SUPER := 5.0
const CARGA_SUPER_MAXIMA := 100.0
const MULTIPLICADOR_VELOCIDAD_SUPER := 1.35
const FACTOR_INTERVALO_DISPARO_SUPER := 0.45
const MULTIPLICADOR_DANO_SUPER := 3

@export var velocidad := 280.0
@export var velocidad_correr := 390.0
@export var velocidad_esquive := 720.0
@export var integridad_maxima := 100.0
@export var duracion_invulnerabilidad := 0.75
@export var duracion_esquive := 0.18
@export var enfriamiento_esquive := 0.75
@export var intervalo_disparo := 0.32
@export var dano_proyectil := 1
@export var punto_reaparicion := Vector2(0.0, 210.0)

var integridad := 100.0
var _director: DirectorCampana
@onready var _sprite: Sprite2D = $SpriteCaballero
var _direccion_esquive := Vector2.ZERO
var _direccion_mirada := Vector2.RIGHT
var _enfriamiento_esquive := 0.0
var _tiempo_esquive := 0.0
var _enfriamiento_disparo := 0.0
var _tiempo_dano := 0.0
var _tiempo_invulnerabilidad := 0.0
var _recarga_ataque_area := 0.0
var _carga_super := 0.0
var _tiempo_super := 0.0
var _tiempo_animacion := 0.0
var _cuadro := 0
var _fila := 0
var _muerto := false
var _velocidad_base := 0.0
var _velocidad_correr_base := 0.0
var _intervalo_disparo_base := 0.32
var _dano_proyectil_base := 1
var _mejora_activa: MejoraConfig
var _aura_super: Line2D


func _ready() -> void:
	_velocidad_base = velocidad
	_velocidad_correr_base = velocidad_correr
	_intervalo_disparo_base = intervalo_disparo
	_dano_proyectil_base = dano_proyectil
	add_to_group("jugador")
	collision_layer = 1
	collision_mask = 1
	integridad = integridad_maxima
	_crear_aura_super()

	call_deferred("_conectar_director")


func _physics_process(delta: float) -> void:
	if _muerto:
		velocity = Vector2.ZERO
		return

	if _director == null:
		_conectar_director()

	if _director != null and _director.estado != DirectorCampana.Estado.COMBATE:
		velocity = Vector2.ZERO
		return

	_enfriamiento_esquive = maxf(_enfriamiento_esquive - delta, 0.0)
	_enfriamiento_disparo = maxf(_enfriamiento_disparo - delta, 0.0)
	_tiempo_esquive = maxf(_tiempo_esquive - delta, 0.0)
	_tiempo_dano = maxf(_tiempo_dano - delta, 0.0)
	_tiempo_invulnerabilidad = maxf(_tiempo_invulnerabilidad - delta, 0.0)
	var area_antes := _recarga_ataque_area
	var super_antes := _tiempo_super
	_recarga_ataque_area = maxf(_recarga_ataque_area - delta, 0.0)
	_tiempo_super = maxf(_tiempo_super - delta, 0.0)
	if area_antes > 0.0 or super_antes > 0.0:
		habilidades_cambiadas.emit(_recarga_ataque_area, _carga_super, _tiempo_super)
	_actualizar_aura_super(delta)
	var corriendo := Input.is_action_pressed("correr")

	var teclas := Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_back"
	)
	var movimiento := Vector2(
		teclas.x - teclas.y,
		(teclas.x + teclas.y) * 0.5
	).normalized()

	if movimiento.length_squared() > 0.0:
		_direccion_mirada = movimiento

	if (
		Input.is_action_just_pressed("dash")
		and _enfriamiento_esquive <= 0.0
	):
		_direccion_esquive = (
			movimiento
			if movimiento.length_squared() > 0.0
			else _direccion_mirada
		)
		_direccion_mirada = _direccion_esquive
		_tiempo_esquive = duracion_esquive
		_enfriamiento_esquive = enfriamiento_esquive
		_tiempo_invulnerabilidad = maxf(
			_tiempo_invulnerabilidad,
			duracion_esquive
		)

	if _tiempo_esquive > 0.0:
		velocity = _direccion_esquive * velocidad_esquive
	else:
		var velocidad_actual := velocidad_correr if corriendo else velocidad
		if _tiempo_super > 0.0:
			velocidad_actual *= MULTIPLICADOR_VELOCIDAD_SUPER
		velocity = movimiento * velocidad_actual

	move_and_slide()

	position.x = clampf(position.x, -1792.0, 1792.0)
	position.y = clampf(position.y, -896.0, 896.0)

	var fuera_del_diamante := absf(position.x) / 1792.0 + absf(position.y) / 896.0
	if fuera_del_diamante > 1.0:
		position /= fuera_del_diamante

	var direccion_animacion := velocity.normalized() if velocity.length_squared() > 0.0 else Vector2.ZERO
	_actualizar_sprite(direccion_animacion, delta)
	if Input.is_action_just_pressed("ataque_area") and _recarga_ataque_area <= 0.0:
		_activar_ataque_area()
	if (
		Input.is_action_just_pressed("super_combate")
		and _tiempo_super <= 0.0
		and _carga_super >= CARGA_SUPER_MAXIMA
	):
		_activar_super()

	if Input.is_action_pressed("disparar") and _enfriamiento_disparo <= 0.0:
		_disparar()
		_enfriamiento_disparo = intervalo_disparo * (
			FACTOR_INTERVALO_DISPARO_SUPER if _tiempo_super > 0.0 else 1.0
		)


func aplicar_mejora_temporal(mejora: MejoraConfig) -> bool:
	if mejora == null:
		push_error("JugadorIsometrico: no se puede aplicar una mejora vacía.")
		return false

	limpiar_mejora_temporal()
	_mejora_activa = mejora

	match mejora.tipo:
		MejoraConfig.Tipo.DANO_PROYECTIL:
			dano_proyectil = _dano_proyectil_base + maxi(roundi(mejora.valor), 0)
		MejoraConfig.Tipo.CADENCIA_DISPARO:
			var reduccion := clampf(mejora.valor, 0.0, 0.9)
			intervalo_disparo = maxf(_intervalo_disparo_base * (1.0 - reduccion), 0.05)
		MejoraConfig.Tipo.VELOCIDAD:
			var aumento := clampf(mejora.valor, 0.0, 1.0)
			velocidad = _velocidad_base * (1.0 + aumento)
			velocidad_correr = _velocidad_correr_base * (1.0 + aumento)

	_enfriamiento_disparo = minf(_enfriamiento_disparo, intervalo_disparo)
	return true


func limpiar_mejora_temporal() -> void:
	velocidad = _velocidad_base
	velocidad_correr = _velocidad_correr_base
	intervalo_disparo = _intervalo_disparo_base
	dano_proyectil = _dano_proyectil_base
	_enfriamiento_disparo = intervalo_disparo
	_mejora_activa = null


func recibir_dano(cantidad: float) -> void:
	if cantidad <= 0.0 or _muerto:
		return

	if _director == null:
		_conectar_director()

	if _director == null or _director.estado != DirectorCampana.Estado.COMBATE:
		return

	if _tiempo_invulnerabilidad > 0.0:
		return

	integridad = maxf(integridad - cantidad, 0.0)
	_tiempo_dano = 0.58
	_tiempo_invulnerabilidad = duracion_invulnerabilidad
	integridad_cambiada.emit(integridad)

	if integridad <= 0.0:
		_muerto = true
		velocity = Vector2.ZERO
		murio.emit()


func reaparecer() -> void:
	if not _muerto:
		return

	if _director == null:
		_conectar_director()

	if _director == null or _director.estado != DirectorCampana.Estado.COMBATE:
		return

	position = punto_reaparicion
	velocity = Vector2.ZERO
	integridad = integridad_maxima
	_muerto = false
	_tiempo_esquive = 0.0
	_tiempo_dano = 0.0
	_tiempo_super = 0.0
	_tiempo_invulnerabilidad = duracion_invulnerabilidad
	_actualizar_aura_super(0.0)
	_sprite.modulate = Color.WHITE
	integridad_cambiada.emit(integridad)
	habilidades_cambiadas.emit(_recarga_ataque_area, _carga_super, _tiempo_super)


## Reinicia recargas y carga del súper al comenzar una campaña nueva.
func reiniciar_habilidades() -> void:
	_recarga_ataque_area = 0.0
	_carga_super = 0.0
	_tiempo_super = 0.0
	_actualizar_aura_super(0.0)
	habilidades_cambiadas.emit(_recarga_ataque_area, _carga_super, _tiempo_super)


func _disparar() -> void:
	var objetivo := _buscar_objetivo()
	if objetivo == null:
		return

	var direccion := (objetivo.global_position - global_position).normalized()
	var proyectil := PROYECTIL.instantiate() as Area2D
	var contenedor := get_tree().get_first_node_in_group("contenedor_entidades")

	if contenedor == null:
		return

	contenedor.add_child(proyectil)
	proyectil.global_position = global_position + direccion * 24.0 + Vector2(0, -20)
	var dano_actual := dano_proyectil * (MULTIPLICADOR_DANO_SUPER if _tiempo_super > 0.0 else 1)
	proyectil.call("configurar", direccion, dano_actual)
	if _tiempo_super > 0.0:
		proyectil.modulate = Color(1.0, 0.85, 0.35)
	_direccion_mirada = direccion


## Activa el ataque de área (Q): daña en RADIO_ATAQUE_AREA y entra en recarga fija.
func _activar_ataque_area() -> void:
	_recarga_ataque_area = RECARGA_ATAQUE_AREA
	_dibujar_explosion(RADIO_ATAQUE_AREA, Color(1.0, 0.34, 0.12, 0.9), 0.32)
	_danar_en_radio(RADIO_ATAQUE_AREA, DANO_ATAQUE_AREA, DURACION_ATURDIMIENTO_AREA)
	habilidades_cambiadas.emit(_recarga_ataque_area, _carga_super, _tiempo_super)


## Activa el súper (E): consume 100 % de carga, estalla en RADIO_SUPER y potencia al jugador 5 s.
func _activar_super() -> void:
	_carga_super = 0.0
	_tiempo_super = DURACION_SUPER
	_tiempo_invulnerabilidad = maxf(_tiempo_invulnerabilidad, DURACION_SUPER)
	_dibujar_explosion(RADIO_SUPER, Color(1.0, 0.76, 0.28, 0.95), 0.48)
	_danar_en_radio(RADIO_SUPER, DANO_SUPER)
	habilidades_cambiadas.emit(_recarga_ataque_area, _carga_super, _tiempo_super)


func _danar_en_radio(radio: float, dano: int, duracion_aturdimiento: float = 0.0) -> void:
	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		if not is_instance_valid(enemigo) or not enemigo.has_method("recibir_dano"):
			continue
		if global_position.distance_to(enemigo.global_position) <= radio:
			enemigo.call("recibir_dano", dano)
			if duracion_aturdimiento > 0.0 and enemigo.has_method("aturdir"):
				enemigo.call("aturdir", duracion_aturdimiento)


## Suma carga al súper al derrotar enemigos. No acumula mientras el súper está activo.
func cargar_super(cantidad: float) -> void:
	if cantidad <= 0.0 or _muerto or _tiempo_super > 0.0 or _carga_super >= CARGA_SUPER_MAXIMA:
		return
	_carga_super = minf(_carga_super + cantidad, CARGA_SUPER_MAXIMA)
	habilidades_cambiadas.emit(_recarga_ataque_area, _carga_super, _tiempo_super)


## Devuelve el estado actual de Q y E para sincronizar el HUD.
func obtener_estado_habilidades() -> Dictionary:
	return {
		"recarga_area": _recarga_ataque_area,
		"max_recarga_area": RECARGA_ATAQUE_AREA,
		"carga_super": _carga_super,
		"max_carga_super": CARGA_SUPER_MAXIMA,
		"tiempo_super": _tiempo_super,
		"duracion_super": DURACION_SUPER,
	}


func _crear_aura_super() -> void:
	_aura_super = Line2D.new()
	_aura_super.name = "AuraSuper"
	_aura_super.points = _puntos_circulo(52.0, 48, true)
	_aura_super.width = 4.0
	_aura_super.default_color = Color(1.0, 0.72, 0.22, 0.82)
	_aura_super.position.y = -18.0
	_aura_super.z_index = 2
	_aura_super.hide()
	add_child(_aura_super)


func _actualizar_aura_super(delta: float) -> void:
	if not is_instance_valid(_aura_super):
		return
	if _tiempo_super > 0.0:
		_aura_super.show()
		_aura_super.rotation += delta * 2.4
	else:
		_aura_super.hide()


func _dibujar_explosion(radio: float, color: Color, duracion: float) -> void:
	var contenedor := get_tree().get_first_node_in_group("contenedor_entidades")
	if contenedor == null:
		return
	var efecto := Node2D.new()
	efecto.name = "EfectoHabilidad"
	contenedor.add_child(efecto)
	efecto.global_position = global_position
	efecto.z_index = 5
	var relleno := Polygon2D.new()
	relleno.polygon = _puntos_circulo(radio, 48)
	relleno.color = Color(color.r, color.g, color.b, 0.18)
	efecto.add_child(relleno)
	var borde := Line2D.new()
	borde.points = _puntos_circulo(radio, 48, true)
	borde.width = 7.0
	borde.default_color = color
	efecto.add_child(borde)
	efecto.scale = Vector2(0.08, 0.08)
	var animacion := efecto.create_tween()
	animacion.set_parallel(true)
	animacion.tween_property(efecto, "scale", Vector2.ONE, duracion)
	animacion.tween_property(efecto, "modulate:a", 0.0, duracion)
	animacion.chain().tween_callback(efecto.queue_free)


func _puntos_circulo(radio: float, lados: int, cerrar: bool = false) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for indice in lados:
		var angulo := TAU * float(indice) / float(lados)
		puntos.append(Vector2(cos(angulo), sin(angulo)) * radio)
	if cerrar:
		puntos.append(puntos[0])
	return puntos


func _actualizar_sprite(movimiento: Vector2, delta: float) -> void:
	# La hoja, igual que las de los enemigos, organiza las 8 direcciones
	# por filas y los 4 cuadros de caminar por columnas.
	if movimiento.length_squared() > 0.0:
		_direccion_mirada = movimiento.normalized()
		_fila = (roundi(_direccion_mirada.angle() / (TAU / 8.0)) + 12) % 8
		_tiempo_animacion += delta
		var intervalo := INTERVALO_ANIMACION
		if _tiempo_esquive > 0.0:
			intervalo = 0.07
		elif velocity.length() > velocidad:
			intervalo = 0.11
		if _tiempo_animacion >= intervalo:
			_tiempo_animacion = 0.0
			_cuadro = (_cuadro + 1) % CUADROS_CAMINATA
	else:
		_fila = (roundi(_direccion_mirada.angle() / (TAU / 8.0)) + 12) % 8
		_cuadro = 0
		_tiempo_animacion = 0.0

	_sprite.region_rect = Rect2(
		_cuadro * TAMANO_CELDA,
		_fila * TAMANO_CELDA,
		TAMANO_CELDA,
		TAMANO_CELDA
	)

	var opacidad := 1.0
	# Durante el súper se mantiene sólido con brillo dorado; el parpadeo queda para daño o dash.
	if _tiempo_invulnerabilidad > 0.0 and _tiempo_super <= 0.0:
		var fase_parpadeo := int(_tiempo_invulnerabilidad / 0.08)
		if fase_parpadeo % 2 == 0:
			opacidad = 0.45

	var color := Color.WHITE
	if _tiempo_dano > 0.0:
		color = Color(1.0, 0.48, 0.42)
	elif _tiempo_super > 0.0:
		color = Color(1.0, 0.88, 0.58)
	color.a = opacidad
	_sprite.modulate = color


func _buscar_objetivo() -> Node2D:
	var cercano: Node2D
	var menor_distancia := INF

	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		if not is_instance_valid(enemigo):
			continue

		var distancia := global_position.distance_squared_to(enemigo.global_position)
		if distancia < menor_distancia:
			menor_distancia = distancia
			cercano = enemigo

	return cercano


func _conectar_director() -> void:
	_director = get_tree().get_first_node_in_group("director_campana") as DirectorCampana
