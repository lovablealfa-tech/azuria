import React, { useState, useEffect, useRef, useCallback } from 'react';
import { X, ChevronLeft, ChevronRight, Play, RotateCcw } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { cn } from '@/lib/utils';

interface TourStep {
  id: string;
  title: string;
  description: string;
  target: string;
  position: 'top' | 'bottom' | 'left' | 'right' | 'center';
  icon?: React.ReactNode;
  action?: () => void;
}

interface InteractiveTourProps {
  steps: TourStep[];
  isOpen: boolean;
  onClose: () => void;
  onComplete?: () => void;
  className?: string;
}

const TOUR_STEPS: TourStep[] = [
  {
    id: 'welcome',
    title: '👋 Bem-vindo ao Azuria+',
    description:
      'Sua plataforma completa de precificação inteligente com IA. Vamos te mostrar as principais funcionalidades em 4 passos rápidos.',
    target: 'h1, [data-tour="hero-title"], .hero-section h1',
    position: 'center',
    icon: <Play className="w-5 h-5" />,
  },
  {
    id: 'ai-features',
    title: '✨ Inteligência Artificial',
    description:
      'Nossa nova Calculadora em Lote + IA combina cálculos inteligentes, análise competitiva e sugestões automáticas para otimizar sua precificação.',
    target: '[data-tour="ai-features"], .intelligent-batch-banner',
    position: 'center',
  },
  {
    id: 'app-features',
    title: '🚀 Funcionalidades do App',
    description:
      'Explore nossas ferramentas de precificação com IA, templates personalizáveis, analytics em tempo real e automação de workflows.',
    target: '.features-section, [data-tour="features"], .feature-grid',
    position: 'top',
  },
  {
    id: 'plans',
    title: '💎 Escolha seu Plano',
    description:
      'Comece com nosso plano gratuito ou upgrade para recursos avançados de IA e automação. Teste grátis por 7 dias!',
    target: '.plans-section, [data-tour="plans"], section:nth-of-type(2)',
    position: 'top',
  },
];

