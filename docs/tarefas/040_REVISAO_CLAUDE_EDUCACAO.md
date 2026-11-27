# Revisão do Claude: módulo Educação (26/11/2026)

> Para o Antigravity. Faça na ordem. Uma branch por item: `antigravity/04N-nome`.

## Estado

- 33 telas, análise sem avisos, testes de arquitetura passando. Visual limpo e consistente (painel, leitura por IA, atalhos com ícone, alertas com pulso).
- O CSV marca 842 de 844 itens obrigatórios como `atende`. **Isso é autodeclarado.** Antes da prova de conceito, cada item precisa ser conferido na tela (item 045).

## O que falta para fechar a Educação

### 041 · Controle por cargo de verdade (o mais importante)
Hoje todo perfil vê tudo: nenhuma `TelaModulo` usa `cargos:` e nenhuma tela filtra pela escola de quem entrou.
- Incluir os cargos **professor**, **professor de AEE**, **profissional de apoio**, **secretário escolar** e **nutricionista** no `Cargo` (núcleo).
- Definir em cada `TelaModulo` quem vê (`cargos:`). Ex.: VAAR, Seleção e remoção e Perfis e acessos só Secretaria; Diário e Frequência para professor; Alimentação para nutricionista.
- **Escopo por escola:** diretor, coordenador e secretário escolar veem só a escola dele (`Usuario.unidade`); professor só as turmas dele. Fazer isso num provider único (ex.: `escopoProvider`) que todas as telas usam para filtrar, não tela por tela.
- Ações também por cargo: só a Secretaria roda a matrícula automática; só o professor lança nota da própria turma.
- **Professor da turma (regular) vê somente a parte regular:** as turmas dele, chamada, notas, diário, plano de aula e as atividades da turma. **Não vê** PEI, PTI, laudos, registros de AEE nem o diário clínico dos alunos. Para um aluno da inclusão, aparece só uma marca discreta "Acompanhado pelo AEE" e o nome do professor de AEE, para os dois conversarem.
- **Professor de AEE e profissional de apoio veem somente a parte de AEE e inclusão:**
  - cargos novos: **professor de AEE** (sala de recursos) e **profissional de apoio** (acompanha o aluno em sala);
  - o menu deles mostra só: os **alunos da inclusão que estão com eles**, o **PEI** desses alunos, o **PTI da saúde**, o **registro diário** (como foi o dia, metas, comportamento, crises), as **atividades adaptadas** (com a biblioteca) e a conversa com a família e com a professora da turma;
  - não veem notas, frequência da turma, matrícula, merenda, transporte nem dados de outros alunos;
  - o profissional de apoio **registra**, mas quem aprova o PEI é a escola (professor de AEE e coordenação).
- Perfis de demonstração na entrada: Secretária, Diretora, Professora, Professora de AEE, Profissional de apoio e Nutricionista, cada um vendo o que deve.
- Teste: entrar como diretora e conferir que só aparece a escola dela; entrar como professora e conferir o menu reduzido.

### 046 · Integrar o PEI e o PTI da clínica no portal
O portal precisa ter a opção de **trazer o PTI (plano terapêutico) e o PEI feitos pela clínica ou pela UBS** para dentro do sistema, ligados ao aluno.
- **Três jeitos de entrar**, na ficha do aluno da inclusão (aba "Planos"):
  1. **Integração direta:** a clínica que usa o nosso sistema de saúde (Quati Gestão, Cinic) envia o plano, e ele chega sozinho, com as metas. Começar com a ligação preparada (formato do dado e tela de "planos recebidos"), mesmo antes de a outra ponta existir.
  2. **Enviar o arquivo:** PDF ou foto do plano, com **leitura por OCR**, que separa as metas e áreas para a pessoa revisar.
  3. **Cadastro manual em passos**, com Preenchimento rápido.
- Cada plano guarda: origem (clínica, UBS ou profissional), profissional e especialidade (fono, TO, psicologia), data, validade, metas por área e o arquivo original.
- **Autorização da família obrigatória** (LGPD): sem o "autorizo compartilhar com a escola" da família, o plano não entra. O pedido de autorização sai pelo EducaIn família.
- O professor de AEE transforma as metas do PTI em metas do **PEI da escola** (botão "Usar no PEI"), e a evolução da escola volta para a clínica, se a família autorizar.
- Na tela de Educação inclusiva: quantos alunos têm o PTI integrado, quais estão sem e quais vencem.

### 042 · Plano de aula
Não existe tela de planejamento (o edital tem o assunto "Planejamento").
- Tela **Plano de aula** no grupo "Vida escolar": o professor monta o plano por turma e semana (objetivos, habilidades da **BNCC** com busca, conteúdo, metodologia, recursos, avaliação), em **cadastro em passos** com **Preenchimento rápido** (sugere habilidades da BNCC pelo ano e componente).
- Fluxo de aprovação: professor envia → coordenador aprova ou devolve com comentário (trilha de etapas, alerta "Aguardando aprovação").
- Ligação: o plano aprovado aparece no **Diário de classe** como conteúdo previsto do dia; a **Supervisão** vê quantos planos estão atrasados por escola.
- Para alunos com PEI, o plano mostra as **adaptações** do aluno.

### 043 · Cadastro de profissionais
A tela de Professores lista, mas não cadastra.
- **Novo profissional** em passos: dados pessoais (com **OCR** do RG/CPF), vínculo (efetivo, contratado, eventual), cargo e função, formação e habilitação (com anexos), lotação (escola, turno, carga horária) e acesso ao sistema (gera o login e o cargo do item 041).
- Preenchimento rápido e validação de CPF e de acúmulo de cargo (avisa se passar da carga permitida).
- Serve para professor, diretor, coordenador, secretário escolar, merendeira, monitor de transporte e equipe de apoio.

### 044 · Ajustes de texto
- Evitar "aluno(s)" e "vaga(s)": escrever no singular ou plural conforme o número ("1 aluno", "9 alunos").

### 045 · Conferência do edital
Para cada item obrigatório marcado `atende`, conferir que a tela realmente faz aquilo. Os que só aparecem como texto ou botão sem ação voltam para `parcial`, com uma tarefa para completar.

## Layout: o que aproveitar mais das referências do Pinterest

1. **Lista + detalhe ao lado** em tela larga: em Alunos, Professores, Escolas, Transporte e Almoxarifado, tocar no cartão abre o detalhe num painel à direita (a lista continua visível). Modal só para ações.
2. **Indicador com variação** em todos os painéis (o painel principal já tem "↑ 3,2%"; levar o mesmo para os painéis de cada tela).
3. **Etapas em trilha** no topo de processos: plano de aula, atribuição de aulas, pedido de almoxarifado, transferência de aluno.
4. **Comprovante bonito** (estilo ingresso com QR) no fim de matrícula, declaração e entrega de uniforme.
5. **3D só onde explica um número:** ocupação da escola, lotação do ônibus, estoque da merenda.
6. **Bloco "Leitura por IA"** igual em todas as telas com dados (já existe no painel; replicar em Frequência, Rendimento, Transporte e Alimentação).
