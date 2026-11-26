# Regras para quem mexe neste código (pessoas e IAs)

Vale para o Claude Code, o Antigravity e qualquer dev. Leia antes de mudar algo.

## Estrutura

```
pacotes/nucleo      município, módulos, usuário, permissões (não conhece módulo nenhum)
pacotes/nucleo_ui   design system: tema, componentes, ajuda passo a passo
modulos/<nome>      um módulo por pasta (educacao, saude, compras...)
apps/<nome>         apps que juntam os módulos (portal_prefeitura...)
docs/               arquitetura, escopo, fluxogramas (Mermaid), tarefas
```

## Regras (os testes em `apps/portal_prefeitura/test/arquitetura_test.dart` conferem)

1. **Módulo não importa outro módulo.** Só `nucleo` e `nucleo_ui`. Se dois módulos precisam da mesma coisa, ela sobe para o núcleo.
2. **O núcleo não conhece módulo nenhum.**
3. **Toda tela usa `TelaPadrao` e tem `passos:` (o "Como funciona").** Marque as partes da tela com `AlvoAjuda(id: ...)`.
4. **Arquivo com no máximo 450 linhas.** Passou disso, divida por assunto.
5. **Só componentes do `nucleo_ui`** (cores de `Cores`, espaços de `Espaco`). Nada de cor solta no código.
6. Dentro de um módulo: `dominio/` (modelos e regras, sem Flutter de tela), `dados/` (providers e fontes), `telas/`, `widgets/`.
7. Textos para o usuário em português simples, sem reticências.
8. **Nunca colocar chave, senha ou token no repositório.**

## Antes de entregar

```bash
flutter analyze            # na raiz: zero avisos
cd apps/portal_prefeitura && flutter test
```

## Como dividir o trabalho entre IAs

Veja `docs/COLABORACAO.md`.
