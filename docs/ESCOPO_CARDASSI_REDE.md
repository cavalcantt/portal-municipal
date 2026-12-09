# Cardassi — rede de almoxarifados, requisições e retirada

Anotado da reunião de 09/12/2026. A Cardassi gostou do produto e deve fechar.
Este documento é o que foi pedido. Ainda não foi desenvolvido.

## 1. Estrutura: um pai e os filhos

- **Almoxarifado central (pai):** Araçatuba.
- **Almoxarifados das filiais (filhos):** as empresas das outras **6 cidades**.
- Cada filial é uma empresa ou filial própria com o seu estoque.

Caminhos de transferência permitidos:

| De | Para | Quando |
|---|---|---|
| Central | Filial | Abastecimento normal |
| Filial | Filial | A filial vizinha tem o material e está mais perto que Araçatuba |
| Filial | Central | Devolução |

A transferência entre filiais é escolhida **pela distância**: o sistema deve mostrar
qual almoxarifado mais perto tem o material disponível.

## 2. Fluxo da requisição (nada sai sem requisição)

1. **A filial abre a requisição** para o central (ou para outra filial): itens e quantidades.
2. **Cai para o almoxarifado de origem**, que separa e **dá a baixa** (saída).
3. Com a baixa, a requisição aparece para quem pediu como **"Em caminho"**
   (o material está em trânsito: não está em nenhum dos dois estoques).
4. **Quando chega, quem pediu dá a entrada** (recebimento), conferindo as quantidades.
   Se faltou ou veio a mais, fica registrada a diferença.

Regra: o almoxarifado **só libera com uma requisição**. Não existe saída solta para outra unidade.

Status: Aberta → Em separação → Em caminho → Recebida (ou Recebida com diferença) · Recusada · Cancelada.

## 3. Retirada para consumo (quem pegou)

Toda retirada do almoxarifado para uso registra:

- **quem pegou** (nome),
- **quantidade**,
- **empresa / filial** onde a pessoa trabalha,
- data e hora, e quem liberou.

Forma preferida: **QR Code com o app logado**. A pessoa mostra ou lê um QR e os
dados dela vêm do login (nome, filial), sem digitar. Alternativa: escolher a pessoa
na lista do cadastro.

## 4. Motivo quando pega de novo

Se a mesma pessoa (ou o mesmo setor) pega o **mesmo material de novo** antes do
prazo esperado, o sistema **pede um motivo**. Exemplo: pegou detergente ontem, hoje
voltou porque houve uma enchente e foi preciso lavar tudo.

O motivo vem de uma **lista com parâmetros**, cadastrável:

- **Crítico / emergência** (ex.: enchente),
- **Acabou** (consumo normal, terminou antes),
- **Problema / perda / quebra**,
- outros que a Cardassi definir.

Cada motivo pode ter parâmetros (gravidade, se exige observação, se avisa o gestor).

## 5. O que já existe no sistema

- Locais (estoques) com corredores e níveis, movimento de **transferência** entre locais
  (hoje sai e entra no mesmo instante, sem "em caminho").
- Saída com setor e motivo, placas e etiquetas QR, lote certo (FEFO).
- Pedido de compra sai como requisição para o time de compras (é outra coisa: compra, não transferência).

## 6. A decidir com a Cardassi

- Quem pode aprovar a requisição: o próprio almoxarifado de origem ou um gestor antes?
- Prazo para "pegar de novo" sem motivo: por item (detergente 7 dias, luva 1 dia…) ou geral?
- A filial pode pedir direto a outra filial ou sempre passa pelo central?
- As distâncias entre as 7 cidades: tabela fixa cadastrada (mais simples) ou pelo mapa.
- Nomes das 6 cidades.
