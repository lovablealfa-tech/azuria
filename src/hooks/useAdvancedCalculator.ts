
import { useState, useCallback } from "react";
import { useToast } from "@/hooks/use-toast";
import { marketplaces } from "@/data/marketplaces";

export interface TaxRegime {
  id: string;
  name: string;
  description: string;
  category: string;
  rates: {
    irpj: number;
    csll: number;
    pis: number;
    cofins: number;
    issqn?: number;
    icms?: number;
    icms_st?: number;
    ipi?: number;
    iss?: number;
    cpp?: number;
    inss?: number;
  };
  annexo?: string;
  faturamentoLimite?: number;
  applicableActivities?: string[];
}

export const taxRegimes: TaxRegime[] = [
  {
    id: "simples_comercio",
    name: "Simples Nacional - Comércio",
    description: "Anexo I - Comércio de produtos e mercadorias",
    category: "simples",
    annexo: "I",
    faturamentoLimite: 4800000,
    rates: { irpj: 0, csll: 0, pis: 0, cofins: 0, icms: 4.0, cpp: 2.75 },
    applicableActivities: ["comércio", "revenda", "varejo"]
  },
  {
    id: "simples_industria",
    name: "Simples Nacional - Indústria",
    description: "Anexo II - Indústria e produtos industrializados",
    category: "simples",
    annexo: "II",
    faturamentoLimite: 4800000,
    rates: { irpj: 0, csll: 0, pis: 0, cofins: 0, icms: 4.5, ipi: 0.5, cpp: 2.75 },
    applicableActivities: ["indústria", "fabricação", "produção"]
  },
  {
    id: "simples_servicos",
    name: "Simples Nacional - Serviços",
    description: "Anexo III - Prestação de serviços",
    category: "simples", 
    annexo: "III",
    faturamentoLimite: 4800000,
    rates: { irpj: 0, csll: 0, pis: 0, cofins: 0, iss: 2.0, cpp: 12.0 },
    applicableActivities: ["serviços", "consultoria", "assistência"]
  },
  {
    id: "presumido_comercio",
    name: "Lucro Presumido - Comércio",
    description: "Regime presumido para atividades comerciais",
    category: "presumido",
    faturamentoLimite: 78000000,
    rates: { irpj: 15, csll: 9, pis: 1.65, cofins: 7.6, icms: 7.0, inss: 11.0 },
    applicableActivities: ["comércio", "revenda", "varejo"]
  },
  {
    id: "presumido_servicos", 
    name: "Lucro Presumido - Serviços",
    description: "Regime presumido para prestação de serviços",
    category: "presumido",
    faturamentoLimite: 78000000,
    rates: { irpj: 15, csll: 9, pis: 1.65, cofins: 7.6, iss: 2.0, inss: 11.0 },
    applicableActivities: ["serviços", "consultoria", "profissionais"]
  },
  {
    id: "real_geral",
    name: "Lucro Real - Geral",
    description: "Regime do lucro real para empresas de grande porte",
    category: "real",
    rates: { irpj: 15, csll: 9, pis: 1.65, cofins: 7.6, icms: 12.0, icms_st: 2.0, inss: 11.0 },
    applicableActivities: ["todos"]
  },
  {
    id: "real_financeiro",
    name: "Lucro Real - Financeiro",
    description: "Regime específico para instituições financeiras",
    category: "real",
    rates: { irpj: 25, csll: 20, pis: 1.65, cofins: 7.6, inss: 11.0 },
    applicableActivities: ["financeiro", "bancário", "seguros"]
  }
];

export interface AdvancedCalculationResult {
  sellingPrice: number;
  profit: number;
  profitMargin: number;
  breakdown: {
    cost: number;
    marketplaceFee: number;
    taxes: {
      total: number;
      details: Record<string, number>;
      effectiveRate: number;
    };
    shipping: number;
    otherCosts: number;
    netProfit: number;
  };
  taxRegimeAnalysis: {
    selectedRegime: TaxRegime;
    alternativeRegimes: Array<{
      regime: TaxRegime;
      savings: number;
      sellingPrice: number;
      recommendation: string;
    }>;
  };
  competitorAnalysis?: {
    averagePrice: number;
    pricePosition: 'below' | 'average' | 'above';
    competitiveAdvantage: number;
  };
}

