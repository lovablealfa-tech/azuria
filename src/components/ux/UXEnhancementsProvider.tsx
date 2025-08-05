import React, { useEffect } from 'react';
import { useKeyboardShortcuts } from '@/hooks/useKeyboardShortcuts';
import { Button } from '@/components/ui/button';
import { Keyboard, Undo2, Redo2 } from 'lucide-react';
import { motion } from 'framer-motion';

interface UXEnhancementsProviderProps {
  children: React.ReactNode;
  showUndoRedo?: boolean;
  onUndo?: () => void;
  onRedo?: () => void;
  canUndo?: boolean;
  canRedo?: boolean;
}

export const UXEnhancementsProvider: React.FC<UXEnhancementsProviderProps> = ({
  children,
  showUndoRedo = false,
  onUndo,
  onRedo,
  canUndo = false,
  canRedo = false
}) => {
  const { showShortcutsHelp } = useKeyboardShortcuts();

  // Adicionar atalhos globais
  useEffect(() => {
    const handleKeyDown = (event: KeyboardEvent) => {
      // Undo/Redo apenas quando disponível
      if (showUndoRedo && onUndo && event.ctrlKey && event.key === 'z' && !event.shiftKey) {
        event.preventDefault();
        if (canUndo) onUndo();
      }
      
      if (showUndoRedo && onRedo && event.ctrlKey && (event.key === 'y' || (event.key === 'z' && event.shiftKey))) {
        event.preventDefault();
        if (canRedo) onRedo();
      }
    };

    document.addEventListener('keydown', handleKeyDown);
    return () => document.removeEventListener('keydown', handleKeyDown);
  }, [showUndoRedo, onUndo, onRedo, canUndo, canRedo]);

  return (
    <div className="relative">
      {children}
      
      {/* Floating Action Buttons para UX */}
      <div className="fixed bottom-6 right-6 z-40 flex flex-col gap-2">
        {/* Undo/Redo Buttons */}
        {showUndoRedo && (
          <motion.div 
            initial={{ scale: 0, opacity: 0 }}
            animate={{ scale: 1, opacity: 1 }}
            className="flex gap-2"
          >
            <Button
              variant="outline"
              size="sm"
              onClick={onUndo}
              disabled={!canUndo}
              className="shadow-lg bg-white/90 backdrop-blur-sm hover:bg-white"
              title="Desfazer (Ctrl+Z)"
            >
              <Undo2 className="h-4 w-4" />
            </Button>
            <Button
              variant="outline"
              size="sm"
              onClick={onRedo}
              disabled={!canRedo}
              className="shadow-lg bg-white/90 backdrop-blur-sm hover:bg-white"
              title="Refazer (Ctrl+Y)"
            >
              <Redo2 className="h-4 w-4" />
            </Button>
          </motion.div>
        )}
        
      </div>
    </div>
  );
};