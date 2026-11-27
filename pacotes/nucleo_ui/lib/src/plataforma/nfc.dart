/// NFC pelo navegador (Web NFC). Só existe no Chrome do Android, com a página
/// aberta e HTTPS. Em outros aparelhos, [nfcDisponivel] é falso e a placa
/// funciona pelo link gravado (o celular abre sozinho) ou pelo QR.
library;

export 'nfc_stub.dart' if (dart.library.js_interop) 'nfc_web.dart';
