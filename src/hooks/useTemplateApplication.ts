
import { useCallback } from 'react';
import { CalculationTemplate } from '@/types/templates';
import { useToast } from '@/hooks/use-toast';

interface CalculatorState {
  cost: string | number;
  margin: number;
  tax: string | number;
  cardFee: string | number;
  otherCosts: string | number;
  shipping: string | number;
  includeShipping: boolean;
}

export const useTemplateApplication = () => {
  const { toast } = useToast();

  const applyTemplate = useCallback((
    template: CalculationTemplate,
    setState: (state: Partial<CalculatorState>) => void
  ) => {
    try {
      const defaultValues = template.default_values;
      const sectorConfig = template.sector_specific_config;

      // Aplicar valores padrão do template
      const newState: Partial<CalculatorState> = {};

      if (defaultValues.margin !== undefined) {
        newState.margin = Number(defaultValues.margin);
      }

      if (defaultValues.tax !== undefined) {
        newState.tax = String(defaultValues.tax);
      }

      if (defaultValues.cardFee !== undefined) {
        newState.cardFee = String(defaultValues.cardFee);
      }

      if (defaultValues.shipping !== undefined) {
        newState.shipping = String(defaultValues.shipping);
      }

      if (defaultValues.includeShipping !== undefined) {
        newState.includeShipping = Boolean(defaultValues.includeShipping);
      }

      // Aplicar configurações específicas do setor
      if (sectorConfig) {
        // Para restaurantes, ajustar margem considerando desperdício
        if (template.category === 'restaurante' && sectorConfig.wastageRate) {
          const wastageAdjustment = 1 + (sectorConfig.wastageRate / 100);
          if (newState.margin) {
            newState.margin = newState.margin * wastageAdjustment;
          }
        }

        // Para e-commerce, considerar taxa de retorno
        if (template.category === 'ecommerce' && sectorConfig.returnRate) {
          const returnAdjustment = 1 + (sectorConfig.returnRate / 100);
          if (newState.margin) {
            newState.margin = newState.margin * returnAdjustment;
          }
        }

        // Para SaaS, ajustar considerando churn
        if (template.category === 'saas' && sectorConfig.churnRate) {
          const churnAdjustment = 1 + (sectorConfig.churnRate / 100);
          if (newState.margin) {
            newState.margin = newState.margin * churnAdjustment;
          }
        }
      }

      setState(newState);

      toast({
        title: "Template aplicado!",
        description: `Configurações do template "${template.name}" foram aplicadas com sucesso.`,
      });

      return true;
    } catch (error) {
      toast({
        title: "Erro ao aplicar template",
        description: "Houve um problema ao aplicar as configurações do template.",
        variant: "destructive"
      });
      return false;
    }
  }, [toast]);

  const getTemplatePreview = useCallback((template: CalculationTemplate, baseCost: number = 100) => {
    const defaultValues = template.default_values;
    const margin = Number(defaultValues.margin || 0);
    const tax = Number(defaultValues.tax || 0);
    const cardFee = Number(defaultValues.cardFee || 0);

    // Cálculo básico de exemplo
    const costWithMargin = baseCost * (1 + margin / 100);
    const taxes = costWithMargin * (tax / 100);
    const fees = costWithMargin * (cardFee / 100);
    const finalPrice = costWithMargin + taxes + fees;

    return {
      baseCost,
      margin: margin,
      taxes,
      fees,
      finalPrice,
      profit: finalPrice - baseCost - taxes - fees
    };
  }, []);

  return {
    applyTemplate,
    getTemplatePreview
  };
};
