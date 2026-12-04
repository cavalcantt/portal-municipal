# 050 · Análise de Integração Entre Aplicativos (Portal Municipal · App do Professor · EducaIn Família · Quati Clínico)

> Documento técnico para revisão e aprovação do Ruan antes de qualquer criação ou alteração de tabelas no Supabase.

---

## 1. Inventário Cruzado dos 3 Aplicativos + Quati Clínico

| Camada / App | Repositório | Paleta Principal | Público-Alvo | Dados de Inclusão / PEI / PTI atuais |
|---|---|---|---|---|
| **Portal Municipal** | `portal_municipal` | Esmeralda `#1E7F5C` (`#E6F4EE`) + Roxo Inclusão `#7C5CE0` | Prefeito, Secretário(a) de Educação, Diretor(a), Professor Regular, Professor AEE, Profissional de Apoio, Nutricionista | `Aluno`, `AlunoInclusao`, `PeiAluno`, `PlanoClinicoRecebido`, `RegistroDiarioAee`, `AtividadeAdaptadaRede`, `PlanoAula` |
| **App do Professor** | `educain_professor` | Padronizado para Esmeralda `#1E7F5C` (`#E6F4EE`) + Roxo Inclusão `#7C5CE0` | Professor Regular, Professor AEE, Profissional de Apoio | `AlunoInclusao`, `MetaPei`, `PlanoClinicoRecebido` (Quati Gestão / Cinic / UBS), `AtividadeAdaptada` |
| **EducaIn Família (Quati da escola)** | `educain_familia_app` | Azul Calmo Quati `#4F5BD5` (`#E9EBFE`, preservado pela identidade visual infantil/familiar) | Pais e responsáveis legais | `Filho`, `MetaPei`, `PlanoClinicoFamilia`, `AtividadeCasaEscola`, toggle LGPD `compartilharClinicaProvider` / `autorizarPtiParaEscolaProvider` |
| **Quati Clínico (Quati Gestão / Cinic / UBS)** | Origem externa integrada via contrato/API | Roxo Clínico / Saúde | Psicólogos, fonoaudiólogos, terapeutas ocupacionais, neuropediatras | PTI (Plano Terapêutico Individual), CID/condição clínica (restrito à clínica e equipe AEE autorizada), metas terapêuticas e evolução |

---

## 2. Mapeamento de Campos Canônicos (Contrato Compartilhado)

| Conceito | Portal Municipal | App do Professor | EducaIn Família | Quati Clínico / Supabase |
|---|---|---|---|---|
| **Município** | `municipio_id` (`auriflama-sp`) | `municipalityId` | `MunicipioConfig.id` (`auriflama`) | `municipios.id` |
| **Estudante** | `Aluno.id` / `Aluno.codigo` (RA) | `Student.id` / `ra` | `Filho.id` / `codigo` | `alunos.id` + `alunos.ra_sed` |
| **Condição / Diagnóstico** | `AlunoInclusao.condicao` (oculto ao prof. regular) | `CondicaoInclusao` (oculto ao prof. regular) | Visível somente à família | `planos_clinicos_pti.condicao` (**acesso restrito por RLS**) |
| **PTI Clínico** | `PlanoClinicoRecebido` (`origem`, `metas`, `autorizacaoFamilia`, `usadoNoPei`) | `PlanoClinicoRecebido` | `PlanoClinicoFamilia` (com toggle LGPD) | `planos_clinicos_pti` |
| **Consentimento LGPD** | `StatusAutorizacaoFamilia` (`autorizadoPelaFamilia`, `aguardandoAutorizacao`, `recusado`) | Badge LGPD em `planos_clinicos.dart` | `autorizarPtiParaEscolaProvider` | `consentimentos_lgpd` |
| **PEI Escolar** | `PeiAluno` + `MetaPei` + aprovação direção/coordenação | `MetaPei` (AEE / Apoio) | `MetaPei` (leitura amigável para pais) | `planos_pei` + `metas_pei` |
| **Diário AEE** | `RegistroDiarioAee` (`nivelApoio`, `observacao`, `retornoParaClinica`) | Registro AEE/Apoio em `inclusao.dart` | Resumo positivo / atividades para casa | `registros_diario_aee` |
| **Atividades Adaptadas** | `AtividadeAdaptadaRede` (`/educacao/atividades`) | Envio de atividade adaptada à família | `AtividadeCasaEscola` (`"Marcar como feita"`) | `atividades_adaptadas` |
| **Plano de Aula** | `PlanoAula` (`/educacao/planos-aula`, BNCC + adaptação PEI) | Aulas / Turmas em `hoje.dart` | — | `planos_aula` |

---

## 3. Regras de Sigilo e Isolamento (RBAC + LGPD)

1. **Professor Regular (`professor` / `professor_regular`)**:
   - Enxerga apenas suas turmas atribuídas e os alunos regulares delas.
   - Para alunos com acompanhamento inclusivo, visualiza **apenas o selo discreto `"Acompanhado pelo AEE · Prof.ª Luciana Ferreira"`** e orientações pedagógicas gerais.
   - **Nunca** visualiza CID, diagnóstico, laudo clínico, PTI ou metas terapêuticas.
2. **Professor AEE (`professorAee` / `professor_aee`) e Profissional de Apoio (`profissionalApoio` / `profissional_apoio`)**:
   - Acessam exclusivamente Educação Inclusiva, PEI/PTI (quando autorizado pela família via LGPD), Diário AEE, Biblioteca de Atividades Adaptadas e Comunicação.
   - Não acessam notas gerais de turmas regulares nem fila/matrícula administrativa.
