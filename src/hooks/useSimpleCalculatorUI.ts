
import { useState } from "react";
import { CalculationResult } from "@/types/simpleCalculator";

export const useSimpleCalculatorUI = (isPro: boolean) => {
  // UI-specific state
  const [isLoading, setIsLoading] = useState(false);
  const [showProBanner, setShowProBanner] = useState(!isPro);
  
  // Expose a function to control loading state from parent components
  const startLoading = () => setIsLoading(true);
  const stopLoading = () => setIsLoading(false);

  // Function to display a preview of calculation result
  const getDisplayResult = (result: CalculationResult | null, preview: CalculationResult | null) => {
    return result || preview;
  };

  return {
    isLoading,
    setIsLoading,
    startLoading,
    stopLoading,
    showProBanner,
    setShowProBanner,
    getDisplayResult
  };
};
