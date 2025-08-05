import React, { useState, useEffect, useRef } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Progress } from '@/components/ui/progress';
import { 
  X, 
  ArrowLeft, 
  ArrowRight, 
  Play, 
  SkipForward, 
  Target, 
  Sparkles, 
  Lightbulb,
  Zap,
  Star,
  CheckCircle2
} from 'lucide-react';
import { Badge } from '@/components/ui/badge';
import { cn } from '@/lib/utils';

interface TourStep {
  id: string;
  title: string;
  description: string;
  target?: string; // CSS selector
  position?: 'top' | 'bottom' | 'left' | 'right' | 'center';
  action?: () => void;
  content?: React.ReactNode;
  spotlight?: boolean;
  icon?: 'target' | 'sparkles' | 'lightbulb' | 'zap' | 'star';
  type?: 'default' | 'highlight' | 'success' | 'feature';
}

interface InteractiveTourProps {
  steps: TourStep[];
  isOpen: boolean;
  onClose: () => void;
  onComplete: () => void;
  tourName: string;
}

const stepIcons = {
  target: Target,
  sparkles: Sparkles,
  lightbulb: Lightbulb,
  zap: Zap,
  star: Star
};

const typeStyles = {
  default: 'border-primary/30 bg-background/95',
  highlight: 'border-yellow-400/50 bg-gradient-to-br from-yellow-50/95 to-orange-50/95',
  success: 'border-green-400/50 bg-gradient-to-br from-green-50/95 to-emerald-50/95',
  feature: 'border-blue-400/50 bg-gradient-to-br from-blue-50/95 to-indigo-50/95'
};

