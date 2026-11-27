# Integração: Portal da Prefeitura, app da família e app do professor

> Os três conversam entre si. Antes de mexer na Educação do portal, entenda os dois apps abaixo.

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
| Tarefas e atividades para casa | Professor | Família |
| PEI e evolução | Professor com a escola | Portal (inclusão), família e clínica (com autorização) |
| PTI da clínica ou UBS | Saúde | Professor e família |
| Retirada segura (QR) | Família gera o código | Escola confere |
| Documentos (declaração, histórico) | Portal | Família baixa no app |

## Regras

- **Um banco por município**, os três apps lendo do mesmo lugar, cada um com o que seu perfil pode ver (RLS por cargo, escola e turma).
- Dado de criança com deficiência ou de saúde: só quem a família autorizou vê (LGPD).
- Nenhuma chave ou senha no código.
