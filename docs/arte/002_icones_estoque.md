---
status: pendente
dono: antigravity (ou Blender)
saida: apps/portal_empresas/assets/3d/<nome>.png (fundo transparente, 1024 x 1024)
---

# Imagens 3D do estoque (categorias e módulos)

O app já procura estes arquivos. Enquanto não existem, mostra o ícone simples no lugar.
Basta salvar o PNG com o nome exato em `apps/portal_empresas/assets/3d/` (e copiar para
`apps/portal_prefeitura/assets/3d/`).

## Estilo

- O mesmo do `modulo_almoxarifado.png` (pedido 001): 3D suave, realista, como ícone de app premium.
- **Objetos de verdade, pouca cor:** material próximo do real (papelão, madeira, vidro, metal), com o índigo `#4F5BD5` só num detalhe.
- Luz de cima e um pouco à esquerda, sombra suave embaixo (no próprio PNG, fundo transparente).
- Ângulo de 3/4, levemente de cima. Objeto no centro, ocupando cerca de 70% da imagem.
- Sem texto, sem letras, sem logotipos, sem pessoas.
- Fica bom pequeno (aparece com 34 a 64 px): forma simples e reconhecível.

## Categorias (cat_<sigla>.png)

| Arquivo | O que mostra |
|---|---|
| `cat_urn.png` | Uma urna funerária de madeira clara com alças discretas, tampa fechada (sóbria, nada mórbido) |
| `cat_tan.png` | Um frasco de vidro âmbar com conta-gotas ao lado de luvas dobradas |
| `cat_orn.png` | Um arranjo pequeno de flores brancas (lírios) num vaso baixo |
| `cat_vel.png` | Um livro de presença aberto com uma vela acesa ao lado |
| `cat_cre.png` | Uma urna de cinzas de cerâmica, formato de vaso, tampa redonda |
| `cat_epi.png` | Um capacete branco com óculos de proteção e uma máscara |
| `cat_lim.png` | Um frasco de detergente e uma esponja com espuma |
| `cat_fro.png` | Um pneu de carro em pé com uma chave de roda |
| `cat_ali.png` | Uma xícara de café com um pacote de bolacha ao lado |
| `cat_esc.png` | Uma prancheta com folha e uma caneta |

## Módulos (modulo_<nome>.png)

| Arquivo | O que mostra |
|---|---|
| `modulo_identificacao.png` | Uma placa pequena com um QR code estilizado (sem código real) e o símbolo de ondas do NFC |
| `modulo_compras.png` | Um celular com um balão de conversa e uma prancheta de cotação ao lado |
| `estoque_vazio.png` | Uma caixa de papelão aberta e vazia (para "nada encontrado" no estoque) |

## Depois de gerar

Avisar o Claude Code: ele confere os nomes, roda os testes e mostra nas telas
(cartões de materiais, ficha, kits, mapa e menu).