export const InteractiveTour: React.FC<InteractiveTourProps> = ({
  steps,
  isOpen,
  onClose,
  onComplete,
  tourName
}) => {
  const [currentStep, setCurrentStep] = useState(0);
  const [targetElement, setTargetElement] = useState<HTMLElement | null>(null);
  const [position, setPosition] = useState({ top: 0, left: 0 });
  const [isTransitioning, setIsTransitioning] = useState(false);
  const cardRef = useRef<HTMLDivElement>(null);

  const currentStepData = steps[currentStep];
  const isLastStep = currentStep === steps.length - 1;
  const isFirstStep = currentStep === 0;
  const progress = ((currentStep + 1) / steps.length) * 100;

  const StepIcon = stepIcons[currentStepData?.icon || 'target'];

  // Enhanced spotlight effect
  // Função para calcular a posição do card
  const calculatePosition = (element: HTMLElement, rect: DOMRect) => {
    const tooltipOffset = 30;
    const cardWidth = 400; // increased width
    const cardHeight = 350; // estimated height
    const padding = 20;
    
    let top = rect.top + window.scrollY;
    let left = rect.left + window.scrollX;
    
    switch (currentStepData.position) {
      case 'bottom':
        top = rect.bottom + window.scrollY + tooltipOffset;
        left = rect.left + window.scrollX + rect.width / 2 - cardWidth / 2;
        break;
      case 'top':
        top = rect.top + window.scrollY - tooltipOffset - cardHeight;
        left = rect.left + window.scrollX + rect.width / 2 - cardWidth / 2;
        break;
      case 'right':
        top = rect.top + window.scrollY + rect.height / 2 - cardHeight / 2;
        left = rect.right + window.scrollX + tooltipOffset;
        break;
      case 'left':
        top = rect.top + window.scrollY + rect.height / 2 - cardHeight / 2;
        left = rect.left + window.scrollX - tooltipOffset - cardWidth;
        break;
      default:
        top = rect.bottom + window.scrollY + tooltipOffset;
        left = rect.left + window.scrollX + rect.width / 2 - cardWidth / 2;
    }
    
    // Garantir que o card fique dentro da viewport
    const viewport = {
      width: window.innerWidth,
      height: window.innerHeight,
      scrollY: window.scrollY
    };
    
    // Ajustar horizontalmente
    if (left < padding) left = padding;
    if (left + cardWidth > viewport.width - padding) {
      left = viewport.width - cardWidth - padding;
    }
    
    // Ajustar verticalmente considerando scroll
    const minTop = viewport.scrollY + padding;
    const maxTop = viewport.scrollY + viewport.height - cardHeight - padding;
    
    if (top < minTop) top = minTop;
    if (top > maxTop) top = maxTop;
    
    setPosition({ top, left });
    setIsTransitioning(false);
  };

  const positionCard = () => {
    if (!currentStepData || isTransitioning) return;
    
    setIsTransitioning(true);
    
    // Para o primeiro passo sem target, scroll para o topo
    if (!currentStepData.target) {
      window.scrollTo({ 
        top: 0, 
        behavior: 'smooth' 
      });
      
      // Centralizar o card na tela
      setPosition({ 
        top: window.innerHeight / 2 - 200, 
        left: window.innerWidth / 2 - 200 
      });
      
      setTimeout(() => setIsTransitioning(false), 300);
      return;
    }

    try {
      const element = document.querySelector(currentStepData.target) as HTMLElement;
      if (element) {
        setTargetElement(element);
        
        // Scroll para o elemento primeiro
        element.scrollIntoView({ 
          behavior: 'smooth', 
          block: 'center' 
        });
        
        // Aguardar scroll completar antes de calcular posição
        setTimeout(() => {
          try {
            const rect = element.getBoundingClientRect();
            
            // Verificar se o elemento está visível
            if (rect.width === 0 && rect.height === 0) {
              console.warn('Elemento alvo não está visível na viewport');
              // Tentar novamente o scroll
              element.scrollIntoView({ 
                behavior: 'smooth', 
                block: 'center' 
              });
              
              // Adiar o cálculo para dar tempo ao scroll
              setTimeout(() => {
                const updatedRect = element.getBoundingClientRect();
                if (updatedRect.width > 0 || updatedRect.height > 0) {
                  calculatePosition(element, updatedRect);
                } else {
                  // Fallback para centralizar o card se o elemento ainda não estiver visível
                  setPosition({ 
                    top: window.innerHeight / 2 - 200, 
                    left: window.innerWidth / 2 - 200 
                  });
                  setIsTransitioning(false);
                }
              }, 500);
              return;
            }
            
            calculatePosition(element, rect);
            
            // Enhanced spotlight effect
            if (currentStepData.spotlight) {
              try {
                createSpotlight(element);
                
                // Pulse effect on target element
                element.style.position = 'relative';
                element.style.zIndex = '9999';
                element.style.animation = 'pulse 2s infinite';
                element.style.boxShadow = `
                  0 0 0 4px hsl(var(--primary) / 0.6),
                  0 0 0 8px hsl(var(--primary) / 0.3),
                  0 0 20px hsl(var(--primary) / 0.4)
                `;
                element.style.borderRadius = '12px';
                element.style.transition = 'all 0.3s ease';
              } catch (error) {
                console.error('Error applying spotlight effect:', error);
              }
            }
          } catch (error) {
            console.error('Error calculating position:', error);
            // Fallback para centralizar o card
            setPosition({ 
              top: window.innerHeight / 2 - 200, 
              left: window.innerWidth / 2 - 200 
            });
            setIsTransitioning(false);
          }
        }, 400);
      } else {
        console.warn(`Element with selector "${currentStepData.target}" not found`);
        // Se o elemento não for encontrado, posicionar o card no centro da tela
        setPosition({ 
          top: window.innerHeight / 2 - 200, 
          left: window.innerWidth / 2 - 200 
        });
        setTimeout(() => setIsTransitioning(false), 300);
      }
    } catch (error) {
      console.error('Error positioning card:', error);
      // Fallback para centralizar o card
      setPosition({ 
        top: window.innerHeight / 2 - 200, 
        left: window.innerWidth / 2 - 200 
      });
      setTimeout(() => setIsTransitioning(false), 300);
    }
  };

  const createSpotlight = (element: HTMLElement) => {
    const spotlightOverlay = document.createElement('div');
    spotlightOverlay.id = 'tour-spotlight';
    spotlightOverlay.style.cssText = `
      position: fixed;
      top: 0;
      left: 0;
      width: 100vw;
      height: 100vh;
      background: radial-gradient(circle at center, transparent 120px, rgba(0,0,0,0.7) 120px);
      pointer-events: none;
      z-index: 9998;
      transition: all 0.3s ease;
    `;
    
    document.body.appendChild(spotlightOverlay);
    
    const rect = element.getBoundingClientRect();
    const centerX = rect.left + rect.width / 2;
    const centerY = rect.top + rect.height / 2;
    
    spotlightOverlay.style.background = `
      radial-gradient(
        circle at ${centerX}px ${centerY}px, 
        transparent ${Math.max(rect.width, rect.height) / 2 + 20}px, 
        rgba(0,0,0,0.7) ${Math.max(rect.width, rect.height) / 2 + 40}px
      )
    `;
  };

  const removeSpotlight = () => {
    const spotlight = document.getElementById('tour-spotlight');
    if (spotlight) {
      spotlight.remove();
    }
  };

  useEffect(() => {
    if (!isOpen) {
      removeSpotlight();
      return;
    }

    setIsTransitioning(true);

    // Para o primeiro passo sem target, scroll para o topo
    if (!currentStepData?.target) {
      window.scrollTo({ 
        top: 0, 
        behavior: 'smooth' 
      });
      
      // Centralizar o card na tela
      setPosition({ 
        top: window.innerHeight / 2 - 200, 
        left: window.innerWidth / 2 - 200 
      });
      
      setTimeout(() => setIsTransitioning(false), 300);
      return;
    }

    const element = document.querySelector(currentStepData.target) as HTMLElement;
    if (element) {
      setTargetElement(element);
      
      // Scroll para o elemento primeiro
      element.scrollIntoView({ 
        behavior: 'smooth', 
        block: 'center' 
      });
      
      // Aguardar scroll completar antes de calcular posição
      setTimeout(() => {
        const rect = element.getBoundingClientRect();
        const tooltipOffset = 30;
        const cardWidth = 400; // increased width
        const cardHeight = 350; // estimated height
        
        // Garantir que o elemento está visível na viewport
        if (rect.top === 0 && rect.bottom === 0) {
          console.warn('Elemento alvo não está visível na viewport');
          // Tentar novamente o scroll
          element.scrollIntoView({ 
            behavior: 'smooth', 
            block: 'center' 
          });
          
          // Adiar o cálculo para dar tempo ao scroll
          setTimeout(() => setIsTransitioning(false), 500);
          return;
        }
        
        let top = rect.top + window.scrollY;
        let left = rect.left + window.scrollX;
        
        switch (currentStepData.position) {
          case 'bottom':
            top = rect.bottom + window.scrollY + tooltipOffset;
            left = rect.left + window.scrollX + rect.width / 2 - cardWidth / 2;
            break;
          case 'top':
            top = rect.top + window.scrollY - tooltipOffset - cardHeight;
            left = rect.left + window.scrollX + rect.width / 2 - cardWidth / 2;
            break;
          case 'right':
            top = rect.top + window.scrollY + rect.height / 2 - cardHeight / 2;
            left = rect.right + window.scrollX + tooltipOffset;
            break;
          case 'left':
            top = rect.top + window.scrollY + rect.height / 2 - cardHeight / 2;
            left = rect.left + window.scrollX - tooltipOffset - cardWidth;
            break;
          default:
            top = rect.bottom + window.scrollY + tooltipOffset;
            left = rect.left + window.scrollX + rect.width / 2 - cardWidth / 2;
        }
        
        // Garantir que o card fique dentro da viewport
        const padding = 20;
        const viewport = {
          width: window.innerWidth,
          height: window.innerHeight,
          scrollY: window.scrollY
        };
        
        // Ajustar horizontalmente
        if (left < padding) left = padding;
        if (left + cardWidth > viewport.width - padding) {
          left = viewport.width - cardWidth - padding;
        }
        
        // Ajustar verticalmente considerando scroll
        const minTop = viewport.scrollY + padding;
        const maxTop = viewport.scrollY + viewport.height - cardHeight - padding;
        
        if (top < minTop) top = minTop;
        if (top > maxTop) top = maxTop;
        
        // Garantir que o card não fique fora da tela
        if (left < 0) left = padding;
        if (left + cardWidth > window.innerWidth) {
          left = window.innerWidth - cardWidth - padding;
        }
        
        setPosition({ top, left });
        
        // Enhanced spotlight effect
        if (currentStepData.spotlight) {
          try {
            createSpotlight(element);
            
            // Pulse effect on target element
            element.style.position = 'relative';
            element.style.zIndex = '9999';
            element.style.animation = 'pulse 2s infinite';
            element.style.boxShadow = `
              0 0 0 4px hsl(var(--primary) / 0.6),
              0 0 0 8px hsl(var(--primary) / 0.3),
              0 0 20px hsl(var(--primary) / 0.4)
            `;
            element.style.borderRadius = '12px';
            element.style.transition = 'all 0.3s ease';
          } catch (error) {
            console.error('Error applying spotlight effect:', error);
          }
        }
        
        // Aumentar o tempo de espera para garantir que a transição seja concluída
        setTimeout(() => setIsTransitioning(false), 500);
      }, 400);
    } else {
      console.warn(`Element with selector "${currentStepData.target}" not found`);
      // Se o elemento não for encontrado, posicionar o card no centro da tela
      setPosition({ 
        top: window.innerHeight / 2 - 200, 
        left: window.innerWidth / 2 - 200 
      });
      setTimeout(() => setIsTransitioning(false), 300);
    }

    return () => {
      removeSpotlight();
      if (element && currentStepData?.spotlight) {
        try {
          element.style.position = '';
          element.style.zIndex = '';
          element.style.boxShadow = '';
          element.style.borderRadius = '';
          element.style.transition = '';
          element.style.animation = '';
        } catch (error) {
          console.error('Error removing spotlight effect:', error);
        }
      }
    };
  }, [currentStep, isOpen, currentStepData]);

  const nextStep = () => {
    if (currentStepData.action) {
      currentStepData.action();
    }
    
    if (isLastStep) {
      onComplete();
      onClose();
    } else {
      setCurrentStep(prev => prev + 1);
    }
  };

  const prevStep = () => {
    if (!isFirstStep) {
      setCurrentStep(prev => prev - 1);
    }
  };

  const skipTour = () => {
    removeSpotlight();
    onClose();
  };

  const goToStep = (stepIndex: number) => {
    setCurrentStep(stepIndex);
  };

  if (!isOpen) return null;

  return (
    <>
      {/* Enhanced Backdrop */}
      <motion.div 
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        exit={{ opacity: 0 }}
        className="fixed inset-0 bg-gradient-to-br from-black/60 to-black/40 backdrop-blur-[2px] z-40" 
      />

      {/* Tour Card */}
      <AnimatePresence mode="wait">
        <motion.div
          key={currentStep}
          ref={cardRef}
          initial={{ 
            opacity: 0, 
            scale: 0.9, 
            y: 20,
            rotateX: -10
          }}
          animate={{ 
            opacity: 1, 
            scale: 1, 
            y: 0,
            rotateX: 0
          }}
          exit={{ 
            opacity: 0, 
            scale: 0.95, 
            y: -10,
            rotateX: 5
          }}
          transition={{ 
            duration: 0.3,
            type: "spring",
            damping: 25,
            stiffness: 300
          }}
          className="fixed z-50 tour-card"
          style={{
            top: `${position.top}px`,
            left: `${position.left}px`,
            transform: currentStepData.target ? 'none' : 'translate(-50%, -50%)'
          }}
        >
          <Card className={cn(
            "w-96 shadow-2xl backdrop-blur-md border-2 transition-all duration-300",
            typeStyles[currentStepData?.type || 'default'],
            isTransitioning && "scale-95 opacity-75"
          )}>
            {/* Progress Bar */}
            <div className="absolute top-0 left-0 right-0 h-1 bg-muted/30 rounded-t-lg overflow-hidden">
              <motion.div
                className="h-full bg-gradient-to-r from-primary to-primary/80"
                initial={{ width: 0 }}
                animate={{ width: `${progress}%` }}
                transition={{ duration: 0.5, ease: "easeOut" }}
              />
            </div>

            <CardHeader className="pb-4 pt-6">
              <div className="flex items-center justify-between mb-3">
                <div className="flex items-center gap-3">
                  <motion.div
                    initial={{ scale: 0, rotate: -180 }}
                    animate={{ scale: 1, rotate: 0 }}
                    transition={{ delay: 0.2, type: "spring" }}
                    className={cn(
                      "p-2 rounded-full",
                      currentStepData?.type === 'highlight' && "bg-yellow-100 text-yellow-600",
                      currentStepData?.type === 'success' && "bg-green-100 text-green-600",
                      currentStepData?.type === 'feature' && "bg-blue-100 text-blue-600",
                      (!currentStepData?.type || currentStepData?.type === 'default') && "bg-primary/10 text-primary"
                    )}
                  >
                    <StepIcon className="h-5 w-5" />
                  </motion.div>
                  
                  <div className="flex items-center gap-2">
                    <Badge 
                      variant="secondary" 
                      className="text-xs font-medium px-2 py-1"
                    >
                      {currentStep + 1} de {steps.length}
                    </Badge>
                  </div>
                </div>
                
                <Button
                  variant="ghost"
                  size="sm"
                  onClick={skipTour}
                  className="h-8 w-8 p-0 hover:bg-destructive/10 hover:text-destructive transition-colors"
                >
                  <X className="h-4 w-4" />
                </Button>
              </div>

              {/* Interactive Progress Dots */}
              <div className="flex gap-1 mb-4">
                {steps.map((_, index) => (
                  <motion.button
                    key={index}
                    onClick={() => goToStep(index)}
                    whileHover={{ scale: 1.2 }}
                    whileTap={{ scale: 0.9 }}
                    className={cn(
                      "w-3 h-3 rounded-full transition-all duration-300 cursor-pointer",
                      index <= currentStep 
                        ? "bg-primary shadow-lg shadow-primary/30" 
                        : "bg-muted hover:bg-muted-foreground/30",
                      index === currentStep && "ring-2 ring-primary/50 ring-offset-2"
                    )}
                  />
                ))}
              </div>
              
              <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: 0.1 }}
              >
                <CardTitle className="flex items-center gap-2 text-xl font-bold">
                  {currentStepData.title}
                </CardTitle>
                
                <CardDescription className="mt-2 text-base leading-relaxed">
                  {currentStepData.description}
                </CardDescription>
              </motion.div>
            </CardHeader>
            
            <CardContent className="space-y-4">
              {currentStepData.content && (
                <motion.div
                  initial={{ opacity: 0, scale: 0.95 }}
                  animate={{ opacity: 1, scale: 1 }}
                  transition={{ delay: 0.2 }}
                  className="p-4 bg-gradient-to-br from-muted/50 to-muted/30 rounded-xl border border-border/50"
                >
                  {currentStepData.content}
                </motion.div>
              )}
              
              <motion.div 
                className="flex items-center justify-between pt-2"
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: 0.3 }}
              >
                <Button
                  variant="ghost"
                  size="sm"
                  onClick={prevStep}
                  disabled={isFirstStep}
                  className="flex items-center gap-2 hover:bg-muted/60 transition-colors"
                >
                  <ArrowLeft className="h-4 w-4" />
                  Anterior
                </Button>
                
                <div className="flex gap-2">
                  <Button
                    variant="ghost"
                    size="sm"
                    onClick={skipTour}
                    className="flex items-center gap-2 hover:bg-muted/60 transition-colors"
                  >
                    <SkipForward className="h-4 w-4" />
                    Pular
                  </Button>
                  
                  <Button
                    size="sm"
                    onClick={nextStep}
                    className={cn(
                      "flex items-center gap-2 font-medium shadow-lg transition-all",
                      "hover:shadow-xl hover:scale-105",
                      isLastStep && "bg-green-600 hover:bg-green-700 text-white"
                    )}
                  >
                    {isLastStep ? (
                      <>
                        <CheckCircle2 className="h-4 w-4" />
                        Finalizar
                      </>
                    ) : (
                      <>
                        Próximo
                        <ArrowRight className="h-4 w-4" />
                      </>
                    )}
                  </Button>
                </div>
              </motion.div>
            </CardContent>
          </Card>
        </motion.div>
      </AnimatePresence>
    </>
  );
};

// Hook para gerenciar tours
export const useTour = (tourName: string) => {
  const [isOpen, setIsOpen] = useState(false);
  
  useEffect(() => {
    const hasSeenTour = localStorage.getItem(`tour-${tourName}-completed`);
    if (!hasSeenTour) {
      // Iniciar tour imediatamente sem delay
      setIsOpen(true);
    }
  }, [tourName]);

  const startTour = () => setIsOpen(true);
  const closeTour = () => setIsOpen(false);
  const completeTour = () => {
    localStorage.setItem(`tour-${tourName}-completed`, 'true');
    setIsOpen(false);
  };

  const restartTour = () => {
    localStorage.removeItem(`tour-${tourName}-completed`);
    setIsOpen(true);
  };

  return {
    isOpen,
    startTour,
    closeTour,
    completeTour,
    restartTour
  };
};