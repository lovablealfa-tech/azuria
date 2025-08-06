import React, { Suspense, lazy } from 'react';
import { motion } from 'framer-motion';
import { useAuthContext } from '@/contexts/AuthContext';
import Layout from '@/components/layout/Layout';
import HeroSectionModern from '@/components/home/HeroSectionModern';
import PlansOverviewSection from '@/components/home/PlansOverviewSection';
import BenefitsShowcaseSection from '@/components/home/BenefitsShowcaseSection';
import IntelligentBatchBanner from '@/components/home/IntelligentBatchBanner';
import { AdvancedLoadingSpinner } from '@/components/ui/advanced-loading-spinner';
import {
  DashboardSkeleton,
  FeatureGridSkeleton,
} from '@/components/ui/skeleton-loader';
import { UXEnhancementsProvider } from '@/components/ux/UXEnhancementsProvider';
import { InteractiveTour, useTour } from '@/components/ux/InteractiveTour';
import { useEffect, useState } from 'react';

// Lazy load de componentes não-críticos
const FeaturesGrid = lazy(() => import('@/components/home/FeaturesGrid'));
const MarketplaceIntegrations = lazy(
  () => import('@/components/home/MarketplaceIntegrations')
);
const CompetitiveDifferentials = lazy(
  () => import('@/components/home/CompetitiveDifferentials')
);
const SocialProof = lazy(() => import('@/components/home/SocialProof'));
const UnifiedDashboard = lazy(
  () => import('@/components/dashboard/UnifiedDashboard')
);

import { features } from '@/data/features';

const containerVariants = {
  hidden: { opacity: 0 },
  visible: {
    opacity: 1,
    transition: {
      delayChildren: 0.05,
      staggerChildren: 0.05,
    },
  },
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
  const { isOpen: tourOpen, startTour, closeTour, hasSeenTour } = useTour();

  const tourSteps = [
    {
      id: 'welcome',
      title: '👋 Bem-vindo ao Azuria+!',
      description:
        'Sua plataforma completa de precificação inteligente com IA. Vamos te mostrar as principais funcionalidades em 4 passos rápidos.',
      target: 'h1, [data-tour="hero-title"], .hero-section h1',
      position: 'center' as const,
    },
    {
      id: 'ai-features',
      title: '✨ Inteligência Artificial',
      description:
        'Nossa nova Calculadora em Lote + IA combina cálculos inteligentes, análise competitiva e sugestões automáticas para otimizar sua precificação.',
      target: '[data-tour="ai-features"], .intelligent-batch-banner',
      position: 'center' as const,
    },
    {
      id: 'app-features',
      title: '🚀 Funcionalidades do App',
      description:
        'Explore nossas ferramentas de precificação com IA, templates personalizáveis, analytics em tempo real e automação de workflows.',
      target: '.features-section, [data-tour="features"], .feature-grid',
      position: 'top' as const,
    },
    {
      id: 'plans',
      title: '💎 Escolha seu Plano',
      description:
        'Comece com nosso plano gratuito ou upgrade para recursos avançados de IA e automação. Teste grátis por 7 dias!',
      target: '.plans-section, [data-tour="plans"], section:nth-of-type(2)',
      position: 'top' as const,
    },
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
          <Suspense
            fallback={
              <div className="container mx-auto px-4 py-16">
                <AdvancedLoadingSpinner
                  variant="default"
                  size="md"
                  message="Carregando integrações..."
                />
              </div>
            }
          >
            <MarketplaceIntegrations />
          </Suspense>

          <Suspense
            fallback={
              <div className="container mx-auto px-4 py-16">
                <AdvancedLoadingSpinner variant="minimal" size="md" />
              </div>
            }
          >
            <SocialProof />
          </Suspense>

          {/* Features Grid */}
          <div
            className="container mx-auto px-4 py-16 features-section"
            data-feature="calculator"
            data-tour="features"
          >
            <Suspense fallback={<FeatureGridSkeleton />}>
              <FeaturesGrid features={features} />
            </Suspense>
          </div>

          {/* Diferenciais Competitivos */}
          <Suspense
            fallback={
              <div className="container mx-auto px-4 py-16">
                <AdvancedLoadingSpinner
                  variant="default"
                  size="md"
                  message="Carregando diferenciais..."
                />
              </div>
            }
          >
            <CompetitiveDifferentials />
          </Suspense>
        </motion.div>

        {/* Tour Interativo */}
        <InteractiveTour
          steps={tourSteps}
          isOpen={tourOpen}
          onClose={closeTour}
          onComplete={closeTour}
        />

        {/* Botão para repetir tour - aparece apenas após primeira visualização */}
        {hasSeenTour && (
          <motion.button
            onClick={startTour}
            className="fixed bottom-6 right-6 z-40 bg-primary text-primary-foreground px-4 py-2 rounded-full shadow-lg hover:shadow-xl transition-all duration-200 hover:scale-105 text-sm font-medium"
            whileHover={{ scale: 1.05 }}
            whileTap={{ scale: 0.95 }}
            title="Repetir tour de apresentação"
            initial={{ opacity: 0, scale: 0.8 }}
            animate={{ opacity: 1, scale: 1 }}
            transition={{ duration: 0.3 }}
          >
            🎯 Rever Tour
          </motion.button>
        )}
      </Layout>
    </UXEnhancementsProvider>
  );
}
