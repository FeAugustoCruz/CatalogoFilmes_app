# Catálogo de Filmes (Flutter + SQLite)

## Como rodar
1. Instale o Flutter (https://docs.flutter.dev/get-started/install)
2. `flutter create catalogo_filmes_app`
3. Apague a pasta `lib/` gerada e copie a `lib/` deste projeto para dentro do app
4. Dentro do app: `flutter pub add sqflite sqflite_common_ffi sqlite3_flutter_libs path`
5. `flutter run` (escolha Windows/Linux/macOS ou um emulador/celular Android)

Obs.: não funciona no navegador (Chrome/web), pois o sqflite não suporta web.
Em Android o app precisa de internet para mostrar capas por URL (já vem liberada por padrão em debug).
