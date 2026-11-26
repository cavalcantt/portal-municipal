# Regras para quem mexe neste código (pessoas e IAs)

Vale para o Claude Code, o Antigravity e qualquer dev. Leia antes de mudar algo.

## 1. Estrutura

```
pacotes/nucleo      município, módulos, usuário, permissões (não conhece módulo nenhum)
pacotes/nucleo_ui   design system: tema, componentes, ajuda passo a passo
modulos/<nome>      um módulo por pasta (educacao, saude, compras...)
apps/<nome>         apps que juntam os módulos (portal_prefeitura...)
docs/               arquitetura, escopo, fluxogramas (Mermaid), tarefas
ferramentas/        scripts (mapa do código etc.)
```

Dentro de cada módulo:

```
lib/<modulo>.dart        a DefinicaoModulo (menu e rotas) e o que o módulo exporta
lib/src/dominio/         modelos e regras de negócio (sem tela)
lib/src/dados/           providers e fontes de dados (demonstração hoje, Supabase depois)
lib/src/telas/           uma tela por arquivo, sempre com TelaPadrao
lib/src/widgets/         peças usadas só neste módulo
```

## 2. Regras (os testes em `apps/portal_prefeitura/test/arquitetura_test.dart` conferem)

1. **Módulo não importa outro módulo.** Só `nucleo` e `nucleo_ui`. Se dois módulos precisam da mesma coisa, ela sobe para o núcleo.
2. **O núcleo não conhece módulo nenhum.**
3. **Toda tela usa `TelaPadrao` e tem `passos:` (o "Como funciona").** Marque as partes da tela com `AlvoAjuda(id: ...)` e explique cada uma em um passo.
4. **Arquivo com no máximo 450 linhas.** Passou disso, divida por assunto.
5. **Só componentes e tokens do `nucleo_ui`** (`Cores`, `Espaco`, `Raio`, `Superficie`, `CartaoIndicador`, `Secao`, `TabelaDados`, `BarrasHorizontais`, `Rosca`, `Etiqueta`, `Aviso`, `EstadoVazio`). Nada de cor ou espaçamento solto no código.
6. Regra de negócio fica em `dominio/`, nunca dentro do `build` de uma tela.
7. **Nunca colocar chave, senha ou token no repositório.** Chaves entram por `--dart-define`.

## 3. Padrões de desenvolvimento

- **Linguagem:** código, nomes e comentários em **português** (`Aluno`, `frequenciaDa`, `encaixarAutomaticamente`). Termos técnicos do Flutter ficam como são.
- **Estado:** Riverpod 3 (`Provider`, `NotifierProvider`). **Rotas:** go_router, sempre com o caminho começando pelo módulo (`/educacao/alunos`).
- **Textos para o usuário:** frases curtas e simples, sem reticências, sem jargão. Números no padrão brasileiro com `Formato` (`1.251`, `90,6%`, `26/11/2026`).
- **Layout:** pensar no celular primeiro (`Grade`, `TabelaDados` já se ajustam). Largura máxima de 1320 px no conteúdo.
- **Acessibilidade:** todo botão de ícone tem `tooltip`; cor nunca é a única informação (use também texto ou ícone); contraste mínimo de 4,5:1.
- **Dados de exemplo:** sorteio com semente fixa, para a demonstração ser sempre igual.
- **Commits:** em português, curtos, com prefixo `feat:`, `fix:`, `refactor:`, `docs:` ou `chore:`. Uma ideia por commit.
- **Branches:** `main` sempre funcionando; trabalho em `feat/<assunto>`; o Antigravity em `antigravity/<numero>-<assunto>`.
- **Testes:**
  - regra de negócio nova → teste de unidade (ex.: matrícula automática);
  - tela nova → teste de widget que abre a tela e confere o principal;
  - fluxo importante (entrar, matricular) → teste de integração.

## 4. Skills que usamos

As skills são manuais prontos de "como fazer bem" cada tipo de tarefa. Ficam em
`C:\Users\Cavalcanti\Downloads\cinic_solutions\.claude\skills\` (Claude Code) e
`C:\Users\Cavalcanti\Downloads\cinic_solutions\.agents\skills\` (outros agentes). No Antigravity, peça para ler o `SKILL.md` da skill antes de começar.

| Para | Skill | Quando usar |
|---|---|---|
| **Design e layout** | `ui-ux-pro-max` | Escolher estilo, cores, tipografia, gráficos; revisar se a tela está bonita e fácil |
| | `impeccable` | Revisar e polir uma tela: hierarquia, espaçamento, estados vazios e de erro |
| | `design-taste-frontend` / `frontend-design` | Direção visual moderna, fugir do "cara de template" |
| | **Mobbin** (MCP) | Buscar telas de referência de apps e painéis reais antes de desenhar |
| **Acessibilidade** | `accessibility-review` / `web-design-guidelines` | Conferir contraste, toque, leitor de tela (prefeitura exige) |
| **Flutter** | `flutter-apply-architecture-best-practices` | Organizar camadas (domínio, dados, tela) |
| | `flutter-build-responsive-layout` | Tela que funciona no celular, tablet e computador |
| | `flutter-fix-layout-issues` | Erros de layout (overflow, tamanho infinito) |
| **Testes** | `flutter-add-widget-test` | Teste de uma tela |
| | `flutter-add-integration-test` | Teste de um fluxo inteiro |
| | `dart-run-static-analysis` | `flutter analyze` e `dart fix` |
| | `dart-fix-runtime-errors` | Corrigir erro que só aparece rodando |
| **Revisão de código** | `code-review` / `ponytail-review` | Revisar uma mudança antes de juntar na `main` |
| | `ponytail-audit` | Auditoria do projeto inteiro (bugs, código morto, o que enxugar) |
| | `security-audit` | Segurança antes de publicar |
| **Mapa do código** | `graphify` | Gerar o grafo do código para entender quem usa quem (ver seção 5) |
| **Banco** | `supabase` / `supabase-postgres-best-practices` | Tabelas, RLS, migrações, desempenho |
| **LGPD** | `lgpd-audit` / `lgpd-eca-digital-minors` | Dados de crianças, saúde e cidadãos |

## 5. Obsidian: ver o código e a documentação como mapa

O Obsidian é **gratuito e não precisa de conta**. Ele só abre uma pasta do computador.

1. Instale em https://obsidian.md e escolha **Open folder as vault**, apontando para a pasta `portal_municipal`.
2. Em `docs/` estão a arquitetura, o escopo de cada módulo e os fluxogramas em **Mermaid**. O Obsidian desenha os fluxogramas sozinho, e o GitHub também.
3. **Mapa do código:** rode `bash ferramentas/mapa_codigo.sh obsidian`. Ele gera `graphify-out/obsidian/`, com uma nota por parte do código ligada às notas que ela usa. No Obsidian, abra a **visão de grafo** (Ctrl+G) para navegar.
4. Sem Obsidian, o mesmo mapa sai em `graphify-out/graph.html`, que abre no navegador.

A pasta `graphify-out/` e as configurações pessoais do Obsidian (`.obsidian/workspace*`) ficam fora do git. Refaça o mapa sempre que entrar algo grande.

Ao documentar uma decisão ou um fluxo novo, crie uma nota em `docs/` e ligue as notas com `[[nome-da-nota]]`.

## 6. Antes de entregar

```bash
flutter analyze                          # na raiz: zero avisos
cd apps/portal_prefeitura && flutter test
```

## 7. Como dividir o trabalho entre IAs

Veja `docs/COLABORACAO.md`.
