# Como o Claude Code e o Antigravity trabalham juntos

Não existe uma conexão direta entre as duas IAs. O que funciona é dividir o trabalho por **arquivos e git**, igual a dois devs:

## Papéis

| Quem | Faz |
|---|---|
| **Claude Code** (orquestrador) | Arquitetura, núcleo, regras de negócio, revisão do que o Antigravity fez, testes e commits |
| **Antigravity** (executor) | Telas a partir de uma tarefa bem descrita, imagens e artes, ajustes visuais, dados de exemplo |
| **Você** | Escolhe o que entra, testa no navegador e aprova |

## O fluxo

1. O Claude escreve a tarefa em `docs/tarefas/NNN_nome.md`, com o objetivo, os arquivos que podem ser mexidos, o modelo a seguir e o critério de pronto.
2. Você abre a tarefa no Antigravity: *"faça a tarefa docs/tarefas/NNN_nome.md seguindo o AGENTS.md"*.
3. O Antigravity trabalha numa branch `antigravity/NNN-nome` e faz commit.
4. O Claude revisa a branch (diff, `flutter analyze`, testes da arquitetura), corrige o que precisar e junta na `main`.

As regras do `AGENTS.md` e os testes de arquitetura garantem que os dois escrevam no mesmo padrão.

## Modelo de tarefa

```markdown
---
status: pendente        # pendente | fazendo | revisar | feito
dono: antigravity
branch: antigravity/012-transporte
---
## Objetivo
O que a tela faz e para quem.

## Pode mexer
- modulos/educacao/lib/src/telas/transporte_tela.dart (novo)
- modulos/educacao/lib/educacao.dart (só adicionar a tela no grupo)

## Siga o modelo
modulos/educacao/lib/src/telas/escolas_tela.dart

## Pronto quando
- [ ] usa TelaPadrao com passos de ajuda
- [ ] flutter analyze sem avisos
- [ ] testes da arquitetura passando
```
