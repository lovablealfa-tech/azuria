
import React, { Suspense, lazy } from "react";
import { motion } from "framer-motion";
import { useAuthContext } from "@/contexts/AuthContext";
import Layout from "@/components/layout/Layout";
import HeroSectionModern from "@/components/home/HeroSectionModern";
import PlansOverviewSection from "@/components/home/PlansOverviewSection";
import BenefitsShowcaseSection from "@/components/home/BenefitsShowcaseSection";
import IntelligentBatchBanner from "@/components/home/IntelligentBatchBanner";
import { AdvancedLoadingSpinner } from "@/components/ui/advanced-loading-spinner";
import { DashboardSkeleton, FeatureGridSkeleton } from "@/components/ui/skeleton-loader";
import { UXEnhancementsProvider } from "@/components/ux/UXEnhancementsProvider";
import { InteractiveTour, useTour } from "@/components/ux/InteractiveTour";
import { useEffect, useState } from "react";

// Lazy load de componentes não-críticos
const FeaturesGrid = lazy(() => import("@/components/home/FeaturesGrid"));
const MarketplaceIntegrations = lazy(() => import("@/components/home/MarketplaceIntegrations"));
const CompetitiveDifferentials = lazy(() => import("@/components/home/CompetitiveDifferentials"));
const SocialProof = lazy(() => import("@/components/home/SocialProof"));
const UnifiedDashboard = lazy(() => import("@/components/dashboard/UnifiedDashboard"));

import { features } from "@/data/features";

const containerVariants = {
  hidden: { opacity: 0 },
  visible: {
    opacity: 1,
    transition: {
      delayChildren: 0.05,
      staggerChildren: 0.05
    }
  }
};

export default function Index() {
  const [mounted, setMounted] = useState(false);
  
  // Safely get auth context with fallback
  let isAuthenticated = false;
  let isLoading = true;
  
  try {
    const authContext = useAuthContext();
    isAuthenticated = authContext?.isAuthenticated || false;
    isLoading = authContext?.isLoading || false;
  } catch (error) {
    console.log('Auth context not available yet');
    isLoading = false; // Don't block if auth fails
  }

  // Tour interativo para primeiros usuários
  const { isOpen: tourOpen, startTour, closeTour, completeTour, restartTour } = useTour('welcome-tour');

  const tourSteps = [
    {
      id: 'welcome',
      title: '👋 Bem-vindo ao Azuria+!',
      description: 'Sua plataforma completa de precificação inteligente com IA. Vamos te mostrar as principais funcionalidades em 4 passos rápidos.',
      target: '',
      position: 'center' as const,
      spotlight: false
    },
    {
      id: 'ai-intelligence',
      title: '✨ Inteligência Artificial',
      description: 'Nosso sistema utiliza IA para calcular o melhor preço considerando impostos, concorrência e seu mercado — tudo automaticamente.',
      target: '#hero-section',
      position: 'bottom' as const,
      spotlight: true,
      type: 'highlight'
    },
    {
      id: 'features',
      title: '🚀 Funcionalidades Avançadas',
      description: 'Explore nossas ferramentas de precificação com IA, templates personalizáveis, analytics em tempo real e automação de workflows.',
      target: '#features-grid',
      position: 'bottom' as const,
      spotlight: true,
      type: 'feature'
    },
    {
      id: 'plans',
      title: '🚀 Escolha seu Plano',
      description: 'Comece com nosso plano gratuito ou upgrade para recursos avançados de IA e automação. Teste grátis por 7 dias!',
      target: '#plans-section',
      position: 'bottom' as const,
      spotlight: true,
      type: 'success'
    }
  ];
  
  useEffect(() => {
    setMounted(true);
  }, []);
  
  // Show loading only briefly - prevent infinite loading
  if (!mounted) {
    return (
      <Layout>
        <div className="flex items-center justify-center min-h-screen">
          <AdvancedLoadingSpinner 
            variant="dashboard" 
            size="lg" 
            message="Carregando aplicativo..." 
          />
        </div>
      </Layout>
    );
  }
  
  // Se o usuário estiver autenticado, mostrar o dashboard
  if (isAuthenticated) {
    return (
      <Layout>
        <motion.div
          variants={containerVariants}
          initial="hidden"
          animate="visible"
          className="min-h-screen"
        >
          <div className="container mx-auto py-8 px-4">
            <Suspense fallback={<DashboardSkeleton />}>
              <UnifiedDashboard />
            </Suspense>
          </div>
        </motion.div>
      </Layout>
    );
  }
  
  // Nova landing page modernizada para usuários não logados
  return (
    <UXEnhancementsProvider>
      <Layout>
        <motion.div
          variants={containerVariants}
          initial="hidden"
          animate="visible"
          className="min-h-screen"
        >
          {/* Hero Section Modernizado */}
          <HeroSectionModern />
          
          {/* Seção de Benefícios */}
          <BenefitsShowcaseSection />
          
          {/* Inteligent Batch Banner */}
          <div className="container mx-auto py-8 px-4">
            <IntelligentBatchBanner />
          </div>
          
          {/* Planos e Preços - Agora modernizado */}
          <PlansOverviewSection />
          
          {/* Lazy loaded components */}
          <Suspense fallback={
            <div className="container mx-auto px-4 py-16">
              <AdvancedLoadingSpinner variant="default" size="md" message="Carregando integrações..." />
            </div>
          }>
            <MarketplaceIntegrations />
          </Suspense>
          
          <Suspense fallback={
            <div className="container mx-auto px-4 py-16">
              <AdvancedLoadingSpinner variant="minimal" size="md" />
            </div>
          }>
            <SocialProof />
          </Suspense>
          
          {/* Features Grid */}
          <div className="container mx-auto px-4 py-16" data-feature="calculator">
            <Suspense fallback={<FeatureGridSkeleton />}>
              <FeaturesGrid features={features} />
            </Suspense>
          </div>
          
          {/* Diferenciais Competitivos */}
          <Suspense fallback={
            <div className="container mx-auto px-4 py-16">
              <AdvancedLoadingSpinner variant="default" size="md" message="Carregando diferenciais..." />
            </div>
          }>
            <CompetitiveDifferentials />
          </Suspense>
        </motion.div>

        {/* Tour Interativo */}
        <InteractiveTour
          steps={tourSteps}
          isOpen={tourOpen}
          onClose={closeTour}
          onComplete={completeTour}
          tourName="welcome-tour"
        />

        {/* Botão para repetir tour - posicionado no canto inferior direito */}
        <motion.button
          onClick={restartTour}
          className="fixed bottom-6 right-6 z-40 bg-primary text-primary-foreground px-4 py-2 rounded-full shadow-lg hover:shadow-xl transition-all duration-200 hover:scale-105 text-sm font-medium"
          whileHover={{ scale: 1.05 }}
          whileTap={{ scale: 0.95 }}
          title="Repetir tour de apresentação"
        >
          🎯 Rever Tour
        </motion.button>
      </Layout>
    </UXEnhancementsProvider>
  );
}
