# Integração: Portal da Prefeitura, app da família e app do professor

> Os três conversam entre si. Antes de mexer na Educação do portal, entenda os dois apps abaixo.

## Como funciona e qual é o nosso diferencial

Todo concorrente tem matrícula, diário, notas e frequência. **O nosso diferencial é ligar a clínica e a escola para as crianças neurodivergentes (TEA, TDAH e outras), com a família junto.** É isso que a prefeitura não encontra em nenhum outro sistema, e é o que vende.

O caminho de uma criança com TEA, por exemplo:

1. **Clínica ou UBS:** a terapeuta (fono, TO, psicóloga) faz o **PTI**, o plano terapêutico, com as metas da criança.
2. **Escola:** o PTI chega ao app da professora. A escola monta o **PEI** (Plano Educacional Individualizado) continuando aquelas metas em sala.
3. **Professora de AEE e profissional de apoio no dia a dia:** pelo app, **lançam as informações** da criança (a professora da turma regular não vê essa parte): como foi o dia, o avanço em cada meta do PEI, comportamento, crises, o que funcionou.
4. **Atividades:** a professora **passa atividades** para a criança fazer em sala e em casa.
5. **Família:** recebe a atividade no EducaIn família, faz com a criança e marca como feita. O diário de casa (sono, crises, rotina) também volta para a escola.
6. **Relatório:** tudo vira a evolução da criança, que a Secretaria de Educação, a Secretaria de Saúde e a clínica acompanham, com a autorização da família.

A criança treina **na clínica, na escola e em casa, sobre o mesmo plano**. Isso é o centro do produto: toda tela que tocar em inclusão, PEI, PTI ou atividades precisa deixar esse caminho claro e fácil.

### Integração do PEI e do PTI da clínica

O portal **traz para dentro do sistema** o PTI e o PEI feitos pela clínica ou pela UBS, ligados ao aluno, de três jeitos: integração direta com o nosso sistema de saúde (Quati Gestão, Cinic), envio do arquivo com leitura por OCR ou cadastro manual. Só com a **autorização da família**, pedida pelo EducaIn família. Detalhes na tarefa 046 de `docs/tarefas/040_REVISAO_CLAUDE_EDUCACAO.md`.

### Quem vê o quê

- **Professor da turma (regular):** só a parte regular (turma, chamada, notas, diário, plano de aula, atividades da turma). Não vê PEI, PTI, laudos nem registros de AEE; só uma marca "Acompanhado pelo AEE" com o nome do professor de AEE.

### Professor de AEE e profissional de apoio

No app do professor e no portal, o **professor de AEE** (sala de recursos) e o **profissional de apoio** (acompanha o aluno em sala) veem **somente a parte de AEE e inclusão**: os alunos da inclusão que estão com eles, o PEI e o PTI desses alunos, o registro diário, as atividades adaptadas e a conversa com a família e com a professora da turma. Nada de notas, frequência da turma ou dados de outros alunos.

### Atividades para todas as crianças, com e sem neurodivergência

- A professora passa atividades para **a turma toda** (tarefa de casa, leitura, exercício) e também **atividades individuais** para quem tem PEI, adaptadas ao plano dele.
- Uma atividade pode ser para a turma inteira, para um grupo ou para um aluno só. A versão adaptada aparece para o aluno com PEI, e a comum para os outros.

### Biblioteca de atividades

- Uma **biblioteca única de atividades** (as mais de 100 atividades do EducaIn, feitas em passos curtos, mais os jogos educativos) fica disponível em **dois lugares**:
  - **no Portal**, onde a Secretaria e a coordenação organizam, aprovam e podem acrescentar atividades da rede;
  - **no app da professora**, onde ela **busca, filtra** (área: comunicação, autonomia, coordenação, regulação, leitura, matemática; idade; tempo) e **seleciona** a atividade para mandar à turma ou ao aluno.
- Cada atividade tem: objetivo, área, faixa de idade, passos, material necessário, a versão adaptada e a ligação com as metas do PEI e as habilidades da BNCC.
- A atividade enviada aparece para a família no EducaIn, que marca como feita. A professora e o portal veem quem fez.
- A biblioteca é **um dado só**, lido pelos três apps (não copiar atividades em cada app).

## Os apps

