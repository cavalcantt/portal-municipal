# Leis de UX e como aplicamos

As "leis de UX" são princípios de psicologia e design reunidos em pesquisas (o site de referência é lawsofux.com). Esta é a lista das que mais pesam num sistema de gestão, com a regra prática de cada uma aqui.

## Percepção: como a pessoa enxerga a tela

| Lei | O que diz | Como aplicamos |
|---|---|---|
| **Estética e usabilidade** | O que é bonito parece mais fácil de usar, e a pessoa tolera mais um problema pequeno | Visual clean e caprichado em tudo; é o que o prefeito vê primeiro |
| **Proximidade** | Coisas perto parecem do mesmo grupo | Espaço pequeno dentro do cartão, maior entre cartões, ainda maior entre blocos (`Espaco`) |
| **Região comum** | Coisas dentro da mesma área parecem juntas | Um cartão (`Superficie`) por assunto; filtros juntos na `BarraFiltros` |
| **Semelhança** | Coisas parecidas parecem ter a mesma função | Todo botão, modal e cartão com o mesmo desenho; status sempre com a mesma cor |
| **Prägnanz (simplicidade)** | A pessoa entende primeiro a forma mais simples | Pouca linha, pouca cor, ícones simples, sem enfeite |
| **Von Restorff (isolamento)** | O diferente chama atenção e é lembrado | Só o que precisa de atenção se destaca: o `Pulso` do alerta e o botão principal |
| **Atenção seletiva** | A pessoa ignora o que parece anúncio ou ruído | Nada piscando à toa; o pulso só em alerta de verdade |

## Decisão: quanto esforço a pessoa faz

| Lei | O que diz | Como aplicamos |
|---|---|---|
| **Hick** | Mais opções = mais tempo para decidir | No máximo 4 filtros rápidos; o resto no multifiltro. Um botão principal por área |
| **Miller** | A memória de curto prazo guarda poucos itens (cerca de 7) | Menu em grupos curtos; cadastro dividido em passos |
| **Carga cognitiva** | Cada coisa a mais na tela cansa | Mostrar o que importa e esconder o avançado até ser pedido |
| **Tesler (complexidade)** | Toda tarefa tem uma complexidade que alguém precisa carregar | O sistema carrega: matrícula automática, preenchimento rápido, OCR, dicas |
| **Ocam** | Entre duas soluções, a mais simples | Antes de criar tela nova, ver se dá para resolver numa que já existe |
| **Pareto (80/20)** | 80% do uso vem de 20% das funções | O que mais se usa fica no painel e no primeiro nível do menu |
| **Postel** | Ser tolerante com o que a pessoa digita | Aceitar CPF, data e telefone com ou sem pontuação; busca sem acento |

## Ação: tocar, clicar e esperar

| Lei | O que diz | Como aplicamos |
|---|---|---|
| **Fitts** | Alvo grande e perto é mais rápido de acertar | Cartão inteiro tocável; botões de 44 px de altura; ação perto do que ela afeta |
| **Doherty (400 ms)** | Resposta em menos de 0,4 s mantém a pessoa no fluxo | Animações de 200 a 400 ms; busca filtra enquanto digita; carregamento com esqueleto |
| **Jakob** | As pessoas esperam que o sistema funcione como os outros que já usam | Busca em cima, filtros ao lado, Ctrl K para buscar, Esc para fechar |
| **Lei do esforço do objetivo** | Quanto mais perto do fim, mais a pessoa se esforça | Barra de etapas no cadastro em passos ("Passo 3 de 4") |
| **Zeigarnik** | Tarefas incompletas são lembradas | Mostrar pendências ("7 alunos sem PEI") com a ação para resolver |
| **Pico e fim** | A experiência é lembrada pelo ponto alto e pelo final | Fim de tarefa com confirmação clara e agradável ("23 crianças ganharam vaga") |
| **Posição serial** | Lembramos melhor do primeiro e do último item | O mais importante no começo da tela; a ação principal no fim do cadastro |

## Regras que saem daqui (resumo)

1. Um botão principal por área.
2. No máximo 4 filtros rápidos.
3. Cadastro grande em passos, com revisão no fim.
4. Resposta em menos de 400 ms; animação entre 200 e 400 ms.
5. Destaque só para alerta de verdade (pulso).
6. Mesmo desenho para a mesma função em todo o sistema.
7. O sistema faz o trabalho pesado (automação, preenchimento rápido, dicas).
