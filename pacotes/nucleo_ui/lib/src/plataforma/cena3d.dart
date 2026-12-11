/// Cena 3D de verdade (Three.js): no navegador direto na página; no app
/// Android/iOS dentro de uma WebView. Nos testes, `prepararCena3d` devolve
/// falso e quem usa mostra a versão desenhada.
library;

export 'cena3d_stub.dart' if (dart.library.js_interop) 'cena3d_web.dart' if (dart.library.io) 'cena3d_nativo.dart';
