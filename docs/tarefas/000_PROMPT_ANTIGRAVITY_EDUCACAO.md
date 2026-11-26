# Prompt para o Antigravity: terminar o módulo Educação

> Copie tudo abaixo da linha e cole no Antigravity, com a pasta `Downloads\portal_municipal` aberta.

---

Você vai terminar o **módulo Educação** do Portal Municipal, um sistema de gestão para prefeituras de cidades pequenas (Guararapes, Auriflama, General Salgado, em SP). Ele precisa **cobrir o edital de Guararapes inteiro**, porque na licitação a empresa só passa na prova de conceito se demonstrar **pelo menos 80% dos itens**. O diferencial é ser **mais bonito, mais fácil, mais automático e mais tecnológico** que os concorrentes.

## Antes de escrever qualquer código, leia nesta ordem

1. `AGENTS.md`: as regras do projeto. **Siga todas**, principalmente a seção 3, de padrões de design.
2. `docs/REQUISITOS_EDITAIS.md`: o que as prefeituras pedem e as áreas do módulo.
3. `docs/LEIS_UX.md`: as leis de UX que guiam o layout.
3c. `docs/ESCOPO_GED.md` e `docs/ESCOPO_ESTOQUE.md`: os próximos módulos, depois que a Educação estiver completa (documentos com trâmite e assinatura; estoque, almoxarifado, patrimônio e farmácia). Leia já, porque a Educação usa peças deles (pasta do aluno, merenda, material escolar).
3b. `docs/REFERENCIAS_VISUAIS.md`: as referências visuais escolhidas pelo Ruan (lista + detalhe, mapa com rota, 3D que explica um número, bloco de leitura por IA, etapas em trilha, comprovante bonito).
4. `docs/editais/guararapes_pe056_2026.csv`: os 1.547 itens do edital (separados por `;`). As colunas `modulo` e `subgrupo` dizem o assunto, `obrigatorio` diz se é obrigatório e `requisito` traz o texto do item.
5. Os modelos prontos (copie o jeito de fazer):
   - **Tela de lista com filtros:** `modulos/educacao/lib/src/telas/vagas_tela.dart`
   - **Cadastro em passos com preenchimento rápido:** `modulos/educacao/lib/src/widgets/novo_pedido.dart`
   - **Painel com indicadores e gráficos:** `modulos/educacao/lib/src/telas/painel_tela.dart`
   - **Regras de negócio fora da tela:** `modulos/educacao/lib/src/dominio/rede.dart`
   - **Dados de exemplo com semente fixa:** `modulos/educacao/lib/src/dados/demo.dart`
