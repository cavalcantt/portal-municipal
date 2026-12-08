# Placas NFC e QR (Identificação inteligente)

> Registrado em 27/11/2026. Quem desenvolve: Claude Code. Primeiro cliente: Cardassi.

## A ideia

Cada placa física (impressa em 3D, com tag NFC e QR) guarda **só um link**: `https://<sistema>/i/EST-0001`.
O que ela abre, o estoque e a prateleira ficam no cadastro. Dá para mudar sem regravar a tag.

O funcionário aproxima o celular (ou lê o QR), o celular abre o link, o sistema conta a leitura e vai direto
para a operação, com o local já preenchido. Sem login, entra e volta para a placa.

## Decisões

| Assunto | Decisão |
|---|---|
| Placas por local | **Duas: Entrada e Saída.** Contagem, consulta e falta não precisam de placa: estão no "Outra coisa" de qualquer placa. Uma terceira placa (Contagem ou Consulta) é opcional |
| Contagem | **Conferência na saída** (contagem cíclica): depois de tirar, o sistema pergunta quantos ficaram, sem mostrar o saldo. Diferença vira ajuste com motivo e aviso para o estoque. Liga e desliga em Configurações do estoque |
| Material | Lista dos itens que aquele estoque guarda, o item da prateleira primeiro, busca por número ou nome e leitura do código de barras do produto |
| Desfazer | 30 segundos depois de confirmar, lança o contrário como ajuste. Nada se apaga |
| Placa errada | Item de categoria que o estoque não guarda: o sistema avisa antes de confirmar |
| Código da placa | Prefixo da ação + número (EST-0001). A função não vai no código, para poder mudar no cadastro |

## Como os módulos entram

`AcaoPlaca` (no núcleo): cada módulo diz o que uma placa pode abrir. O Estoque oferece entrada, saída, contagem,
consulta e falta. Manutenção, veículos e limpeza entram depois como novas ações, sem mexer nas placas gravadas.

## Tags NFC

- Gravar pelo próprio sistema: tela Placas NFC e QR, botão **Gravar tag**, no **Chrome do Android** (Web NFC).
- Em outros aparelhos: **Copiar link** e gravar com um aplicativo de NFC (ex.: NFC Tools), registro do tipo URL.
- NTAG213 basta para o link. Sobre metal, tag com antiferrite.
- iPhone: a leitura com a tela ligada mostra um aviso para tocar; abre no Safari (não na PWA instalada, que tem
  outro login). Orientar quem usa iPhone a ficar no Safari.

## Publicar

O app usa endereços sem `#` (`usePathUrlStrategy`). Na hospedagem, todo caminho precisa ir para o `index.html`.
No Firebase Hosting:

```json
"rewrites": [{ "source": "**", "destination": "/index.html" }]
```

O domínio que vai nas placas é definitivo: escolher antes de gravar. Para fixar no build:
`--dart-define=URL_PLACAS=https://app.<empresa>.com.br`.

## Falta para produção

Banco (Supabase) com as funções de entrada e saída validando o saldo no servidor, login por funcionário
(CPF e PIN), envio que não duplica e fila para quando o sinal cair.
