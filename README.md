# Portal Municipal

Plataforma modular para prefeituras de cidades pequenas: um núcleo comum e módulos liberados por contrato. O primeiro módulo é a **Educação (EducaIn)**.

- Arquitetura: [`docs/ARQUITETURA.md`](docs/ARQUITETURA.md)
- Escopo da Educação: [`docs/ESCOPO_EDUCACAO.md`](docs/ESCOPO_EDUCACAO.md)
- Escopo do Protocolo e GED: [`docs/ESCOPO_GED.md`](docs/ESCOPO_GED.md)
- Escopo do Estoque, Almoxarifado e Farmácia: [`docs/ESCOPO_ESTOQUE.md`](docs/ESCOPO_ESTOQUE.md)
- Gestão empresarial (Estoque, Compras, RH e Financeiro para empresas): [`docs/ESCOPO_GESTAO_EMPRESARIAL.md`](docs/ESCOPO_GESTAO_EMPRESARIAL.md)
- Regras para quem programa: [`AGENTS.md`](AGENTS.md)
- Como dividir o trabalho entre IAs: [`docs/COLABORACAO.md`](docs/COLABORACAO.md)

## Rodar

```bash
flutter pub get                                   # na raiz (monorepo)
cd apps/portal_prefeitura
flutter run -d chrome                              # Guararapes (padrão)
flutter run -d chrome --dart-define=MUNICIPIO=auriflama
flutter test
```

Na tela de entrada, use um dos perfis de demonstração (Secretária de Educação ou Diretora).
