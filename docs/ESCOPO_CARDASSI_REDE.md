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

## 5. Kits

Dois tipos de kit, os dois montados no cadastro:

| Tipo | Para que serve | O que acontece |
|---|---|---|
| **Kit de serviço** (despesa) | Velório, consulta médica, cremação… | Baixa do kit inteiro como **despesa do serviço** daquela empresa |
| **Kit de transferência** (retirada rápida) | Mandar um conjunto pronto para outro lugar | Sai do almoxarifado como **transferência** para o destino (entra no fluxo da requisição: em caminho → entrada) |

- Todo kit cadastrado gera um **QR Code do kit**, para imprimir e colar na caixa ou na prateleira do kit.
- Lendo o QR do kit, a baixa ou a transferência abre já com todos os itens e quantidades.

## 6. Controle de acesso ao almoxarifado (precisa de hardware)

- Uma **trava eletrônica** na porta do almoxarifado, que o sistema comanda.
- A pessoa abre lendo o **QR Code da trava** ou **encostando o celular (NFC)**, no app logado.
- O sistema confere se a pessoa tem permissão e manda a trava abrir.
- Fica registrado **quem pediu a abertura, data e hora** (e se foi negado).
- Depende de escolher uma trava com integração (Wi-Fi / API, ou relé num controlador ligado à internet).

## 7. Empresas: 7 pontos de apoio servem 23 CNPJs

- As **7 filiais** (Araçatuba e mais 6 cidades) são os **pontos de apoio**: onde o estoque fica.
- Elas atendem **23 CNPJs**, cada um de um ramo diferente: clínica de especialidades,
  clínica odontológica, funerária, crematório, possivelmente frigorífico, entre outros.
- Todo consumo tem que dizer **para qual empresa (CNPJ)** foi, para saber quanto cada empresa gastou.
- Cadastro de **empresas (CNPJ)** com ramo e ponto de apoio que a atende.
- Cadastro de **pessoas** com a empresa onde trabalham: na retirada, o QR do app logado já traz
  a pessoa e a empresa dela.

## 8. Patrimônio

- Cadastro do bem (a partir do material ou direto): descrição, empresa (CNPJ), ponto de apoio, local/sala, responsável, valor, data de aquisição, nota.
- O cadastro **gera o código de patrimônio** (número de tombo), que vai para uma **plaquinha** (com QR) colada no bem.
- Lendo a plaquinha: ver a ficha, transferir de lugar, mandar para manutenção, dar baixa.

## 9. Manutenção predial

- Histórico de manutenção por bem ou por local: ex. o ar-condicionado teve manutenção e trocou a peça X.
- Cada manutenção registra: o que foi feito, peças trocadas (sai do estoque), custo, quem fez (interno ou prestador), data e próxima revisão.
- Manutenção preventiva com aviso de vencimento (ex.: limpeza do ar a cada 6 meses).

## 10. Ordem de serviço (OS)

Pedido de trabalho para alguém fazer:
- "Trocar uma lâmpada", "levar X ao almoxarifado Y", "consertar o ar".
- Abre → atribuída a alguém (interno) ou precisa de **prestador externo** → em execução → concluída (com fotos, material usado, tempo).
- Material usado na OS sai do estoque lançado para a OS e para a empresa (CNPJ).
- Se precisa de prestador externo ou de peça que não tem, a OS **gera uma solicitação para o Compras**.

## 11. Estoque ↔ Compras

- Estoque zerou ou abaixo do mínimo → **solicitação de compra** para o Compras.
- OS precisa de material ou de serviço externo → **solicitação de compra** ligada à OS.
- O Compras vê a origem (o item que zerou ou **a OS que gerou**), faz a **cotação** (WhatsApp / e-mail do fornecedor), escolhe e gera o **pedido**.
- Ao chegar, o pedido vira **entrada no estoque** (ou conclusão do serviço da OS).

## 12. Frota (manutenção automotiva)

- Cadastro do veículo: placa, modelo, ano, empresa (CNPJ), ponto de apoio, motorista responsável.
- Abastecimentos e quilometragem → **consumo médio** (km/l) e alerta quando piora.
- Manutenções (troca de óleo, pneus, revisão) com custo e próxima revisão por km ou data.
- **Checklist rápido** no celular antes de sair (pneus, luzes, nível, limpeza, avarias com foto).
- Um problema no checklist pode abrir uma OS.

## 13. O que já existe no sistema

- Locais (estoques) com corredores e níveis, movimento de **transferência** entre locais
  (hoje sai e entra no mesmo instante, sem "em caminho").
- Saída com setor e motivo, placas e etiquetas QR, lote certo (FEFO).
- Pedido de compra sai como requisição para o time de compras (é outra coisa: compra, não transferência).
- **Kits por plano/serviço** com baixa do kit inteiro e "quantos dá para montar" (falta o kit de transferência e o QR do kit).
- Equipe e acessos (quem vê o quê), mas sem empresa/CNPJ por pessoa.
- **Empresas do grupo (CNPJ)** nos cadastros compartilhados, com ramo e ponto de apoio
  (demonstração: Araçatuba + Filial 1 a 6, enquanto a lista real não chega).
- **Patrimônio (10/12/2026):** bem com número PAT-000001 e plaqueta QR que abre a ficha
  no celular; empresa, filial, sala e responsável; transferência, manutenção (ida e volta com
  custo), baixa com motivo; valor de hoje pela vida útil; inventário filial por filial
  (ler a plaqueta ou digitar o número, "não achei"). Item de categoria **patrimonial**
  recebido pelo Compras vira uma pendência por unidade em Patrimônio › Plaquetas.
- **Requisição do estoque (10/12/2026):** Estoque › Requisições, Balcão (tablet) e Pessoas e crachás.
  Retirada: a pessoa encosta o crachá NFC (ou QR, ou toca no nome), escolhe categoria, material e
  quantidade em cartões grandes; o pedido cai para o almoxarife, que dá a baixa e entrega. As
  categorias que a pessoa mais pega vêm primeiro (histórico; sem histórico, pelo setor). Pegar de
  novo o mesmo item em 24 h pede motivo. Transferência: filial pede ao central; a baixa põe em
  "em caminho" (local de trânsito, fora dos dois estoques); a filial dá a entrada conferindo e o que
  faltar vira divergência. Contingência: "Retirada pelo almoxarife" (pessoa da lista ou nome digitado).
  Filiais FL1 a FL6 entram como almoxarifados.
- **Compras completo no menu (10/12/2026):** painel, solicitações de compra (com origem e
  empresa/CNPJ), cotações, pedidos, histórico de preços por item e fornecedor.

## 9. A decidir com a Cardassi

- Quem pode aprovar a requisição: o próprio almoxarifado de origem ou um gestor antes?
- Prazo para "pegar de novo" sem motivo: por item (detergente 7 dias, luva 1 dia…) ou geral?
- A filial pode pedir direto a outra filial ou sempre passa pelo central?
- As distâncias entre as 7 cidades: tabela fixa cadastrada (mais simples) ou pelo mapa.
- Nomes das 6 cidades.
- A lista dos 23 CNPJs, com ramo e qual ponto de apoio atende cada um.
- Quantas portas terão trava, se já existe alguma e se há internet no almoxarifado.
- O kit de transferência tem quantidades fixas ou pode ser ajustado na hora?
