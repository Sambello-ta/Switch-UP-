# Banco central de preguntas

## Contrato de datos

El archivo `data/question_bank.json` contiene 120 preguntas (20 preguntas disponibles para cada nivel 1–9; los niveles 7–9 reutilizan preguntas de automatización, servidores y sistemas centrales). Cada registro incluye `id`, `category`, `difficulty` (1–3), `prompt`, tres `options` con IDs/textos, `correct_option_id`, `explanation`, `levels` y `authorized_character` (`any`, `wolf`, `engineer` o `tech`). Los IDs de pregunta son únicos; IDs de opciones no se repiten dentro de una pregunta y la respuesta correcta debe apuntar a una opción existente.

## Elección y repetición

`QuestionBank.get_random_question(level, category, character)` filtra el banco y toma de una bolsa barajada sin reemplazo. La firma del conjunto candidato identifica la bolsa; por eso solicitudes con el mismo conjunto de preguntas comparten el ciclo aunque cambie el personaje. Al reponer la bolsa se evita repetir inmediatamente la última pregunta si existe otra opción. Un conjunto de una sola pregunta puede repetirse. Con filtros sin resultados se devuelve `{}`.

Las opciones se copian y barajan con Fisher–Yates basado en `RandomNumberGenerator`. La UI y las pruebas deben comparar `option.id`, nunca depender del índice visual. El servicio valida datos al cargar; `tools/build_question_bank.py` regenera el JSON de forma reproducible.

## Pruebas

Ejecutar `Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/test_runner.tscn`. Las pruebas usan semilla fija sólo en el runner; el juego utiliza RNG aleatorio al iniciar. Cubren 1,000 selecciones, ciclos sin repetición, cruce de pools equivalentes, barajado, IDs correctos, filtros, respuestas incorrectas y correctas en estaciones reales L1 y antena L3.
