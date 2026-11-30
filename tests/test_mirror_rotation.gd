extends SceneTree

const MirrorScript = preload("res://scripts/mirror.gd")
var emitted := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _run() -> void:
	var mirror = MirrorScript.new()
	root.add_child(mirror)
	mirror.rotated.connect(func(_node): emitted += 1)
	mirror.rotate_by_step(1)
	_check(is_equal_approx(mirror.rotation_degrees, 15.0), "Direção +1 deve girar 15 graus.")
	mirror.rotate_by_step(-1)
	_check(is_zero_approx(mirror.rotation_degrees), "Direção -1 deve desfazer o giro.")
	_check(emitted == 2, "Dois comandos válidos devem emitir dois sinais.")
	for direction in [0, 2, -2]:
		mirror.rotate_by_step(direction)
		_check(is_zero_approx(mirror.rotation_degrees), "Direção inválida não deve alterar o ângulo.")
		_check(emitted == 2, "Direção inválida não deve emitir sinal.")
	mirror.can_rotate = false
	mirror.rotate_by_step(1)
	_check(is_zero_approx(mirror.rotation_degrees), "Espelho fixo não deve girar.")
	_check(emitted == 2, "Espelho fixo não deve emitir sinal de rotação.")
	mirror.free()
	if failures == 0:
		print("OK: testes de rotação dos espelhos.")
	quit(0 if failures == 0 else 1)