export const useAdvancedCalculator = () => {
  const { toast } = useToast();
  const [isLoading, setIsLoading] = useState(false);
  const [result, setResult] = useState<AdvancedCalculationResult | null>(null);

  const calculateTaxes = (baseValue: number, regime: TaxRegime) => {
    const taxDetails: Record<string, number> = {};
    let totalTaxes = 0;
    
    Object.entries(regime.rates).forEach(([tax, rate]) => {
      if (rate > 0) {
        const taxAmount = (baseValue * rate) / 100;
        taxDetails[tax.toUpperCase()] = taxAmount;
        totalTaxes += taxAmount;
      }
    });
    
    return { taxDetails, totalTaxes };
  };

  const calculateAdvancedPrice = useCallback(async (params: {
    cost: number;
    targetMargin: number;
    marketplaceId: string;
    taxRegimeId: string;
    shipping: number;
    otherCosts: number;
    enableCompetitorAnalysis?: boolean;
    productCategory?: string;
    businessActivity?: string;
  }) => {
    setIsLoading(true);
    
    try {
      const marketplace = marketplaces.find(m => m.id === params.marketplaceId);
      const selectedRegime = taxRegimes.find(t => t.id === params.taxRegimeId);
      
      if (!marketplace || !selectedRegime) {
        throw new Error("Marketplace ou regime tributário não encontrado");
      }

      // Verificar se o regime é adequado para a atividade
      if (params.businessActivity && selectedRegime.applicableActivities && 
          !selectedRegime.applicableActivities.includes("todos") &&
          !selectedRegime.applicableActivities.includes(params.businessActivity)) {
        toast({
          title: "Atenção",
          description: `O regime ${selectedRegime.name} pode não ser adequado para ${params.businessActivity}`,
          variant: "destructive"
        });
      }

      // Cálculo base
      const totalCost = params.cost + params.shipping + params.otherCosts;
      
      // Cálculo de impostos para regime selecionado
      const { taxDetails, totalTaxes } = calculateTaxes(totalCost, selectedRegime);
      const effectiveRate = (totalTaxes / totalCost) * 100;
      
      // Cálculo do preço com margem desejada
      const costWithTaxes = totalCost + totalTaxes;
      const marketplaceFeeRate = marketplace.fee / 100;
      
      // Preço = (Custo + Impostos) / (1 - Taxa Marketplace - Margem Desejada)
      const sellingPrice = costWithTaxes / (1 - marketplaceFeeRate - (params.targetMargin / 100));
      const marketplaceFee = sellingPrice * marketplaceFeeRate;
      const profit = sellingPrice - totalCost - totalTaxes - marketplaceFee;
      const profitMargin = (profit / sellingPrice) * 100;

      // Análise de regimes alternativos
      const alternativeRegimes = taxRegimes
        .filter(regime => regime.id !== params.taxRegimeId)
        .filter(regime => !params.businessActivity || !regime.applicableActivities || 
                regime.applicableActivities.includes("todos") || 
                regime.applicableActivities.includes(params.businessActivity))
        .map(regime => {
          const { totalTaxes: altTaxes } = calculateTaxes(totalCost, regime);
          const altCostWithTaxes = totalCost + altTaxes;
          const altSellingPrice = altCostWithTaxes / (1 - marketplaceFeeRate - (params.targetMargin / 100));
          const savings = sellingPrice - altSellingPrice;
          
          let recommendation = "";
          if (savings > 0) {
            recommendation = `Economia de R$ ${savings.toFixed(2)} no preço final`;
          } else if (savings < 0) {
            recommendation = `Aumento de R$ ${Math.abs(savings).toFixed(2)} no preço final`;
          } else {
            recommendation = "Resultado similar ao regime atual";
          }
          
          return {
            regime,
            savings,
            sellingPrice: altSellingPrice,
            recommendation
          };
        })
        .sort((a, b) => b.savings - a.savings)
        .slice(0, 3);

      let competitorAnalysis;
      
      // Análise de concorrência automática (simulada)
      if (params.enableCompetitorAnalysis) {
        await new Promise(resolve => setTimeout(resolve, 1500)); // Simula busca
        
        const simulatedCompetitorPrices = [
          sellingPrice * 0.85,
          sellingPrice * 0.92,
          sellingPrice * 1.05,
          sellingPrice * 1.12,
          sellingPrice * 0.98
        ];
        
        const averagePrice = simulatedCompetitorPrices.reduce((sum, price) => sum + price, 0) / simulatedCompetitorPrices.length;
        const pricePosition = sellingPrice < averagePrice * 0.95 ? 'below' : 
                            sellingPrice > averagePrice * 1.05 ? 'above' : 'average';
        const competitiveAdvantage = ((averagePrice - sellingPrice) / averagePrice) * 100;
        
        competitorAnalysis = {
          averagePrice,
          pricePosition,
          competitiveAdvantage
        };
      }

      const calculationResult: AdvancedCalculationResult = {
        sellingPrice,
        profit,
        profitMargin,
        breakdown: {
          cost: params.cost,
          marketplaceFee,
          taxes: {
            total: totalTaxes,
            details: taxDetails,
            effectiveRate
          },
          shipping: params.shipping,
          otherCosts: params.otherCosts,
          netProfit: profit
        },
        taxRegimeAnalysis: {
          selectedRegime,
          alternativeRegimes
        },
        competitorAnalysis
      };

      setResult(calculationResult);
      
      toast({
        title: "Cálculo PRO concluído",
        description: `Preço calculado: R$ ${sellingPrice.toFixed(2)} com margem de ${profitMargin.toFixed(1)}%`
      });

    } catch (error) {
      toast({
        title: "Erro no cálculo",
        description: error instanceof Error ? error.message : "Erro desconhecido",
        variant: "destructive"
      });
    } finally {
      setIsLoading(false);
    }
  }, [toast]);

  return {
    result,
    isLoading,
    calculateAdvancedPrice,
    taxRegimes,
    marketplaces
  };
};
