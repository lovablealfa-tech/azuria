
import { useCallback } from 'react';

interface CalculationResult {
  cost: number;
  margin: number;
  sellingPrice: number;
  profit: number;
}

export const useCalculationTracking = (trackEvent: Function) => {
  const trackCalculation = useCallback((calculatorType: string, result: CalculationResult) => {
    trackEvent(
      'calculation_completed',
      'calculator',
      'calculate',
      calculatorType,
      result.sellingPrice,
      {
        calculator_type: calculatorType,
        cost: result.cost,
        margin: result.margin,
        selling_price: result.sellingPrice,
        profit: result.profit
      }
    );
  }, [trackEvent]);

  return { trackCalculation };
};
