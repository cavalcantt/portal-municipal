# Referências visuais (pasta do Pinterest do Ruan)

Pasta: https://br.pinterest.com/ruansilvacavalcanti1320/layout-e-ideias-de-desenvolvimento/ (41 pins; sem login aparecem 20).
Use como **inspiração de jeito**, nunca para copiar. Tudo continua obedecendo o `AGENTS.md` (sem borda colorida, texto inteiro, modal padrão, cartões com elevação 1,5).

## O que pegar de cada referência e onde usar

| Referência | O que tem de bom | Onde usar no Portal |
|---|---|---|
| **Painel de rastreio de cargas** (lista de cartões à esquerda, detalhe com mapa e rota à direita) | Lista + detalhe lado a lado, mapa com a rota, status no cartão | **Transporte escolar** (rotas e ônibus), **zeladoria/chamados** (ocorrência no mapa) |
| **Galpão em 3D** (cargas vistas de cima, cartões com barra de carregamento) | Objeto 3D no topo do painel, números grandes embaixo | **Almoxarifado** (estoque por escola), ocupação de vagas por escola |
| **Caminhão 3D com capacidade (82%)** | Uma imagem 3D que mostra a lotação de forma visual | **Ocupação**: ônibus escolar lotado, turma cheia, creche sem vaga |
| **Base de conhecimento com pastas** (árvore de pastas à esquerda, pastas grandes, lista de arquivos) | Pastas com cara de pasta, árvore + conteúdo | **Documentos** do aluno e da escola, Protocolo e GED |
| **Docs com atalhos em pastas e gráfico de engajamento** | Atalhos visuais em fileira, gráfico de linha leve | Página inicial de cada módulo (atalhos) |
| **Painel de saúde (Panacea)** com "AI Insights" e agenda | Bloco **"Leitura por IA"** com 2 ou 3 frases, risco alto/médio/baixo, agenda do dia | **Leitura do relatório**, **risco de evasão**, módulo Saúde |
| **Painel de saúde com corpo humano** e cartões de sinais | Ilustração central + cartões em volta | Ficha do aluno da inclusão (áreas do PEI em volta do avatar) |
| **E-commerce em vidro fosco** (cartões com ícone, gráfico de linha, rosca, funil) | Indicadores com variação (↑ 12,5%), **funil** | Painel da rede: **funil da matrícula** (pedidos → vaga → matrícula) |
| **Painel "Good Morning"** com gráfico de barras escuras e cartão de entrega | Saudação + barras fortes + cartão com foto | Painel do prefeito / da Secretaria |
| **Painel de vagas (Jobgio)** com "Quick Stats" em fileira | Fileira de indicadores pequenos e iguais | Topo de toda tela de lista (já temos a `Grade`; deixar mais enxuta) |
| **Lista de entregadores (Parclgo)** com filtros em linha | Busca + 3 seletores + botão principal na mesma linha | `BarraFiltros` (está alinhada com o nosso padrão) |
| **Frota (Fleet)** com 3 colunas: grupos, lista, detalhe | Navegação em 3 colunas para muitos itens | **Patrimônio** e **transporte** (frota de ônibus) |
| **Pipeline de negócios** com etapas no topo | Etapas como trilha clicável, atividade em linha do tempo | **Matrícula** e **processos** (etapas do pedido), histórico do aluno |
| **Ingresso/comprovante** ("Thank you", código de barras) | Comprovante bonito no fim de uma tarefa | **Comprovante de matrícula** e **declaração** com QR code |
| **Apps de aprendizado coloridos** (Learning plan, leaderboard) e **jogos de palavras** | Tom lúdico, progresso em %, ranking | App da **família** e do **aluno** (EducaIn/Quati), não no painel da prefeitura |
| **Telas com personagem** (Plopp, olhos grandes) | Personagem dando boas-vindas | Telas vazias e boas-vindas do app da família (o Quati) |

## Regras que saem das referências

1. **Lista + detalhe:** em tela grande, tocar num item abre o detalhe **ao lado** (painel à direita), não sempre uma modal. A modal fica para ação (cadastrar, confirmar). No celular, o detalhe vira tela cheia.
2. **3D com propósito:** 3D só onde ele **explica um número** (lotação, estoque, ocupação). Não é enfeite.
3. **Mapa com rota e marcadores** sempre que houver endereço (transporte, chamados, alunos por bairro).
4. **Bloco "Leitura por IA"** igual em todas as telas: título, 2 ou 3 frases curtas e o nível (baixo, médio ou alto).
5. **Indicador com variação:** o número grande vem com a seta e a variação do período ("↑ 12% em relação ao mês passado").
6. **Etapas como trilha** no topo de processos longos (matrícula, transferência, processo).
7. **Comprovante bonito** no fim de toda tarefa que gera documento.
8. O tom **lúdico e colorido** é para os apps da família e do aluno. O portal da prefeitura é **clean e sóbrio**, com a cor da cidade.
9. **Alternância Cards ↔ Grade Funcional (`VisaoDados` + `GradeFuncional`):** toda listagem operacional oferece uma cápsula fluida no topo para alternar entre cartões visuais (padrão inicial) e grade tabular funcional com importação CSV/Excel, ordenação em 3 estados por coluna, filtros inline por palavras e operadores (`>=`, `<`, faixas), colunas calculadas básicas (`fx`) e agregações ao vivo (`Soma`, `Média`, `Mediana`, `Mínimo`, `Máximo`, `Contagem`) no rodapé e na barra inferior de seleção.
