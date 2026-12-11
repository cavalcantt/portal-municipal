/// NFC: no navegador é o Web NFC (só no Chrome do Android, com HTTPS); no
/// app Android é o NFC do próprio aparelho. Em outros lugares,
/// [nfcDisponivel] é falso e a placa funciona pelo link gravado ou pelo QR.
library;

export 'nfc_stub.dart' if (dart.library.js_interop) 'nfc_web.dart' if (dart.library.io) 'nfc_nativo.dart';
