/// Cena 3D de verdade (Three.js) no navegador. Fora da web (e nos testes),
/// `prepararCena3d` devolve falso e quem usa mostra a versão desenhada.
library;

export 'cena3d_stub.dart' if (dart.library.js_interop) 'cena3d_web.dart';
