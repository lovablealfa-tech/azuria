
import "https://deno.land/x/xhr@0.1.0/mod.ts";
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

interface PriceAnalysisRequest {
  productName: string;
  cost: number;
  currentPrice?: number;
  category: string;
  targetMargin?: number;
  competitors?: Array<{ name: string; price: number }>;
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response(null, { headers: corsHeaders });
  }

  try {
    const { 
      productName, 
      cost, 
      currentPrice, 
      category, 
      targetMargin = 30,
      competitors = []
    }: PriceAnalysisRequest = await req.json();

    const geminiApiKey = Deno.env.get('GEMINI_API_KEY');

    if (!geminiApiKey) {
      throw new Error('GEMINI_API_KEY não configurada');
    }

    // Análise de concorrentes
    const competitorInfo = competitors.length > 0 
      ? `Concorrentes encontrados: ${competitors.map(c => `${c.name}: R$ ${c.price}`).join(', ')}`
      : 'Nenhum concorrente informado';

    const prompt = `Analise a precificação do produto "${productName}" na categoria "${category}":

DADOS DO PRODUTO:
- Custo: R$ ${cost.toFixed(2)}
- Preço atual: ${currentPrice ? `R$ ${currentPrice.toFixed(2)}` : 'Não definido'}
- Margem alvo: ${targetMargin}%
- ${competitorInfo}

Por favor, forneça uma análise detalhada incluindo:
1. Preço sugerido baseado na margem alvo
2. Análise da competitividade 
3. Pontos de atenção sobre o mercado brasileiro
4. Sugestões de estratégia de preços
5. Riscos e oportunidades

Formato da resposta: JSON com as seguintes chaves:
- suggestedPrice (número)
- confidence (0-100)
- analysis (texto)
- recommendations (array de strings)
- riskLevel (low|medium|high)`;

    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent?key=${geminiApiKey}`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          contents: [{
            parts: [{ text: prompt }]
          }],
          generationConfig: {
            temperature: 0.3, // Menos criativo, mais factual
            topP: 0.8,
            topK: 40,
            maxOutputTokens: 1024,
          }
        }),
      }
    );

    if (!response.ok) {
      throw new Error(`Gemini API error: ${response.status}`);
    }

    const data = await response.json();
    const aiResponse = data.candidates[0].content.parts[0].text;

    // Calcular preço sugerido básico como fallback
    const basicSuggestedPrice = cost * (1 + targetMargin / 100);
    
    // Calcular confiança baseada nos dados disponíveis
    let confidence = 70;
    if (competitors.length > 0) confidence += 15;
    if (currentPrice) confidence += 10;
    if (category && category !== 'outros') confidence += 5;

    // Tentar extrair JSON da resposta da IA, com fallback
    let aiAnalysis;
    try {
      // Procurar por JSON na resposta
      const jsonMatch = aiResponse.match(/\{[\s\S]*\}/);
      if (jsonMatch) {
        aiAnalysis = JSON.parse(jsonMatch[0]);
      } else {
        throw new Error('No JSON found in AI response');
      }
    } catch (parseError) {
      // Fallback estruturado
      aiAnalysis = {
        suggestedPrice: basicSuggestedPrice,
        confidence: confidence,
        analysis: aiResponse,
        recommendations: [
          'Monitore regularmente os preços da concorrência',
          'Considere ajustes sazonais nos preços',
          'Avalie a elasticidade da demanda do produto'
        ],
        riskLevel: 'medium'
      };
    }

    // Garantir que o preço sugerido seja numérico
    if (typeof aiAnalysis.suggestedPrice !== 'number') {
      aiAnalysis.suggestedPrice = basicSuggestedPrice;
    }

    return new Response(
      JSON.stringify({
        ...aiAnalysis,
        model: 'gemini-1.5-flash',
        timestamp: new Date().toISOString()
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    );

  } catch (error) {
    console.error('Error in ai-price-analysis function:', error);
    
    // Fallback com análise básica
    const { cost, targetMargin = 30 } = await req.json();
    const fallbackPrice = cost * (1 + targetMargin / 100);
    
    return new Response(
      JSON.stringify({
        suggestedPrice: fallbackPrice,
        confidence: 60,
        analysis: `Análise básica: Com base no custo de R$ ${cost.toFixed(2)} e margem de ${targetMargin}%, o preço sugerido é R$ ${fallbackPrice.toFixed(2)}.`,
        recommendations: [
          'Pesquise preços da concorrência',
          'Considere custos operacionais adicionais',
          'Monitore a aceitação do mercado'
        ],
        riskLevel: 'medium',
        model: 'fallback',
        error: true
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    );
  }
});
