# Estoque: Almoxarifado, Patrimônio e Farmácia: escopo

> Ainda não começou. Registrado em 26/11/2026. Referências: pesquisa no Pinterest "inventory management software dashboard" e a pasta do Ruan (`REFERENCIAS_VISUAIS.md`).

## A ideia

**Um motor de estoque no núcleo**, usado por vários módulos:

| Onde | O que controla |
|---|---|
| **Almoxarifado central** (prefeitura) | Material de escritório, limpeza, manutenção |
| **Educação** | Merenda por escola, material escolar, uniformes, livros |
| **Saúde: Farmácia municipal e UBS** | Medicamentos (com lote e validade), insumos, vacinas |
| **Patrimônio** | Bens com etiqueta (QR ou NFC): onde está, com quem, estado |

O mesmo jeito de cadastrar produto, dar entrada, dar saída, transferir e inventariar, em qualquer secretaria.

## Telas

| Tela | O que tem | Referência visual |
|---|---|---|
| **Painel do estoque** | Valor em estoque, itens abaixo do mínimo, a vencer, movimentação dos últimos dias, **acurácia do inventário** (%) | "Inventory Control" (cartões grandes + rosca de 98%) |
| **Produtos** | Cartão por produto com foto, código, unidade, saldo por local, mínimo e máximo, alerta que pulsa ("Abaixo do mínimo", "Vence em 15 dias") | "All Product List" |
| **Entradas** | Nota fiscal lida por **OCR ou chave da NF-e**: preenche itens, quantidades e lotes sozinho; conferência por **código de barras** | "Purchase Order" |
| **Saídas e pedidos** | A escola ou a UBS pede pelo sistema; o almoxarifado separa, entrega e quem recebe **assina no celular** | "Stock Movement" |
| **Transferências** | Entre locais (central → escola, farmácia → UBS), com trâmite e confirmação de recebimento | "Warehouse Transfer Tracking" |
| **Inventário** | Contagem pelo celular lendo o código de barras ou o QR; o sistema mostra a diferença (ex.: "−250") e pede justificativa | "Physical vs ERP Stock" |
| **Locais** | Mapa dos locais (escolas, UBS) e, dentro de cada um, prateleiras | "Warehouse racks" |

## Farmácia municipal (Saúde)

- **Lote e validade obrigatórios** em todo medicamento. Saída sempre do **lote que vence primeiro** (o sistema escolhe sozinho).
- **Dispensação ao paciente:** pela receita, com leitura por OCR, e pelo cartão SUS / CPF; registra quem retirou e quanto. Bloqueia retirada repetida antes do prazo.
- **Controlados (Portaria 344):** livro de registro digital, receita retida e saldo conferido.
- **Alertas automáticos:** abaixo do mínimo, vence em 30, 60 e 90 dias, e consumo fora do normal.
- **Sugestão de compra:** pelo consumo médio dos últimos meses e o prazo do fornecedor, o sistema sugere quanto pedir. O pedido segue para **Compras** pelo trâmite do GED (`ESCOPO_GED.md`).
- **Integração:** Hórus/BNAFAR (Ministério da Saúde) para informar a dispensação, e Farmácia Popular onde houver.

## Regras de negócio

1. Todo movimento tem **quem, quando, de onde para onde e por quê**. Nada se apaga; para corrigir, faz um movimento de ajuste com justificativa.
2. **Saldo nunca negativo:** saída maior que o saldo é bloqueada.
3. **Mínimo e máximo por local:** abaixo do mínimo, aparece o alerta e a sugestão de reposição.
4. **Lote e validade** para o que vence (medicamento, merenda). Vencido sai do saldo disponível e vai para descarte, com registro.
5. **Custo médio** atualizado a cada entrada, para o valor do estoque bater com a contabilidade.
6. **Inventário periódico:** a diferença entre o contado e o sistema exige justificativa e aprovação.
7. **Patrimônio:** número único, etiqueta QR ou NFC, responsável, local, estado e histórico de transferências; baixa só com processo no GED.

## Tecnologia que agrega valor

| Recurso | Uso |
|---|---|
| **Código de barras e QR** | Conferência na entrada, contagem do inventário, etiqueta do patrimônio (`mobile_scanner`, gratuito) |
| **NFC** | Etiqueta de patrimônio que se lê encostando o celular |
| **OCR e chave da NF-e** | Entrada da nota sem digitar |
| **Mapa** | Onde está o estoque de cada item na cidade |
| **IA (regras primeiro)** | Previsão de consumo e sugestão de compra; alerta de consumo estranho (possível desvio) |

## Visual (das referências)

- Indicadores grandes no topo, com variação ("↑ 124 vs. ontem", "−250 diferença").
- **Rosca de acurácia** e **barras de movimentação** no painel.
- Cartão de produto com foto pequena e o saldo grande à direita.
- Transferência e pedido mostrados como **trilha de etapas** (pedido → separado → enviado → recebido).
- Tela de contagem para o celular: câmera aberta, item lido no topo e a quantidade com botões grandes de + e −.