const InteractiveTour: React.FC<InteractiveTourProps> = ({
  steps = TOUR_STEPS,
  isOpen,
  onClose,
  onComplete,
  className,
}) => {
  const [currentStep, setCurrentStep] = useState(0);
  const [isVisible, setIsVisible] = useState(false);
  const [targetElement, setTargetElement] = useState<HTMLElement | null>(null);
  const [cardPosition, setCardPosition] = useState({ top: 0, left: 0 });
  const cardRef = useRef<HTMLDivElement>(null);
  const overlayRef = useRef<HTMLDivElement>(null);

  const currentStepData = steps[currentStep];

  // Função para encontrar o elemento alvo
  const findTargetElement = useCallback(
    (target: string): HTMLElement | null => {
      const selectors = target.split(', ');
      for (const selector of selectors) {
        const element = document.querySelector(selector.trim()) as HTMLElement;
        if (element) {
          return element;
        }
      }
      return null;
    },
    []
  );

  // Função para calcular a posição do card
  const calculateCardPosition = useCallback(
    (element: HTMLElement | null, position: string) => {
      if (!element || !cardRef.current) {
        return { top: window.innerHeight / 2, left: window.innerWidth / 2 };
      }

      const rect = element.getBoundingClientRect();
      const cardRect = cardRef.current.getBoundingClientRect();
      const padding = 20;

      let top = 0;
      let left = 0;

      switch (position) {
        case 'top':
          top = rect.top - cardRect.height - padding;
          left = rect.left + (rect.width - cardRect.width) / 2;
          break;
        case 'bottom':
          top = rect.bottom + padding;
          left = rect.left + (rect.width - cardRect.width) / 2;
          break;
        case 'left':
          top = rect.top + (rect.height - cardRect.height) / 2;
          left = rect.left - cardRect.width - padding;
          break;
        case 'right':
          top = rect.top + (rect.height - cardRect.height) / 2;
          left = rect.right + padding;
          break;
        case 'center':
        default:
          top = window.innerHeight / 2 - cardRect.height / 2;
          left = window.innerWidth / 2 - cardRect.width / 2;
          break;
      }

      // Ajustar para manter dentro da viewport
      top = Math.max(
        padding,
        Math.min(top, window.innerHeight - cardRect.height - padding)
      );
      left = Math.max(
        padding,
        Math.min(left, window.innerWidth - cardRect.width - padding)
      );

      return { top, left };
    },
    []
  );

  // Função para aplicar o spotlight no elemento
  const applySpotlight = useCallback((element: HTMLElement | null) => {
    // Remover spotlight anterior
    document.querySelectorAll('.tour-spotlight').forEach(el => {
      el.classList.remove('tour-spotlight');
    });

    if (element) {
      element.classList.add('tour-spotlight');
      // Scroll suave para o elemento
      element.scrollIntoView({
        behavior: 'smooth',
        block: 'center',
        inline: 'center',
      });
    }
  }, []);

  // Função para posicionar o tour
  const positionTour = useCallback(() => {
    if (!currentStepData) return;

    const element = findTargetElement(currentStepData.target);
    setTargetElement(element);
    applySpotlight(element);

    // Aguardar um pouco para o scroll terminar
    setTimeout(() => {
      const position = calculateCardPosition(element, currentStepData.position);
      setCardPosition(position);
    }, 300);
  }, [
    currentStepData,
    findTargetElement,
    calculateCardPosition,
    applySpotlight,
  ]);

  // Efeito para mostrar/esconder o tour
  useEffect(() => {
    if (isOpen) {
      setIsVisible(true);
      document.body.style.overflow = 'hidden';
      positionTour();
    } else {
      setIsVisible(false);
      document.body.style.overflow = '';
      // Remover spotlight
      document.querySelectorAll('.tour-spotlight').forEach(el => {
        el.classList.remove('tour-spotlight');
      });
    }

    return () => {
      document.body.style.overflow = '';
    };
  }, [isOpen, positionTour]);

  // Efeito para reposicionar quando mudar de step
  useEffect(() => {
    if (isVisible) {
      positionTour();
    }
  }, [currentStep, isVisible, positionTour]);

  // Efeito para reposicionar no resize
  useEffect(() => {
    const handleResize = () => {
      if (isVisible) {
        positionTour();
      }
    };

    window.addEventListener('resize', handleResize);
    return () => window.removeEventListener('resize', handleResize);
  }, [isVisible, positionTour]);

  const handleNext = () => {
    if (currentStepData.action) {
      currentStepData.action();
    }

    if (currentStep < steps.length - 1) {
      setCurrentStep(currentStep + 1);
    } else {
      handleComplete();
    }
  };

  const handlePrevious = () => {
    if (currentStep > 0) {
      setCurrentStep(currentStep - 1);
    }
  };

  const handleComplete = () => {
    onComplete?.();
    onClose();
    setCurrentStep(0);
  };

  const handleSkip = () => {
    onClose();
    setCurrentStep(0);
  };

  if (!isVisible) return null;

  return (
    <>
      {/* Overlay sem blur excessivo */}
      <div
        ref={overlayRef}
        className="fixed inset-0 z-[9998] bg-black/20 transition-all duration-300"
        onClick={handleSkip}
      />

      {/* Card do Tour */}
      <Card
        ref={cardRef}
        className={cn(
          'fixed z-[9999] w-96 max-w-[90vw] shadow-2xl border-0 bg-white/95 backdrop-blur-md transition-all duration-300 transform',
          'animate-in fade-in-0 zoom-in-95 slide-in-from-bottom-4',
          className
        )}
        style={{
          top: cardPosition.top,
          left: cardPosition.left,
        }}
      >
        <CardContent className="p-6">
          {/* Header */}
          <div className="flex items-start justify-between mb-4">
            <div className="flex items-center gap-3">
              {currentStepData.icon && (
                <div className="flex items-center justify-center w-10 h-10 rounded-full bg-gradient-to-r from-blue-500 to-purple-600 text-white">
                  {currentStepData.icon}
                </div>
              )}
              <div>
                <h3 className="text-lg font-semibold text-gray-900">
                  {currentStepData.title}
                </h3>
                <Badge variant="secondary" className="text-xs">
                  {currentStep + 1} de {steps.length}
                </Badge>
              </div>
            </div>
            <Button
              variant="ghost"
              size="sm"
              onClick={handleSkip}
              className="text-gray-500 hover:text-gray-700 p-1 h-auto"
            >
              <X className="w-4 h-4" />
            </Button>
          </div>

          {/* Progress Bar */}
          <div className="w-full bg-gray-200 rounded-full h-2 mb-4">
            <div
              className="bg-gradient-to-r from-blue-500 to-purple-600 h-2 rounded-full transition-all duration-300"
              style={{ width: `${((currentStep + 1) / steps.length) * 100}%` }}
            />
          </div>

          {/* Descrição */}
          <p className="text-gray-600 mb-6 leading-relaxed">
            {currentStepData.description}
          </p>

          {/* Botões */}
          <div className="flex items-center justify-between">
            <Button
              variant="outline"
              onClick={handlePrevious}
              disabled={currentStep === 0}
              className="flex items-center gap-2"
            >
              <ChevronLeft className="w-4 h-4" />
              Anterior
            </Button>

            <Button
              variant="ghost"
              onClick={handleSkip}
              className="text-gray-500 hover:text-gray-700"
            >
              Pular Tour
            </Button>

            <Button
              onClick={handleNext}
              className="bg-gradient-to-r from-blue-500 to-purple-600 hover:from-blue-600 hover:to-purple-700 text-white flex items-center gap-2"
            >
              {currentStep === steps.length - 1 ? 'Finalizar' : 'Próximo'}
              <ChevronRight className="w-4 h-4" />
            </Button>
          </div>
        </CardContent>
      </Card>

      {/* Estilos CSS para o spotlight */}
      <style>{`
        .tour-spotlight {
          position: relative;
          z-index: 9997;
          border-radius: 8px;
          box-shadow: 0 0 0 4px rgba(59, 130, 246, 0.5), 0 0 0 8px rgba(59, 130, 246, 0.2);
          animation: tour-pulse 2s infinite;
        }

        @keyframes tour-pulse {
          0%, 100% {
            box-shadow: 0 0 0 4px rgba(59, 130, 246, 0.5), 0 0 0 8px rgba(59, 130, 246, 0.2);
          }
          50% {
            box-shadow: 0 0 0 6px rgba(59, 130, 246, 0.7), 0 0 0 12px rgba(59, 130, 246, 0.3);
          }
        }

        @keyframes tour-fade-in {
          from {
            opacity: 0;
            transform: translateY(20px) scale(0.95);
          }
          to {
            opacity: 1;
            transform: translateY(0) scale(1);
          }
        }

        .tour-card-enter {
          animation: tour-fade-in 0.3s ease-out;
        }
      `}</style>
    </>
  );
};