6. As skills de design e de teste, em `C:\Users\Cavalcanti\Downloads\cinic_solutions\.agents\skills\`. Leia o `SKILL.md` de `ui-ux-pro-max`, `impeccable` e `flutter-add-widget-test`.

## Regras que não podem ser quebradas (os testes conferem)

- Módulo só usa `nucleo` e `nucleo_ui`. Nunca importa outro módulo.
- Toda tela usa `TelaPadrao` com `passos:` (o "Como funciona") e marca as partes com `AlvoAjuda`.
- **Texto sempre inteiro:** proibido `TextOverflow.ellipsis`.
- **Sem borda colorida.** Alerta é uma etiqueta com o nome do problema, que pulsa no canto superior direito do cartão: `CartaoItem(alerta: (texto: 'Sem PEI', cor: Cores.alerta), explicacaoAlerta: 'o motivo')`. Explique os alertas da tela no "Como funciona". Nunca um ponto colorido sozinho.
- **Modal só pela `mostrarModal`** ou pela `mostrarCadastroEmPassos`. Proibido `showDialog` direto e **proibido bottom sheet** (`showModalBottomSheet`): na web é sempre modal.
- Listas com `ListaCartoes` + `CartaoItem`. `TabelaDados` só para lançar notas, chamada ou comparar muitas colunas.
- Toda tela com informação tem `BarraFiltros` (busca com Ctrl K, período quando houver data, no máximo 4 filtros rápidos). O resto vai no **multifiltro**, que é feito de **campos de seleção múltipla com pesquisa** (`GrupoFiltro` → `CampoMultiSelecao`), nunca uma nuvem de tags.
- Formulário grande vira `mostrarCadastroEmPassos` com **Preenchimento rápido**.
- Arquivo com no máximo 450 linhas.
- Código e textos em português simples.

## O que fazer (uma branch por tarefa: `antigravity/NNN-nome`)

Cada tarefa abaixo vira **uma tela (ou poucas) no menu do módulo**, cobrindo os assuntos do edital entre parênteses. Para cada uma:
1. Leia no CSV os itens daqueles assuntos.
2. Crie o modelo em `dominio/`, os dados de exemplo em `dados/` e a tela em `telas/`.
3. Registre a tela no grupo certo em `lib/educacao.dart`.
4. Escreva um teste de widget que abre a tela e confere o principal.
5. Rode `flutter analyze` (zero avisos) e `cd apps/portal_prefeitura && flutter test` (tudo verde).
6. Faça o commit.

| Nº | Tela | Grupo do menu | Assuntos do edital | Automação e tecnologia que deve ter |
|---|---|---|---|---|
| 010 | **Mapa da rede** (no painel) | Painel | Geolocalização, Cadastramento de Endereços | Mapa com `flutter_map` + OpenStreetMap: escolas, alunos por bairro, pedidos de vaga e risco de evasão em cores |
| 011 | **Risco de evasão** | Painel | Monitoramento da Frequência Escolar | Nota de risco por aluno (frequência, notas, faltas seguidas, transporte), lista dos maiores riscos com o motivo |
| 012 | **Frequência e busca ativa** | Vida escolar | Monitoramento da Frequência, Diário de Classe (frequência) | Ficha de busca ativa em passos (contato, visita, Conselho Tutelar), aviso automático à família |
| 013 | **Cadastro do aluno** | Vida escolar | Cadastro de Aluno, Coleta de Turma | Cadastro em passos com Preenchimento rápido e **leitura de documento por OCR** (ML Kit no celular; no web, enviar a imagem) |
| 014 | **Diário de classe** | Vida escolar | Diário de Classe Online, Supervisão do Diário | Chamada e notas em `TabelaDados` (digitação em sequência), conteúdo e ocorrências; supervisão com pendências |
| 015 | **Rendimento e histórico** | Vida escolar | Rendimento Escolar, Histórico Escolar, Certificado | Fechamento do bimestre e do ano; histórico com prévia antes de imprimir |
| 016 | **Documentos escolares** | Vida escolar | Documentos Escolares Diversos | Declarações e transferências geradas sozinhas, com **QR code de validação** e prévia antes de imprimir |
| 017 | **Calendário letivo** | Vida escolar | Calendário Escolar | Conta automática dos dias letivos (mínimo de 200) e alerta se faltar |
| 018 | **Portfólio infantil** | Educação infantil | Portfólio Infantil | Registros com foto por campo de experiência (BNCC) |
| 019 | **PEI e currículo adaptado** | Inclusão | Necessidades Especiais, Currículo Adaptado | Metas do PEI ligadas ao PTI da saúde, evolução por meta |
| 020 | **Professores e lotação** | Pessoas | Perfil do Professor, Lotação Docente e Não Docente, Acúmulo de Cargo | Lotação sugerida pela carga horária |
| 021 | **Atribuição de aulas** | Pessoas | Atribuição Classes/Turmas, Substituição de Suporte Pedagógico | Classificação automática por pontuação |
| 022 | **Frequência dos servidores** | Pessoas | Controle de Frequência dos Servidores, Protocolo/Atestados | Atestado com OCR; "Ficha 100" com prévia |
| 023 | **Seleção e remoção** | Pessoas | Processo Seletivo Externo, Cadastro Reserva, Concurso de Remoção | Classificação automática e convocação |
| 024 | **Formação continuada** | Pessoas | Formação Continuada | Certificado com QR code |
| 025 | **Transporte escolar** | Apoio ao aluno | Transporte Escolar | **Rotas no mapa**, alunos por rota, presença no ônibus por QR ou NFC |
| 026 | **Alimentação escolar** | Apoio ao aluno | Alimentação Escolar | Cardápio por faixa etária, estoque por escola, alerta de alergia |
| 027 | **Uniformes e material** | Apoio ao aluno | Uniformes Escolares, Material Escolar | Entrega por aluno com QR |
| 028 | **Biblioteca** | Apoio ao aluno | Biblioteca | Empréstimo por QR, atrasos com aviso |
| 029 | **Almoxarifado e patrimônio** | Unidades | Almoxarifado e Patrimônios, Controle de Patrimônio | Etiqueta de patrimônio com **QR e NFC**, pedidos das escolas |
| 030 | **Manutenção e espaços** | Unidades | Manutenção Predial, Agendamento de Espaços Físicos, Telefonia, Suporte de TI, Infraestrutura | Chamado com foto e local no mapa; agenda de espaços sem conflito |
| 031 | **Qualidade dos serviços** | Unidades | Avaliação de Qualidade de Serviços | Avaliação por formulário curto, ranking dos serviços |
| 032 | **Supervisão escolar** | Pedagógico | Supervisão Escolar, Planejamento | Visitas com roteiro, termos e pendências |
| 033 | **Avaliações e simulados** | Pedagógico | Avaliação/Apuração de Simulados, Gestão de Avaliações | Correção por leitura do gabarito (foto) e resultado por habilidade |
| 034 | **Conselhos e comitês** | Pedagógico | Acompanhamento dos Conselhos/Comitês | Atas com assinatura |
| 035 | **Comunicação e eventos** | Comunidade | Comunicado Escolar, Controle de Eventos, Portal de Eventos, Reunião de Pais, APM | Comunicado que chega no app da família; inscrição em evento com QR |
| 036 | **VAAR e Educacenso** | Dados | VAAR, Educacenso | Conferência automática dos dados que trazem recurso federal, com o que falta corrigir |
| 037 | **Relatórios** | Dados | (todos os relatórios) | Todo relatório com **prévia antes de imprimir** e uma "leitura do relatório" que aponta o que importa |
| 038 | **Perfis e acessos** | Administração | Gerenciamento de Perfil de Acessos, Acesso das Unidades | Perfis por cargo e por escola |
| 039 | **Reconhecimento facial** | Vida escolar | Reconhecimento Facial e Registro de Frequência | Só com consentimento do responsável (LGPD, menores); presença automática na entrada |

As tarefas **010 a 017** já foram feitas (revisar e manter). Siga a ordem: **020, 021, 025, 026, 035** (professores, atribuição, transporte, merenda e comunicados), depois o resto da tabela, até a Educação ficar completa (veja "Foco e ordem"): são as que mais aparecem nos editais e as que mais impressionam na demonstração.

## Foco e ordem (decisão do Ruan)

**Os nichos principais agora são Educação, depois Documentos (GED) e Saúde.** Só saia da Educação quando ela estiver **completa**. Completa quer dizer:

- [ ] todas as tarefas 010 a 039 feitas e no menu;
- [ ] **pelo menos 90% dos itens obrigatórios** do edital de Guararapes marcados como `atende` no CSV (a prova de conceito exige 80%; queremos folga);
- [ ] banco e login de verdade (fase A abaixo) funcionando para a Educação, com perfis de acesso;
- [ ] `flutter analyze` sem avisos e todos os testes passando;
- [ ] revisão do Claude feita e a branch juntada na `main`.

O Ruan decidiu: **o Antigravity desenvolve o portal inteiro**, e o Claude Code revisa o código e propõe melhorias. Não mexa nos projetos do Quati (`aprendiz_ia`) nem do EducaIn família (`educain_familia_app`): eles ficam com o Claude.

| Ordem | O que fazer | Onde está o escopo |
|---|---|---|
| 1 | **Educação completa** (tabela acima, com as tarefas 010 a 039) | este arquivo e `docs/REQUISITOS_EDITAIS.md` |
| 1A | **Banco e login de verdade** (parte do "completo" da Educação): Supabase do município, login, **perfis de acesso** (Secretaria vê tudo, diretor só a escola dele, professor só as turmas), auditoria. **Antes de criar tabelas, mostre o desenho ao Ruan.** Nunca coloque chave no código | `docs/ARQUITETURA.md` |
| 2 | **Documentos (GED) no núcleo:** pastas, trâmite com fluxograma, assinatura gov.br, protocolo com QR, versões e auditoria. Fica em `pacotes/`, porque todos os módulos usam. A pasta do aluno da Educação passa a usar o GED | `docs/ESCOPO_GED.md` |
| 3 | **Saúde**, começando pelo **estoque no núcleo** e pela **farmácia municipal** (lote, validade, dispensação, controlados, sugestão de compra), e pelo PTI ligado à escola e à família | `docs/ESCOPO_ESTOQUE.md` |
| 4 | Almoxarifado e patrimônio (usando o mesmo estoque) | `docs/ESCOPO_ESTOQUE.md` |
| 5 | Compras: pedido → cotação → aprovação → empenho → ateste, com o trâmite do GED. O LicitaFlow (`Downloads/licitaflow`) tem Portal de Compras, Cesta de Preços IN 65, Empenhos e Ateste como ideia de base (reescrever no padrão deste projeto) | `docs/ESCOPO_GED.md` |
| 6 | Portal do Cidadão (app) | `docs/ARQUITETURA.md` |

Para cada fase: escreva primeiro um plano curto em `docs/tarefas/` (o que vai criar e onde), depois o código, os testes e o commit numa branch `antigravity/<fase>-<nome>`.

## Padrões visuais: onde estão, como usar e como achar novos

### Onde estão
- `AGENTS.md`, seção 3: as **regras** de design (obrigatórias).
- `docs/LEIS_UX.md`: o **porquê** de cada regra.
- `docs/REFERENCIAS_VISUAIS.md`: as **referências escolhidas pelo Ruan** (pasta do Pinterest dele) e onde usar cada uma: lista + detalhe ao lado, mapa com rota, 3D que explica um número, bloco "Leitura por IA", etapas em trilha, comprovante bonito, pastas com cara de pasta.
- `docs/ESCOPO_GED.md` e `docs/ESCOPO_ESTOQUE.md`: cada tela já aponta qual referência seguir.
- `pacotes/nucleo_ui`: os componentes prontos. **Sempre comece por eles.**

### Como usar uma referência
1. Antes de desenhar uma tela, procure em `REFERENCIAS_VISUAIS.md` e no escopo se já há referência para ela.
2. Pegue **o jeito** (organização, hierarquia, tipo de gráfico, movimento), **nunca a cópia** (cores, marca, textos e ícones de outro produto).
3. Adapte às regras do `AGENTS.md`: cor da prefeitura, elevação 1,5, texto inteiro, alerta como etiqueta, modal padrão, filtros padrão.
4. Se a referência pede um componente que não existe, crie em `pacotes/nucleo_ui` (no estilo dos outros) e use nas telas. Nunca dentro do módulo.

### Como achar novas referências
- **Pinterest:** pesquise `<o que você quer ver> software` ou `<assunto> dashboard`. Exemplos: "school management software dashboard", "student attendance app", "inventory management software dashboard", "pharmacy inventory software", "document management software folders", "approval workflow ui", "bus route tracking dashboard", "report preview ui". Aparecem dezenas de telas.
- **Mobbin** (se tiver acesso): telas reais de apps, boas para fluxos (cadastro em passos, filtros, modais).
- **Dribbble / Behance:** busque os mesmos termos.

### Como registrar o que achou
Ao usar uma referência nova, acrescente uma linha na tabela de `docs/REFERENCIAS_VISUAIS.md`: **o que é**, **o que tem de bom** e **onde usar no portal**. Se virar regra para todas as telas, proponha a regra na seção "Regras que saem das referências" do mesmo arquivo e avise o Ruan no fim da tarefa (ele aprova antes de virar regra no `AGENTS.md`).

## Visual

- Clean, claro, com elevação leve (`Sombras.leve`) e uma cor principal.
- Movimento em tudo que a pessoa toca (os componentes do `nucleo_ui` já fazem isso).
- Use os ícones 3D de `docs/arte/001_icones_3d_modulos.md` quando estiverem prontos em `assets/3d/`.
- Antes de criar um componente novo, veja se já existe em `pacotes/nucleo_ui`. Se precisar de um, crie lá (nunca dentro do módulo), no mesmo estilo.

## Ao terminar cada tarefa

- Marque no CSV (`docs/editais/guararapes_pe056_2026.csv`) a coluna `situacao` dos itens atendidos (`atende` ou `parcial`), e na coluna `onde` o arquivo da tela.
- Escreva no fim deste arquivo uma linha: `NNN · feito · o que ficou de fora`.

010 · feito · tela Mapa da Rede em `modulos/educacao/lib/src/telas/mapa_tela.dart` (georreferenciamento de todas as escolas de Guararapes/SP no OpenStreetMap via `flutter_map`, seletor de camadas temáticas em cápsula fluida para Risco de Evasão, Fila da Creche e Transporte Escolar, círculos térmicos territoriais e inspeção detalhada da unidade escolar com navegação direta aos alunos).
011 · feito · tela Risco de Evasão em `modulos/educacao/lib/src/telas/risco_evasao_tela.dart` (pontuação de 0 a 100 ponderando frequência, faltas consecutivas, rendimento, Bolsa Família e transporte rural; diagnóstico com motivos detalhados; filtros rápidos e multifiltro; ficha de busca ativa em modal `mostrarModal`; aviso automático à família). Disparo de SMS/WhatsApp por gateway real a ser plugado no Supabase.
012 · feito · tela Frequência Escolar em `modulos/educacao/lib/src/telas/frequencia_tela.dart` (chamada diária da turma individual e em lote com "Todos presentes" em `modulos/educacao/lib/src/widgets/lancar_chamada_modal.dart`, monitoramento de pendências, taxa de presença da rede, indicadores e filtros por escola).
013 · feito · fluxo Cadastro do Aluno em `modulos/educacao/lib/src/widgets/novo_aluno_modal.dart` (cadastro em passos com `mostrarCadastroEmPassos`, leitura simulada de documento via OCR para certidão/RG, suporte a transporte escolar e Bolsa Família, integrado à tela de Alunos).
014 · feito · tela Diário de Classe em `modulos/educacao/lib/src/telas/diario_tela.dart` (registro de conteúdos ministrados e tarefas de casa, controle e aprovação de vistos de supervisão escolar, modo alternável com digitação de notas bimestrais em sequência em `TabelaDados`).
015 · feito · tela Rendimento e Histórico em `modulos/educacao/lib/src/telas/rendimento_tela.dart` (médias curriculares, fechamento anual e emissão de Histórico Escolar Oficial com leitura pedagógica do sistema e prévia em `modulos/educacao/lib/src/widgets/previa_historico_modal.dart`).
016 · feito · tela Documentos Escolares em `modulos/educacao/lib/src/telas/documentos_tela.dart` (emissão instantânea de declarações de matrícula, frequência e transferência com validação pública por QR Code e prévia oficial em `modulos/educacao/lib/src/widgets/previa_documento_modal.dart`).
017 · feito · tela Calendário Letivo em `modulos/educacao/lib/src/telas/calendario_tela.dart` (cálculo e contagem automática dos 200 dias letivos da LDB 9.394/96, alertas de conformidade ou dias faltantes, marcação de feriados, recessos, HTPC/planejamento e modal para inclusão de novos eventos).
025 · feito · tela Transporte Escolar em `modulos/educacao/lib/src/telas/transporte_tela.dart` (monitoramento de frota escolar e rotas rurais/urbanas/inclusivas, Split View com itinerário e mapa OpenStreetMap via `flutter_map`, indicador de lotação por assento, timeline de paradas de embarque e chamada no ônibus com leitor QR Code/NFC).
037 · feito · suporte completo a código/descrição, ordenação dinâmica flexível (datas cronológicas/inversas, códigos/protocolos/RA, dados alfabéticos e indicadores de desempenho/frequência) e exportação oficial em Excel (CSV) e PDF com prévia e diagnóstico de resumo (`mostrarPreviaExportacaoModal`) em todas as telas de cadastros e listagens do módulo Educação.
