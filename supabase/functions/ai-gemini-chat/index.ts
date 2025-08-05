
import "https://deno.land/x/xhr@0.1.0/mod.ts";
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.45.0';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

interface ChatRequest {
  message: string;
  context?: string;
  userId?: string;
}

interface GeminiResponse {
  candidates: Array<{
    content: {
      parts: Array<{
        text: string;
      }>;
    };
  }>;
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response(null, { headers: corsHeaders });
  }

  try {
    const { message, context = "pricing", userId }: ChatRequest = await req.json();
    const geminiApiKey = Deno.env.get('GEMINI_API_KEY');

    if (!geminiApiKey) {
      throw new Error('GEMINI_API_KEY não configurada');
    }

    // Criar contexto específico para precificação
    const systemPrompt = `Você é um especialista em precificação de produtos brasileiro. 
    Suas respostas devem ser práticas, diretas e focadas em ajudar pequenos e médios empresários.
    Sempre considere:
    - Margem de lucro adequada
    - Impostos brasileiros
    - Custos operacionais
    - Concorrência no mercado
    - Sazonalidade
    
    Responda de forma clara e objetiva, com exemplos práticos quando possível.`;

    const prompt = `${systemPrompt}\n\nPergunta do usuário: ${message}`;

    // Chamada para Google Gemini API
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
            temperature: 0.7,
            topP: 0.8,
            topK: 40,
            maxOutputTokens: 1024,
          },
          safetySettings: [
            {
              category: "HARM_CATEGORY_HARASSMENT",
              threshold: "BLOCK_MEDIUM_AND_ABOVE"
            },
            {
              category: "HARM_CATEGORY_HATE_SPEECH", 
              threshold: "BLOCK_MEDIUM_AND_ABOVE"
            }
          ]
        }),
      }
    );

    if (!response.ok) {
      const errorData = await response.text();
      console.error('Gemini API Error:', errorData);
      throw new Error(`Gemini API error: ${response.status}`);
    }

    const data: GeminiResponse = await response.json();
    
    if (!data.candidates || !data.candidates[0]?.content?.parts?.[0]?.text) {
      throw new Error('Resposta inválida da API Gemini');
    }

    const generatedText = data.candidates[0].content.parts[0].text;

    // Salvar interação no cache/histórico se necessário
    if (userId) {
      const supabase = createClient(
        Deno.env.get('SUPABASE_URL') ?? '',
        Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
      );

      // Cache da resposta para evitar chamadas repetidas
      await supabase.from('ai_cache').upsert({
        user_id: userId,
        prompt_hash: await hashString(message),
        response: generatedText,
        model: 'gemini-1.5-flash',
        created_at: new Date().toISOString()
      }).select();
    }

    return new Response(
      JSON.stringify({ 
        response: generatedText,
        model: 'gemini-1.5-flash',
        cached: false
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    );

  } catch (error) {
    console.error('Error in ai-gemini-chat function:', error);
    
    // Fallback para resposta padrão em caso de erro
    const fallbackResponse = `Desculpe, não consegui processar sua pergunta no momento. 
    
    Para precificação de produtos, considere:
    • Custo do produto + margem de lucro desejada
    • Impostos aplicáveis (ICMS, PIS, COFINS)
    • Custos operacionais (frete, taxas de cartão)
    • Análise da concorrência
    
    Tente novamente em alguns instantes.`;

    return new Response(
      JSON.stringify({ 
        response: fallbackResponse,
        model: 'fallback',
        error: true
      }),
      {
        status: 200, // Não retornar erro para não quebrar o frontend
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    );
  }
});

// Função utilitária para hash simples
async function hashString(str: string): Promise<string> {
  const encoder = new TextEncoder();
  const data = encoder.encode(str);
  const hashBuffer = await crypto.subtle.digest('SHA-256', data);
  const hashArray = Array.from(new Uint8Array(hashBuffer));
  return hashArray.map(b => b.toString(16).padStart(2, '0')).join('');
}