3. **Trava LGPD do PTI**:
   - Nenhum PTI vindo do Quati Gestão, Cinic ou UBS pode alimentar o PEI escolar (`"Usar no PEI"`) enquanto `StatusAutorizacaoFamilia != autorizadoPelaFamilia`.
   - O responsável legal controla a autorização e o cancelamento diretamente no app **EducaIn Família**.

---

## 4. Schema Supabase / Postgres Proposto (Aguardando Aprovação do Ruan)

```sql
-- 1. Vínculo de perfis e escopo por município/escola/turma
create table if not exists perfis_usuarios (
  id uuid primary key references auth.users(id) on delete cascade,
  municipio_id text not null,
  cargo text not null check (cargo in (
    'prefeito', 'secretario_escolar', 'diretor',
    'professor', 'professor_aee', 'profissional_apoio',
    'nutricionista', 'clinico', 'responsavel'
  )),
  escola_id uuid,
  turma_ids uuid[] default '{}',
  criado_em timestamptz not null default now()
);

-- 2. Consentimento LGPD explícito da família (PTI Clínico -> Escola)
create table if not exists consentimentos_lgpd (
  id uuid primary key default gen_random_uuid(),
  municipio_id text not null,
  aluno_id uuid not null,
  responsavel_id uuid not null,
  tipo text not null check (tipo in ('pti_clinico_para_pei', 'reconhecimento_facial', 'retorno_aee_clinica')),
  autorizado boolean not null default false,
  atualizado_em timestamptz not null default now(),
  unique (aluno_id, tipo)
);

-- 3. PTI vindo da clínica / UBS / Quati Gestão / Cinic
create table if not exists planos_clinicos_pti (
  id uuid primary key default gen_random_uuid(),
  municipio_id text not null,
  aluno_id uuid not null,
  origem text not null check (origem in ('quati_gestao', 'cinic', 'ubs', 'ocr_externo', 'manual')),
  profissional_clinico text not null,
  especialidade text not null,
  condicao_sigilosa text,
  metas jsonb not null default '[]',
  validade date not null,
  usado_no_pei boolean not null default false,
  criado_em timestamptz not null default now()
);

-- 4. PEI escolar + metas + aprovação
create table if not exists planos_pei (
  id uuid primary key default gen_random_uuid(),
  municipio_id text not null,
  aluno_id uuid not null,
  escola_id uuid not null,
  professor_aee_id uuid not null,
  aprovado_por uuid,
  aprovado_em timestamptz,
  status text not null default 'em_elaboracao' check (status in ('em_elaboracao', 'aguardando_aprovacao', 'aprovado')),
  metas jsonb not null default '[]',
  atualizado_em timestamptz not null default now()
);

-- 5. Diário AEE (com opção de retorno à clínica quando autorizado)
create table if not exists registros_diario_aee (
  id uuid primary key default gen_random_uuid(),
  municipio_id text not null,
  aluno_id uuid not null,
  autor_id uuid not null,
  data_registro date not null default current_date,
  nivel_apoio text not null check (nivel_apoio in ('independente', 'apoio_verbal', 'apoio_visual', 'apoio_fisico')),
  observacao text not null,
  enviar_para_clinica boolean not null default false,
  criado_em timestamptz not null default now()
);

-- 6. Biblioteca única de atividades adaptadas (Clínica <-> Escola <-> Família)
create table if not exists atividades_adaptadas (
  id uuid primary key default gen_random_uuid(),
  municipio_id text not null,
  aluno_id uuid,
  titulo text not null,
  categoria text not null,
  origem text not null check (origem in ('escola', 'aee', 'clinica')),
  adaptacoes_sensoriais text,
  concluida_em_casa boolean not null default false,
  concluida_em timestamptz,
  criado_em timestamptz not null default now()
);

-- 7. Planos de aula semanais (BNCC + adaptação PEI + visto supervisão)
create table if not exists planos_aula (
  id uuid primary key default gen_random_uuid(),
  municipio_id text not null,
  escola_id uuid not null,
  turma_id uuid not null,
  professor_id uuid not null,
  codigo_bncc text not null,
  titulo text not null,
  semana_referencia date not null,
  adaptacoes_pei text,
  status text not null default 'rascunho' check (status in ('rascunho', 'enviado', 'aprovado', 'ajustes')),
  revisado_por uuid,
  revisado_em timestamptz
);
```

### Políticas RLS Essenciais
- `planos_clinicos_pti`: leitura permitida somente se `cargo in ('secretario_escolar', 'diretor', 'professor_aee', 'profissional_apoio', 'clinico')` **E** existir `consentimentos_lgpd.autorizado = true` (ou ser o `responsavel_id` do aluno). **Bloqueado para `professor` (regular).**
- `planos_pei`, `registros_diario_aee`: leitura para `professor_aee`, `profissional_apoio`, `diretor`, `secretario_escolar`; `professor` regular não acessa.
- `atividades_adaptadas`: `responsavel` atualiza somente `concluida_em_casa` e `concluida_em` dos seus filhos.

---

## 5. Ordem Recomendada de Ligação ao Banco Real

1. **Fase A (Auth & Escopo)**: Criar `perfis_usuarios` e migrar login demo para Supabase Auth + Claims por `municipio_id`, `escola_id`, `cargo`.
2. **Fase B (LGPD & PTI)**: Publicar `consentimentos_lgpd` e `planos_clinicos_pti` com webhook/integração do Quati Gestão e Cinic.
3. **Fase C (PEI & Diário AEE)**: Conectar `planos_pei` e `registros_diario_aee` entre Portal Municipal e App do Professor.
4. **Fase D (Ponte Escola–Família)**: Conectar `atividades_adaptadas` em tempo real com o `educain_familia_app`.
5. **Fase E (Pedagógico)**: Conectar `planos_aula` ao Diário de Classe e Supervisão Escolar.
