
import { parseInputValue } from "@/utils/calculator/parseInputValue";
import { calculateSellingPrice } from "@/utils/calculator/calculateSellingPrice";
import type { CalculationHistory } from "@/types/simpleCalculator";

interface UseCalculationProps {
  setIsLoading: React.Dispatch<React.SetStateAction<boolean>>;
  toast: any;
}

export const useCalculation = ({ setIsLoading, toast }: UseCalculationProps) => {
  const calculatePrice = (
    cost: string,
    margin: number,
    tax: string,
    cardFee: string,
    otherCosts: string,
    shipping: string,
    includeShipping: boolean,
    onCalcComplete: (historyItem: CalculationHistory) => void
  ) => {
    setIsLoading(true);
    
    setTimeout(() => {
      const costValue = parseInputValue(cost);
      if (costValue <= 0) {
        toast({
          title: "Valor inválido",
          description: "O custo do produto deve ser maior que zero.",
          variant: "destructive",
        });
        setIsLoading(false);
        return;
      }

      const calculationResult = calculateSellingPrice({
        cost,
        margin,
        tax,
        cardFee,
        otherCosts,
        shipping,
        includeShipping,
      });

      const newHistoryItem: CalculationHistory = {
        id: Date.now().toString(),
        date: new Date(),
        cost,
        otherCosts,
        shipping,
        margin,
        tax,
        cardFee,
        includeShipping,
        result: calculationResult
      };

      onCalcComplete(newHistoryItem);
      setIsLoading(false);
      
      return calculationResult;
    }, 400);
  };

  return { calculatePrice };
};
