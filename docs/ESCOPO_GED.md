# Módulo Protocolo e Documentos (GED): escopo

> Ainda não começou. Ideia registrada em 26/11/2026, a partir das referências de pastas e controle de documentos (`REFERENCIAS_VISUAIS.md`).

## O que é

Um gerenciador de arquivos da prefeitura com **pastas de verdade**, **trâmite de documentos** (quem recebeu, quem assinou, quem devolveu) e **assinatura digital**. Ele é peça do **núcleo**: Educação, Saúde, Compras e os outros módulos usam o mesmo GED, em vez de cada um ter o seu.

## Telas

| Tela | O que tem |
|---|---|
| **Arquivos** | Árvore de pastas à esquerda (secretaria → setor → assunto), pastas grandes com quantidade e tamanho, lista de arquivos com quem enviou, data e status. Filtros: busca (Ctrl K), período, tipo, responsável e situação. Arrastar e soltar para enviar |
| **Documento** | Prévia do arquivo, dados (número do protocolo, assunto, interessado), **linha do tempo do trâmite**, assinaturas, anexos e versões |
| **Trâmite** | O fluxograma do caminho do documento, com quem está com ele agora e há quantos dias |
| **Minha caixa** | O que está comigo para assinar, analisar ou despachar, com prazo e alerta de atraso |
| **Modelos de fluxo** | A prefeitura desenha o caminho padrão de cada tipo de documento (ex.: compra até R$ 50 mil passa por solicitante → secretário → compras → jurídico → prefeito) |

## O fluxo de assinatura e trâmite

```mermaid
flowchart LR
  A[Solicitante<br/>cria e anexa] --> B[Chefe do setor<br/>analisa]
  B -->|aprova| C[Secretário<br/>assina]
  B -->|devolve com motivo| A
  C -->|assina| D[Jurídico<br/>parecer]
  D -->|ok| E[Prefeito<br/>assina]
  D -->|ajustar| A
  E --> F[Arquivado<br/>pasta do setor]
```

Na tela, cada etapa é um cartão com:
- a pessoa e o cargo;
- a situação (aguardando, aprovado, devolvido, assinado);
- a data;
- o tempo que ficou com ela.

A etapa atual pulsa. Se a pessoa devolve, aparece a seta de volta com o motivo.

## Regras de negócio

1. Todo documento tem **número de protocolo** único por ano (`2026/000123`) e **QR code** que valida a autenticidade numa página pública.
2. **Ninguém pula etapa:** só quem está na etapa atual pode agir. O secretário não assina antes do chefe analisar.
3. **Devolver exige motivo.** O motivo fica na linha do tempo e volta para quem precisa corrigir.
4. **Prazo por etapa** (ex.: 3 dias úteis). Passou, o documento ganha o alerta "Atrasado" e quem está com ele é avisado.
5. **Assinatura digital:** gov.br (gratuita) para quem tem conta, ou certificado ICP-Brasil. A assinatura é registrada com data, hora e o código do documento.
6. **Versões:** cada alteração gera uma nova versão. Depois de assinado, o arquivo fica **travado** (só um novo documento substitui).
7. **Auditoria:** toda visualização, download, assinatura e devolução fica registrada (quem, quando, de onde). Ninguém apaga.
8. **Sigilo:** documento com dado pessoal sensível (saúde, criança) só é visto por quem está no trâmite (LGPD).
9. **OCR:** todo PDF ou foto enviado passa pela leitura de texto, para a busca achar o que está escrito dentro dele.
10. **Arquivamento:** no fim do fluxo, o documento vai sozinho para a pasta certa do setor, com o prazo de guarda da tabela de temporalidade.

## Onde mais reaproveitar

| Módulo | Uso do mesmo fluxo |
|---|---|
| **Compras e Licitações** | Pedido de compra → cotação → aprovação → empenho → ateste da nota. Cada etapa é uma assinatura, com os anexos (cotações, notas) na mesma pasta |
| **Educação** | Transferência de aluno, histórico escolar, atas de conselho, laudos da inclusão (pasta do aluno) |
| **Saúde** | Encaminhamentos e PTI, com sigilo |
| **Pessoas (RH)** | Atestados, férias, processos de remoção e seleção |
| **Portal do Cidadão** | O pedido do cidadão vira um protocolo, e ele acompanha o trâmite pelo celular |
