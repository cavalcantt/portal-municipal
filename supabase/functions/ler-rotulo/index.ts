// Lê a foto do rótulo de um produto e devolve os campos do cadastro.
// O app manda a foto; a pessoa só confere o que voltou.
//
// Segredo no Supabase (nunca no app):
//   supabase secrets set ANTHROPIC_API_KEY=...
// Publicar:
//   supabase functions deploy ler-rotulo
import Anthropic from "npm:@anthropic-ai/sdk";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

type Categoria = { codigo: string; nome: string; descricao?: string };
type Pedido = { imagem: string; tipo?: string; categorias?: Categoria[]; unidades?: string[] };

const schema = {
  type: "object",
  properties: {
    descricao: { type: "string", description: "Nome do produto como se cadastra: o que é, sabor/variação e medida. Ex.: Bolacha maisena 200g" },
    marca: { type: ["string", "null"] },
    conteudo: { type: ["string", "null"], description: "Peso ou volume escrito no rótulo, ex.: 200g, 1L" },
    unidade: { type: "string", description: "Unidade de controle no estoque, uma das unidades enviadas" },
    gtin: { type: ["string", "null"], description: "Código de barras (EAN/GTIN) se aparecer legível na foto, só dígitos" },
    lote: { type: ["string", "null"] },
    validade: { type: ["string", "null"], description: "Data de validade em AAAA-MM-DD, se aparecer" },
    categoria: { type: ["string", "null"], description: "Código da categoria mais adequada entre as enviadas" },
    controlaValidade: { type: "boolean", description: "true se o produto vence (alimento, químico, remédio)" },
    confianca: { type: "string", enum: ["alta", "media", "baixa"] },
    observacao: { type: ["string", "null"], description: "O que não deu para ler ou precisa de conferência" },
  },
  required: ["descricao", "marca", "conteudo", "unidade", "gtin", "lote", "validade", "categoria", "controlaValidade", "confianca", "observacao"],
  additionalProperties: false,
};

const client = new Anthropic(); // lê ANTHROPIC_API_KEY do ambiente

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return resposta({ erro: "Use POST" }, 405);

  let pedido: Pedido;
  try {
    pedido = await req.json();
  } catch {
    return resposta({ erro: "Corpo inválido" }, 400);
  }
  if (!pedido.imagem || pedido.imagem.length < 100) return resposta({ erro: "Envie a foto em base64" }, 400);
  const tipo = (pedido.tipo ?? "image/jpeg") as "image/jpeg" | "image/png" | "image/webp";
  const categorias = (pedido.categorias ?? []).map((c) => `${c.codigo}: ${c.nome}${c.descricao ? ` (${c.descricao})` : ""}`).join("\n");
  const unidades = (pedido.unidades ?? ["un", "cx", "pct", "kg", "L"]).join(", ");

  try {
    const msg = await client.beta.messages.create({
      model: "claude-opus-5-5",
      max_tokens: 2000,
      betas: ["server-side-fallback-2026-07-01"],
      fallbacks: "default",
      output_config: { effort: "low", format: { type: "json_schema", schema } },
      system:
        "Você lê rótulos de produtos para o cadastro de um sistema de estoque brasileiro. " +
        "Escreva a descrição em português, curta e padronizada (o que é, variação, medida), sem slogans. " +
        "Só preencha o que está legível na foto; o que não der para ler fica null e vai para a observação. " +
        "Escolha a categoria só entre as enviadas, pelo código.",
      messages: [
        {
          role: "user",
          content: [
            { type: "image", source: { type: "base64", media_type: tipo, data: pedido.imagem } },
            { type: "text", text: `Categorias do estoque:\n${categorias || "(nenhuma)"}\n\nUnidades aceitas: ${unidades}\n\nLeia o rótulo e devolva os campos.` },
          ],
        },
      ],
    });

    if (msg.stop_reason === "refusal") return resposta({ erro: "A imagem não pôde ser lida. Tire outra foto, só do rótulo." }, 422);
    if (msg.stop_reason === "max_tokens") return resposta({ erro: "Leitura incompleta. Tente de novo." }, 502);
    const texto = msg.content.find((b) => b.type === "text");
    if (!texto || texto.type !== "text") return resposta({ erro: "Sem resposta da leitura" }, 502);
    return resposta(JSON.parse(texto.text), 200);
  } catch (e) {
    if (e instanceof Anthropic.RateLimitError) return resposta({ erro: "Muitas leituras ao mesmo tempo. Tente em alguns segundos." }, 429);
    if (e instanceof Anthropic.BadRequestError) return resposta({ erro: "Foto não aceita (formato ou tamanho)." }, 400);
    if (e instanceof Anthropic.APIError) return resposta({ erro: `Serviço de leitura indisponível (${e.status})` }, 502);
    if (e instanceof SyntaxError) return resposta({ erro: "Resposta da leitura veio quebrada. Tente de novo." }, 502);
    throw e;
  }
});

function resposta(corpo: unknown, status: number) {
  return new Response(JSON.stringify(corpo), { status, headers: { ...cors, "Content-Type": "application/json" } });
}
