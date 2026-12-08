# Gestão empresarial: Estoque, Compras e Financeiro

> Registrado em 27/11/2026. Quem desenvolve: Claude Code (o Antigravity segue com a Educação).
> Primeiro cliente privado: funerária Cardassi (Araçatuba/SP). Os dados da demonstração são fictícios.
> **Foco: controle de estoque.** Compras e Financeiro entram no pacote como complemento.

## A ideia

Os mesmos módulos servem a prefeitura e a empresa privada. A empresa entra pelo app
`apps/portal_empresas`, com o nome e a cor dela e só os módulos de empresa no menu.

```
pacotes/nucleo        Organizacao (prefeitura ou empresa), ModuloId, Cargo, Usuario
pacotes/nucleo_ui     design system (+ GraficoColunasLinha, MapaCalor, LinhaDoTempo, ColunasResponsivas)
pacotes/cadastros     itens, categorias, unidades, locais com prateleiras, setores, fornecedores, as telas desses
                      cadastros e os eventos entre módulos
modulos/estoque       8 telas + 5 de cadastro
modulos/compras       6 telas
modulos/financeiro    6 telas
modulos/rh            fora da oferta por enquanto (27/11/2026): o código fica, sem entrar no app
apps/portal_empresas  junta os módulos e liga um ao outro (lib/integracoes.dart)
```

Rodar a demonstração:

```bash
cd apps/portal_empresas
flutter run -d chrome --dart-define=EMPRESA=cardassi
```

## Como os módulos conversam

Módulo não importa módulo. Um publica um evento ou um resumo no pacote `cadastros`,
e o app liga quem lê em `apps/portal_empresas/lib/integracoes.dart`.

```mermaid
flowchart LR
  E[Estoque] -- itens abaixo do mínimo --> C[Compras]
  C -- RecebimentoCompra --> E
  C -- RecebimentoCompra: boleto da nota --> F[Financeiro]
  E -- serviços e custo de material --> F
```

## Cadastrar pela câmera (o principal)

A pessoa aponta o celular e só confere:

| Como | O que acontece |
|---|---|
| QR da etiqueta do sistema (`ITEM:12`) | Abre o item com Entrada, Saída e Ficha |
| QR da prateleira (`END:ALM:A-1`) | Mostra o que fica naquela posição |
| Código de barras já cadastrado | Abre o item |
| Código de barras novo (EAN) | Busca na base aberta de produtos (Open Food Facts) e abre o cadastro preenchido: nome, marca, peso, categoria e unidade sugeridas |
| Foto do rótulo | A função `supabase/functions/ler-rotulo` lê a foto com IA e devolve descrição, marca, conteúdo, unidade, código de barras, lote, validade e categoria |

Para ligar a leitura da foto: `supabase secrets set ANTHROPIC_API_KEY=...`, `supabase functions deploy ler-rotulo` e o build com
`--dart-define=LEITOR_ROTULO_URL=https://<projeto>.supabase.co/functions/v1/ler-rotulo --dart-define=SUPABASE_ANON_KEY=...`.
Sem isso, a tela funciona em modo demonstração e avisa. As etiquetas QR saem na tela Etiquetas QR.

## Código do item

Número sequencial (1, 2, 3...), dado pelo sistema e nunca reaproveitado. No banco é inteiro. A busca por número acha o código
exato (ou o código de barras). O código que a empresa já usava fica em "código de referência".

## Níveis do estoque

Nível 1 é o estoque (o local), nível 2 as categorias que ele guarda, nível 3 os itens. Ex.: Estoque 1 guarda Alimentícia,
Estoque 2 guarda Pneus e frota, Estoque 3 guarda Plantas. A tela Estrutura do estoque mostra a árvore; o cadastro de material
só oferece os estoques que guardam a categoria escolhida.

## Avisos entre os times

Item que fica abaixo do mínimo ou acaba vira aviso para Compras; pedido que chega vira aviso para o Estoque. Aparecem no sino do
menu. Com o banco, viram também notificação no celular.

## Tudo sai do cadastro

O mesmo sistema serve funerária, loja e prefeitura porque os nomes e as regras vêm dos cadastros:

