
import React, { useState } from "react";
import { motion } from "framer-motion";
import { useToast } from "@/hooks/use-toast";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { formatCurrency } from "@/utils/calculator/formatCurrency";
import { useCalculator } from "@/hooks/useCalculator";
import { useCompetitors } from "@/hooks/useCompetitors";
import { marketplaces } from "@/data/marketplaces";

// Tab Components
import BasicTabContent from "./tabs/BasicTabContent";
import AdvancedTabContent from "./tabs/AdvancedTabContent";
import ScenariosTabContent from "./tabs/ScenariosTabContent";

interface ProCalculatorProps {
  userId?: string;
}

export default function ProCalculator({ userId }: ProCalculatorProps) {
  // State for active marketplace
  const [marketplace, setMarketplace] = useState("mercadolivre");
  const selectedMarketplace = marketplaces.find(m => m.id === marketplace);
  const marketplaceFee = selectedMarketplace ? selectedMarketplace.fee : 0;
  
  const { toast } = useToast();
  const [activeTab, setActiveTab] = useState("basic");
  const [productInfo, setProductInfo] = useState({ name: "", sku: "", category: "" });
  
  const {
    cost,
    taxPercent,
    shipping,
    includeShipping,
    targetProfit,
    sellingPrice,
    discountPercent,
    discountedPrice,
    discountedProfit,
    breakdown,
    setState,
    calculatePrice,
    isProfitHealthy
  } = useCalculator(marketplaceFee);

  // Use our custom hook for competitors
  const { competitors, updateCompetitor } = useCompetitors(sellingPrice);

  const handleInputChange = (field: string) => (e: React.ChangeEvent<HTMLInputElement>) => {
    const value = e.target.value;
    setState(prev => ({ ...prev, [field]: value }));
  };

  const handleTargetProfitChange = (values: number[]) => {
    setState(prev => ({ ...prev, targetProfit: values[0] }));
  };
  
  // Função para salvar cenário
  const handleSaveScenario = (scenario: any) => {
    toast({
      title: "Cenário salvo",
      description: `Cenário "${scenario.name}" foi salvo com sucesso.`
    });
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.5 }}
      className="w-full"
    >
      <Tabs 
        defaultValue="basic" 
        value={activeTab} 
        onValueChange={setActiveTab}
        className="w-full"
      >
        <TabsList className="grid grid-cols-3 mb-4">
          <TabsTrigger value="basic">Preço</TabsTrigger>
          <TabsTrigger value="advanced">Análises</TabsTrigger>
          <TabsTrigger value="scenarios">Cenários</TabsTrigger>
        </TabsList>
        
        <TabsContent value="basic" className="space-y-6">
          <BasicTabContent
            marketplace={marketplace}
            setMarketplace={setMarketplace}
            marketplaces={marketplaces}
            selectedMarketplace={selectedMarketplace}
            marketplaceFee={marketplaceFee}
            productInfo={productInfo}
            setProductInfo={setProductInfo}
            cost={cost.toString()}
            taxPercent={taxPercent.toString()}
            shipping={shipping.toString()}
            includeShipping={includeShipping}
            targetProfit={targetProfit as number}
            sellingPrice={sellingPrice}
            discountPercent={discountPercent as number}
            discountedPrice={discountedPrice}
            discountedProfit={discountedProfit}
            breakdown={breakdown}
            handleInputChange={handleInputChange}
            handleTargetProfitChange={handleTargetProfitChange}
            setState={setState}
            calculatePrice={calculatePrice}
            isProfitHealthy={isProfitHealthy}
          />
        </TabsContent>
        
        <TabsContent value="advanced" className="space-y-6">
          <AdvancedTabContent
            sellingPrice={sellingPrice}
            competitors={competitors}
            updateCompetitor={updateCompetitor}
            targetProfit={targetProfit as number}
            breakdown={breakdown}
            setActiveTab={setActiveTab}
            formatCurrency={formatCurrency}
          />
        </TabsContent>
        
        <TabsContent value="scenarios" className="space-y-6">
          <ScenariosTabContent
            sellingPrice={sellingPrice}
            cost={cost.toString()}
            targetProfit={targetProfit as number}
            taxPercent={taxPercent.toString()}
            setActiveTab={setActiveTab}
            onSaveScenario={handleSaveScenario}
          />
        </TabsContent>
      </Tabs>
    </motion.div>
  );
}
