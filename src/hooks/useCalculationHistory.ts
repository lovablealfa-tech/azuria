
import { useState, useEffect } from "react";
import { useAuthContext } from "@/contexts/AuthContext";
import { CalculationHistory } from "@/types/simpleCalculator";
import { useHistoryOperations } from "./calculation-history/useHistoryOperations";

export const useCalculationHistory = () => {
  const { user, isAuthenticated } = useAuthContext();
  const [history, setHistory] = useState<CalculationHistory[]>([]);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [isSupabaseConfigured] = useState(true);

  const {
    saveCalculation,
    getHistory,
    deleteItem,
    clearHistory
  } = useHistoryOperations(isAuthenticated, user?.id, setIsLoading, setError);

  // Load history on startup and when user changes
  useEffect(() => {
    loadHistory();
  }, [user?.id, isAuthenticated]);

  // Load current history
  const loadHistory = async () => {
    const historyData = await getHistory();
    setHistory(historyData);
  };

  // Add calculation to history with automatic persistence
  const addToHistory = async (historyItem: CalculationHistory) => {
    const success = await saveCalculation(
      historyItem.cost,
      historyItem.margin,
      historyItem.tax,
      historyItem.cardFee,
      historyItem.shipping,
      historyItem.otherCosts,
      historyItem.includeShipping || false,
      historyItem.result
    );
    
    // Only reload if save was successful
    if (success) {
      await loadHistory();
    }
  };

  // Enhanced delete with optimistic updates
  const deleteHistoryItem = async (id: string) => {
    // Optimistic update
    const originalHistory = [...history];
    setHistory(prev => prev.filter(item => item.id !== id));
    
    const success = await deleteItem(id);
    
    // Revert on failure
    if (!success) {
      setHistory(originalHistory);
    }
  };

  // Enhanced clear with confirmation
  const clearAllHistory = async () => {
    const originalHistory = [...history];
    setHistory([]);
    
    const success = await clearHistory();
    
    // Revert on failure
    if (!success) {
      setHistory(originalHistory);
    }
  };

  return {
    history,
    setHistory,
    addToHistory,
    saveCalculation,
    getHistory,
    deleteItem: deleteHistoryItem,
    clearHistory: clearAllHistory,
    loading: isLoading,
    error,
    isSupabaseConfigured,
    refreshHistory: loadHistory
  };
};
