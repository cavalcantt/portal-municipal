import 'package:flutter/material.dart';

import 'modelos.dart';
import 'rede.dart';

/// Tipos de documentos escolares emitidos pela secretaria.
enum TipoDocumentoEscolar {
  declaracaoMatricula('Declaração de Matrícula', 'Comprova que o aluno está regularmente matriculado e frequente'),
  declaracaoTransferencia('Declaração de Transferência', 'Documento provisório com prazo de 30 dias para entrega do histórico'),
  declaracaoFrequencia('Declaração de Frequência', 'Comprova frequência para programas sociais (Bolsa Família, Passe Livre)'),
  atestadoConclusao('Atestado de Conclusão', 'Comprova conclusão de etapa de ensino fundamental ou infantil');

  const TipoDocumentoEscolar(this.titulo, this.descricao);
  final String titulo;
  final String descricao;
}

/// Documento escolar oficial emitido digitalmente com autenticação.
@immutable
class DocumentoEscolar {
  const DocumentoEscolar({
    required this.id,
    required this.aluno,
    required this.escola,
    required this.tipo,
    required this.emitidoEm,
    required this.codigoAutenticidade,
    required this.finalidade,
  });

  final String id;
  final Aluno aluno;
  final Escola escola;
  final TipoDocumentoEscolar tipo;
  final DateTime emitidoEm;
  final String codigoAutenticidade;
  final String finalidade;

  String get urlValidacao => 'https://guararapes.sp.gov.br/autenticar?codigo=$codigoAutenticidade';
}

/// Gera um documento escolar com hash único de validação.
DocumentoEscolar gerarDocumentoEscolar({
  required Aluno aluno,
  required RedeEducacao rede,
  required TipoDocumentoEscolar tipo,
  String? finalidade,
}) {
  final escola = rede.escola(aluno.escolaId);
  final hash = 'DOC-${rede.hoje.year}-${aluno.id.toUpperCase()}-${tipo.index}${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
  return DocumentoEscolar(
    id: 'doc-${DateTime.now().millisecondsSinceEpoch}',
    aluno: aluno,
    escola: escola,
    tipo: tipo,
    emitidoEm: rede.hoje,
    codigoAutenticidade: hash,
    finalidade: finalidade ?? 'Fins comprobatórios gerais e benefícios sociais',
  );
}