// Hook para usar o tour
export const useTour = () => {
  const [isOpen, setIsOpen] = useState(false);
  const [hasSeenTour, setHasSeenTour] = useState(false);

  // Verificar se é a primeira visita
  useEffect(() => {
    const tourCompleted = localStorage.getItem('azuria-tour-completed');
    if (!tourCompleted) {
      // Aguardar um pouco para a página carregar completamente
      const timer = setTimeout(() => {
        setIsOpen(true);
      }, 1500);
      return () => clearTimeout(timer);
    }
    setHasSeenTour(true);
  }, []);

  const startTour = useCallback(() => {
    setIsOpen(true);
  }, []);

  const closeTour = useCallback(() => {
    setIsOpen(false);
    // Marcar tour como concluído
    localStorage.setItem('azuria-tour-completed', 'true');
    setHasSeenTour(true);
  }, []);

  return {
    isOpen,
    startTour,
    closeTour,
    hasSeenTour,
  };
};

// Componente do botão para iniciar o tour
export const TourButton: React.FC<{
  onClick: () => void;
  className?: string;
}> = ({ onClick, className }) => {
  return (
    <Button
      onClick={onClick}
      variant="outline"
      size="sm"
      className={cn(
        'fixed bottom-6 right-6 z-50 bg-white/90 backdrop-blur-sm border-blue-200 text-blue-600 hover:bg-blue-50 hover:border-blue-300 shadow-lg',
        'flex items-center gap-2 px-4 py-2 rounded-full transition-all duration-200 hover:scale-105',
        className
      )}
      title="Repetir tour de apresentação"
    >
      🎯 Rever Tour
    </Button>
  );
};

export { InteractiveTour };
export default InteractiveTour;
export { TOUR_STEPS };
export type { TourStep, InteractiveTourProps };
