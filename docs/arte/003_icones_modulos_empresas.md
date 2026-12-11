---
status: pendente
dono: antigravity (ou Blender)
saida: apps/portal_empresas/assets/3d/<nome>.png (fundo transparente, 1024 x 1024)
---

# Ícones 3D dos módulos do portal das empresas (um por cor)

Cada módulo agora tem uma cor própria, para a pessoa saber onde está. O ícone 3D
de cada módulo deve usar **a cor do módulo como cor principal** (branco e cinza
claro nos volumes). Enquanto a imagem não existe, o sistema desenha um cubo 3D
na cor do módulo com o ícone dele.

## Estilo (igual em todas)

- 3D suave tipo "clay", cantos arredondados, sem contorno, luz de cima e um pouco à esquerda.
- Ângulo de 3/4, objeto centralizado ocupando ~70% da imagem, sombra suave no próprio PNG.
- Fundo transparente. Sem texto, letras, logotipos ou pessoas.

## Imagens

| Arquivo | Cor principal | O que mostra |
|---|---|---|
| `modulo_almoxarifado.png` (refazer) | verde `#0F8A5F` | Caixas empilhadas com uma etiqueta de QR code |
| `modulo_compras.png` | azul `#2563EB` | Um carrinho de compras com uma prancheta de cotação ao lado |
| `modulo_patrimonio.png` | roxo `#7C3AED` | Uma cadeira de escritório com uma plaqueta de patrimônio (QR) presa no encosto |
| `modulo_identificacao.png` | laranja `#D97706` | Uma placa retangular com QR e o símbolo de NFC, presa numa prateleira |
| `modulo_equipe.png` | cinza-azulado `#475569` | Três crachás sobrepostos com um cadeado pequeno |

Os nomes dos arquivos não podem mudar: o portal procura exatamente estes nomes.
