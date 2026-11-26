# Arquitetura da plataforma municipal

> Documento vivo. Atualizado em 26/11/2026.

## A ideia

Um software só, com um **núcleo** comum e **módulos** que a prefeitura contrata. O que não foi contratado aparece no menu com cadeado (vitrine). Cada cidade tem a sua configuração (nome, cor, módulos) e, quando entrar o banco, o seu próprio Supabase.

```mermaid
flowchart TB
  subgraph Apps
    P[Portal da Prefeitura<br/>web e tablet]
    C[App do Cidadão<br/>por cidade]
    F[Portal do Fornecedor<br/>LicitaFlow]
  end
  subgraph Modulos[Módulos]
    E[Educação<br/>EducaIn]
    S[Saúde]
    A[Assistência Social]
    CO[Compras]
    AL[Almoxarifado]
    PR[Protocolo e GED]
  end
  subgraph Nucleo[Núcleo]
    N[nucleo<br/>município, usuário, permissões]
    UI[nucleo_ui<br/>design system e ajuda]
  end
  P --> E & S & A & CO & AL & PR
  C --> E & S
  E & S & A & CO & AL & PR --> N & UI
```

## Como um módulo entra no portal

1. O módulo exporta uma `DefinicaoModulo` (painel + grupos de telas). Ex.: `moduloEducacao`.
2. O app põe a definição no `catalogo.dart`.
3. O menu e as rotas saem sozinhos, só para os módulos que o município contratou (`Municipio.modulosContratados`) e que o cargo da pessoa pode abrir (`Usuario.modulos`).

```mermaid
sequenceDiagram
  participant App as portal_prefeitura
  participant Cat as catalogo.dart
  participant Mun as Municipio
  participant Usu as Usuario
  App->>Cat: quais módulos existem?
  App->>Mun: quais foram contratados?
  App->>Usu: quais a pessoa pode abrir?
  App-->>App: monta menu e rotas
```

## Cidades

`apps/portal_prefeitura/lib/municipios.dart`. O build escolhe a cidade:

```bash
flutter run -d chrome --dart-define=MUNICIPIO=auriflama
```

## Tecnologia

| Parte | Tecnologia | Por quê |
|---|---|---|
| Portal da Prefeitura, apps de celular, app do cidadão | Flutter | Um código para web e celular; o time já domina |
| Página pública de transparência (LAI) | HTML simples | Lei exige acessibilidade e busca na web |
| Banco e regras | Supabase (Postgres) com RLS | As regras ficam no banco e valem para todos os apps |
| Estado e rotas | Riverpod 3 e go_router | Igual aos outros apps (Quati, EducaIn) |

## Mapa do código

```bash
bash ferramentas/mapa_codigo.sh   # gera graphify-out/graph.html (abre no navegador)
```
