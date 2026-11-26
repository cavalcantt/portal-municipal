# Módulo Educação (EducaIn): escopo para redes pequenas

> Para cidades como Auriflama, General Salgado e Guararapes: de 5 a 20 unidades, uma Secretaria com poucas pessoas. O objetivo é o que a rede usa toda semana, sem telas que ninguém abre.

## Feito (versão 0.1)

| Tela | O que faz |
|---|---|
| **Painel da rede** | Alunos, frequência, média, fila da creche; alertas (Bolsa Família em risco, inclusão sem PEI); frequência por escola; resumo da inclusão |
| **Escolas** | Unidades por tipo, ocupação das vagas, frequência e média; turmas de cada escola |
| **Alunos** | Busca, filtros prontos (abaixo da frequência, Bolsa Família em risco, inclusão, transporte) e ficha do aluno |
| **Vagas e matrícula** | Fila da creche e pré-escola com prioridade legal; **matrícula automática** (idade no corte de 31/03, vaga livre, mesmo bairro primeiro) e confirmação |
| **Educação inclusiva** | Alunos com TEA, TDAH e deficiências; PEI da escola com evolução; PTI que veio da saúde |

## Próximas telas (nesta ordem)

1. **Frequência e busca ativa:** lançamentos por escola e turma, ficha de busca ativa (contato com a família, visita, Conselho Tutelar).
2. **Notas e rendimento:** médias por bimestre, escolas e turmas abaixo de 6,0, fechamento do ano.
3. **Professores e lotação:** quem dá aula em qual turma, substituições.
4. **Calendário letivo:** dias letivos (mínimo de 200), feriados, recessos.
5. **Transporte escolar:** rotas, veículos, alunos por rota (muito usado na zona rural).
6. **Comunicados:** recados para as famílias, que chegam no app da família.
7. **Relatórios, Educacenso e VAAR:** exportar para o Censo e acompanhar os indicadores que trazem recurso federal.
8. **Ligação com o app do professor e o app da família:** os lançamentos do professor alimentam o painel.

## Fica de fora do módulo (vira outro módulo ou fica para depois)

| Tela antiga (`educain_gestao`) | Para onde vai |
|---|---|
| Almoxarifado e patrimônio | Módulo Almoxarifado |
| Solicitações, processos e documentos | Módulo Protocolo e GED |
| Notícias e portal | App do Cidadão |
| Simulados, portfólio, seleção, títulos, remoção, ponto do servidor, HTPC, formação, eventos, supervisão, bibliotecas, APM e uniformes, espaços, serviços e qualidade | Depois, se alguma rede pedir |

## Fluxo da matrícula automática

```mermaid
flowchart LR
  A[Família pede vaga<br/>app ou Secretaria] --> B[Fila]
  B --> C{Matrícula automática}
  C -->|prioridade legal primeiro,<br/>depois data do pedido| D[Turma da idade<br/>com vaga livre]
  D -->|mesmo bairro| E[Vaga encontrada]
  D -->|sem vaga no bairro| F[Outro bairro]
  F --> E
  E --> G[Secretaria confirma]
  G --> H[Família recebe aviso no app]
```
