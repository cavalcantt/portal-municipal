# O que as prefeituras pedem num sistema de gestão educacional

> Análise de 26/11/2026. Fontes: edital de **Guararapes** (PE 056/2026, 1.547 itens, extraídos em `editais/guararapes_pe056_2026.csv`) e os termos de referência de **Ferraz de Vasconcelos** (PE 24/2025, 191 páginas, estimativa de R$ 4,3 milhões), **Piratininga** (121 páginas, R$ 228 mil) e **Itapetininga** (92 páginas). O de Leme era de robótica educacional e ficou de fora.

## A regra que decide a licitação: a prova de conceito

- Depois da disputa de preço, **só a empresa em 1º lugar** apresenta o sistema funcionando, **no navegador**, para a comissão.
- Piratininga e Itapetininga exigem **no mínimo 80% dos itens classificatórios** atendidos na demonstração. Abaixo disso, a empresa é desclassificada e chamam a próxima.
- Conclusão: o sistema precisa **cobrir quase tudo do edital**, e não só o essencial. A diferença de vocês vai estar no **jeito**: mais bonito, mais simples, mais automático e mais tecnológico.

## Guararapes: 1.547 itens, 844 obrigatórios

| Assunto (do edital) | Itens | Obrigatórios |
|---|---:|---:|
| Diário de classe online | 120 | 89 |
| Agendamento de espaços físicos | 105 | 94 |
| Portfólio infantil | 99 | 80 |
| Avaliação de qualidade de serviços | 89 | 80 |
| Almoxarifado e patrimônio | 88 | 88 |
| Supervisão escolar | 69 | 54 |
| Central de vagas e lista de espera | 68 | 53 |
| Frequência dos servidores | 68 | 11 |
| Cadastro de aluno | 55 | 25 |
| VAAR | 50 | 43 |
| Atribuição de classes e turmas | 48 | 18 |
| Cadastro reserva de professores | 45 | 13 |
| Processo seletivo externo | 39 | 12 |
| Transporte escolar | 36 | 7 |
| Controle de eventos | 35 | 30 |
| Documentos escolares diversos | 35 | 0 |
| Alimentação escolar | 32 | 4 |
| *(e mais 41 assuntos)* | | |

O CSV tem a coluna `situacao` (atende / parcial / falta), herdada do sistema antigo. Ele é a **lista de conferência** da cobertura: cada tela nova marca os itens que atende.

## Os assuntos se repetem em todos os editais

Quantas vezes cada assunto aparece no texto (quanto maior, mais detalhado o pedido):

| Assunto | Ferraz | Piratininga | Itapetininga | Guararapes |
|---|---:|---:|---:|:---:|
| Cadastro e prontuário do aluno | 10 | 183 | 61 | ✔ |
| Avaliações e simulados | 87 | 122 | 42 | ✔ |
| Frequência e chamada | 29 | 99 | 77 | ✔ |
| Documentos (declaração, transferência) | 57 | 92 | 25 | ✔ |
| Notas, rendimento e boletim | 51 | 81 | 46 | ✔ |
| Educação especial, AEE e PEI | 62 | 45 | 23 | ✔ |
| Integração com a SED-SP | 48 | 44 | 14 | ✔ |
| **Mapa e georreferenciamento** | 35 | 26 | 21 | ✔ |
| Almoxarifado e estoque | 35 | 20 | 21 | ✔ |
| Lista de espera e central de vagas | 17 | 26 | 15 | ✔ |
| App para pais e responsáveis | 3 | 31 | 22 | ✔ |
| Calendário escolar | 1 | 28 | 21 | ✔ |
| Comunicação (SMS, WhatsApp, avisos) | 20 | 27 | 9 | ✔ |
| Frequência dos servidores | 0 | 27 | 17 | ✔ |
| Alimentação e merenda | 16 | 24 | 15 | ✔ |
| Lotação e atribuição de aulas | 0 | 19 | 19 | ✔ |
| Biblioteca | 13 | 18 | 18 | ✔ |
| Busca ativa e evasão | 1 | 17 | 8 | ✔ |
| Patrimônio | 3 | 15 | 14 | ✔ |
| Histórico escolar | 1 | 13 | 7 | ✔ |
| Transporte escolar | 1 | 12 | 11 | ✔ |
| **QR code e código de barras** | 2 | 12 | 8 | ✔ |
| Matrícula online e pré-matrícula | 34 | 5 | 4 | ✔ |
| **Reconhecimento facial e biometria** | 2 | 4 | 3 | ✔ |
| **Inteligência artificial** | 0 | 3 | 3 | — |
| **Assinatura digital** | 9 | 0 | 0 | — |
| LGPD | 5 | 19 | 5 | ✔ |
| Nuvem | 9 | 11 | 5 | ✔ |
| **OCR (leitura de documentos)** | 0 | 0 | 0 | — |