| Cadastro | O que define |
|---|---|
| Categorias de itens | Os grupos (Urnas, Merenda, Medicamentos) e a sigla (URN, ALI) |
| Unidades de medida | un, cx, L, kg e se aceita quantidade quebrada |
| Locais e prateleiras | Os estoques (nível 1), as categorias que cada um guarda e as prateleiras (corredores × níveis) que viram os endereços e o mapa |
| Setores e centros de custo | Quem recebe o material e para onde vai o gasto |
| Materiais | Código sequencial, descrição padronizada, código de barras e de referência, controle, mínimo e máximo, endereço e saldo inicial |
| Kits e composições | O que cada serviço consome |
| Configurações do estoque | Nome do serviço e do kit ("Atendimento" e "Kit do plano" ou "Pedido da escola" e "Kit escolar"), prazos dos alertas, local da baixa, contagem cega e os motivos de saída, ajuste e descarte |

Nada se apaga: o que já foi usado fica inativo.

## Estoque e Almoxarifado

| Tela | O que faz |
|---|---|
| Painel | Valor em estoque, alertas, entradas e saídas de 14 dias, movimentos ao vivo, "onde vai o dinheiro" |
| Itens e saldos | Saldo por local, cobertura em dias, ficha com lotes na ordem de saída |
| Movimentações | Entrada (com leitura da NF-e), saída, transferência e ajuste; histórico completo |
| Mapa do estoque | Prateleiras do almoxarifado coloridas pela situação |
| Atendimentos | Baixa do kit do plano de uma vez, com prévia dos lotes e custo do serviço |
| Kits por plano | Ficha técnica, custo, margem e quantos serviços dá para atender |
| Validade e lotes | Vencidos, vencendo e descarte com registro |
| Inventário | Contagem cega, diferenças, acurácia e ajuste automático |

Regras (com testes em `modulos/estoque/test`): saldo nunca negativo; sai primeiro o lote
que vence antes; lote vencido não sai; urna com número de série; custo médio ponderado;
baixa de kit tudo ou nada; ajuste e descarte só com motivo.

## Compras

Painel, cadastro de itens (código automático pela categoria, descrição padronizada, aviso
de item parecido), fornecedores (CNPJ conferido), requisições (com a geração automática
pelo estoque), cotações (mapa comparativo, menor preço por item, aviso de menos de 3
propostas) e pedidos (alçada: acima de R$ 5.000 só a diretoria aprova; receber dá entrada
no estoque e lança a conta a pagar).

## Financeiro

Painel, contas a pagar, contas a receber, mensalidades dos planos (inadimplência por
faixa e mensagem de cobrança copiada), fluxo de caixa de 60 dias e resultado do mês
com a margem por plano.

## Roteiro da demonstração (15 minutos)

1. Entrar como **Guilherme Cardassi (Diretoria)**. Painel do estoque: valor, alertas e "Ver ao vivo".
2. **Atendimentos** → "Baixar kit" de um aberto: mostrar os lotes, o custo e a fração do valor do plano.
3. **Kits por plano**: quantos serviços dá para atender e qual item limita.
4. **Compras → Requisições** → "Gerar requisição" com as sugestões do estoque → "Cotar" → mapa comparativo → "Fechar e gerar pedidos".
5. **Pedidos** → receber o PC-0417 (atrasado) → voltar ao estoque e ver a entrada no "Agora no estoque".
6. **Financeiro → Contas a pagar**: o boleto da nota apareceu sozinho. **Resultado**: margem por plano.
7. **Cadastros**: criar um material com endereço e saldo inicial; mudar o nome do serviço em Configurações e ver as telas mudarem.

## Próximos passos

0. App da família (o da Cardassi): ver o plano e os materiais à venda, com as urnas em 3D (girar, ver por dentro e por fora, zoom) e o que o plano inclui ou não.

1. Banco (Supabase, um projeto por cliente) e login de verdade.
2. Emissão de NF-e e NFS-e por API e importação do XML da nota na entrada.
3. Boleto e Pix das mensalidades com cobrança automática; conciliação bancária (OFX).
4. App de celular para inventário e baixa do plantão (leitura de código de barras).
5. Exportação para a contabilidade.