| App | Para quem | Pasta | Repositório | Publicado em |
|---|---|---|---|---|
| **Portal da Prefeitura** (este projeto) | Secretaria, diretores, coordenadores | `Downloads/portal_municipal` | (a criar: PORTAL-MUNICIPAL) | — |
| **EducaIn família** (o "Quati da escola") | Pais e responsáveis | `Downloads/educain_familia_app` | github.com/cavalcantt/EDUCAIN-FAMILIA | https://educain-familia-app.web.app |
| **App do professor** | Professores da rede | `Downloads/educain_professor` | github.com/cavalcantt/EDUCAIN-PROFESSOR | https://educain-professor.web.app |

O **Quati do aprendiz** (`Downloads/aprendiz_ia`, app quati.ia das lojas) **não entra nesta integração**. Não mexa nele.

## O que o Antigravity deve fazer com os dois apps

1. **Ler e analisar** os dois projetos: telas, modelos de dados, o que já existe e o que está só com dados de exemplo.
   - Família: veja `lib/features/escola/` (agenda, boletim, frequência, documentos, conversa, PEI, retirada por QR, matrícula) e o resto do app (atividades, jogos, diário, prancha).
   - Professor: veja `lib/presentation/screens/` (turmas, alunos, notas, atividades, relatórios, conversa, comunidade, PTI da clínica).
2. Escrever o resultado em `docs/tarefas/050_ANALISE_INTEGRACAO.md`:
   - o que cada app já tem e o que falta para conversar com o portal;
   - **o mesmo dado com nomes diferentes** nos três (ex.: aluno, turma, escola, frequência, nota) e qual nome fica;
   - um **modelo de dados único** proposto para o banco (as tabelas que os três vão ler e gravar);
   - a lista de mudanças em cada app, em ordem.
3. **Não alterar os dois apps ainda.** Primeiro o Ruan aprova a análise. Depois disso, as mudanças entram em branches próprias em cada repositório (`antigravity/integracao-<nome>`), e o Claude revisa.

## Como os dados circulam

```mermaid
flowchart LR
  subgraph Prefeitura[Portal da Prefeitura]
    S[Secretaria]
  end
  subgraph Prof[App do professor]
    P[Professor]
  end
  subgraph Fam[EducaIn família]
    F[Família]
  end
  S -- turmas, alunos, calendário, comunicados --> P
  S -- comunicados, vaga encontrada, documentos --> F
  P -- chamada, notas, diário, plano de aula, atividades --> S
  P -- tarefas, recados, atividades para casa --> F
  F -- pedido de vaga, justificativa de falta, cientes, mensagens --> S
  F -- mensagens, atividade feita em casa --> P
  Saude[Clínica / UBS<br/>PTI] -- plano terapêutico --> P
  Saude -- plano terapêutico --> F
  P -- PEI e evolução --> Saude
```

| Dado | Quem cria | Quem vê |
|---|---|---|
| Escolas, turmas, alunos, matrícula | Portal (Secretaria) | Professor e família |
| Pedido de vaga | Família (app) ou Secretaria | Portal; a família recebe o resultado |
| Chamada e frequência | Professor | Portal (busca ativa, Bolsa Família) e família |
| Notas e boletim | Professor | Portal (rendimento) e família |
| Diário e plano de aula | Professor | Portal (supervisão); o coordenador aprova |
| Comunicados e eventos | Portal ou escola | Família (aviso no celular) e professor |
| Tarefas e atividades para casa | Professor (escolhendo da biblioteca) | Família, que marca como feita; portal acompanha |
| Biblioteca de atividades | Rede (portal) e EducaIn | Professor (seleciona), família (faz), portal (organiza e aprova) |
| Informações diárias da criança com PEI | Professor | Portal (inclusão), família e clínica (com autorização) |
| PEI e evolução | Professor com a escola | Portal (inclusão), família e clínica (com autorização) |
| PTI da clínica ou UBS | Saúde | Professor e família |
| Retirada segura (QR) | Família gera o código | Escola confere |
| Documentos (declaração, histórico) | Portal | Família baixa no app |

## Regras

- **Um banco por município**, os três apps lendo do mesmo lugar, cada um com o que seu perfil pode ver (RLS por cargo, escola e turma).
- Dado de criança com deficiência ou de saúde: só quem a família autorizou vê (LGPD).
- Nenhuma chave ou senha no código.
