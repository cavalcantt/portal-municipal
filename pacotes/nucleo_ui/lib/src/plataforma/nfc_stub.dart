/// Sem Web NFC (celular sem Chrome Android, computador ou testes).
bool get nfcDisponivel => false;

Future<void> gravarLinkNfc(String url) => Future.error(UnsupportedError('Este aparelho não grava NFC pelo navegador. Use o Chrome no Android ou um aplicativo como o NFC Tools.'));

Future<String?> lerLinkNfc({Duration espera = const Duration(seconds: 20)}) =>
    Future.error(UnsupportedError('Este aparelho não lê NFC pelo navegador. Aproxime da placa com a tela bloqueada ou leia o QR.'));