Leitura:
- **O núcleo é o mesmo em todos:** aluno, matrícula e vagas, frequência, notas, documentos, avaliações, inclusão, calendário, app da família, merenda, transporte, almoxarifado, biblioteca, professores e integração com a SED-SP.
- **Mapa, QR code e reconhecimento facial já aparecem nos editais.** Ter isso bem feito é exigência, não luxo.
- **OCR e IA quase ninguém pede ainda.** Aí está o espaço para sobressair na prova de conceito.

## A estratégia

1. **Cobrir o edital de Guararapes inteiro** (ele é o mais completo), agrupado em áreas para não virar um menu de 58 itens.
2. **Ser melhor no jeito:**
   - automatizar o que hoje é manual;
   - dar dicas na própria tela;
   - visualizar antes de imprimir;
   - deixar a IA ler os relatórios.
3. **Tecnologia gratuita sempre que der:**

| Tecnologia | Onde usar | Como (grátis) |
|---|---|---|
| **Mapa** | Alunos por bairro, escolas, vagas, rotas do transporte, evasão por região, zeladoria | `flutter_map` + OpenStreetMap; endereço → coordenada pelo IBGE/ViaCEP + Nominatim com cache |
| **QR code** | Carteirinha do aluno, retirada segura, patrimônio (etiqueta), entrada em eventos, validar documentos emitidos | `qr_flutter` (gerar) e `mobile_scanner` (ler) |
| **NFC** | Patrimônio (etiqueta NFC no bem), presença no transporte (cartão do aluno) | `nfc_manager`, só no celular |
| **OCR** | Ler RG, certidão e comprovante de endereço na matrícula e preencher o cadastro sozinho | Google ML Kit no celular (no aparelho, sem custo); Tesseract no navegador |
| **Reconhecimento facial** | Frequência na entrada da escola (o edital pede) | ML Kit Face Detection no aparelho + comparação no servidor; com consentimento (LGPD, menores) |
| **IA** | Ler relatórios e apontar o que importa, prever evasão, sugerir vagas e rotas | Regras próprias primeiro (grátis); modelo de IA depois, por uso |
| **Assinatura digital** | Histórico, declarações e atas | Assinatura gov.br (grátis para o cidadão) e ICP-Brasil para servidores |

## As áreas do módulo Educação (menu)

| Área | O que entra (assuntos do edital) |
|---|---|
| **Painel** | Indicadores, mapa da rede, alertas e risco de evasão |
| **Matrícula e vagas** | Central de vagas, lista de espera, geolocalização, cadastro de endereços, matrícula online, coleta de turma |
| **Vida escolar** | Cadastro do aluno com OCR, calendário, diário de classe, frequência e busca ativa, rendimento, histórico, documentos e certificados |
| **Educação infantil** | Portfólio infantil |
| **Inclusão** | Alunos com necessidades especiais, PEI, currículo adaptado, AEE e ligação com a saúde |
| **Pessoas** | Perfil do professor, lotação, atribuição de aulas, frequência dos servidores, remoção, cadastro reserva, processo seletivo, acúmulo de cargo, substituição, formação continuada |
| **Apoio ao aluno** | Transporte (rotas no mapa), alimentação, uniformes, material escolar, biblioteca |
| **Unidades** | Almoxarifado, patrimônio (QR e NFC), manutenção predial, espaços físicos, telefonia, suporte de TI, infraestrutura, qualidade dos serviços |
| **Pedagógico** | Supervisão escolar, supervisão do diário, planejamento, avaliações e simulados, conselhos e comitês |
| **Comunidade** | Comunicados, eventos, reunião de pais, APM, app da família |
| **Dados** | VAAR, Educacenso, integração SED-SP, relatórios com prévia e leitura por IA |
| **Administração** | Perfis de acesso, acesso das unidades, protocolo e atestados, gestão de documentos |
