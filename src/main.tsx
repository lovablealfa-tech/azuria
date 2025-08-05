
import { StrictMode } from 'react';
import React from 'react';
import { createRoot } from 'react-dom/client';
import App from './App.tsx';
import ErrorBoundary from './components/layout/ErrorBoundary.tsx';
import { initWebVitalsReporting } from '@/utils/webVitalsReporter';
import './index.css';
import { SecurityHeaders } from '@/utils/securityHeaders';
import { webVitalsOptimizer } from '@/utils/webVitalsOptimizer';

const container = document.getElementById("root");
if (!container) {
  throw new Error("Root element not found");
}

// Create root instance
const root = createRoot(container);

// Safe initialization function
const initializeApp = () => {
  try {
    root.render(
      <StrictMode>
        <ErrorBoundary>
          <App />
        </ErrorBoundary>
      </StrictMode>
    );
    console.log('✅ App initialized successfully');
    
    // Register Service Worker AFTER app is loaded successfully
    registerServiceWorker();
    
    // Initialize Web Vitals reporting and optimization (only in production)
    if (import.meta.env.PROD) {
      webVitalsOptimizer.initialize();
    }
    initWebVitalsReporting();
  } catch (error) {
    console.error("Failed to render app:", error);
    
    // Simplified fallback UI
    container.innerHTML = `
      <div style="display: flex; align-items: center; justify-content: center; min-height: 100vh; padding: 20px; font-family: system-ui; background: #f8fafc;">
        <div style="text-align: center; max-width: 400px; background: white; padding: 2rem; border-radius: 8px; box-shadow: 0 1px 3px rgba(0,0,0,0.1);">
          <h1 style="color: #ef4444; margin-bottom: 16px; font-size: 24px;">Erro ao Carregar</h1>
          <p style="margin-bottom: 20px; color: #64748b;">Não foi possível inicializar o aplicativo. Tente recarregar a página.</p>
          <button onclick="window.location.reload()" style="padding: 12px 24px; background: #3b82f6; color: white; border: none; border-radius: 6px; cursor: pointer; font-size: 16px;">
            Recarregar Página
          </button>
        </div>
      </div>
    `;
  }
};

// Service Worker registration function
const registerServiceWorker = async () => {
  // Only register in production and if supported
  if (!import.meta.env.PROD || !('serviceWorker' in navigator)) {
    return;
  }

  try {
    // Wait a bit to ensure app is fully loaded
    await new Promise(resolve => setTimeout(resolve, 1000));
    
    const registration = await navigator.serviceWorker.register('/sw.js');
    console.log('✅ Service Worker registered successfully:', registration);
    
    // Listen for updates
    registration.addEventListener('updatefound', () => {
      const newWorker = registration.installing;
      if (newWorker) {
        newWorker.addEventListener('statechange', () => {
          if (newWorker.state === 'installed' && navigator.serviceWorker.controller) {
            console.log('🔄 New version available');
          }
        });
      }
    });
    
  } catch (error) {
    console.warn('Service Worker registration failed:', error);
    // Don't throw - app should work without SW
  }
};

// Initialize production services
import { errorTracker } from '@/services/errorTracking';
import { healthCheck } from '@/services/healthCheck';
import { backupService } from '@/services/backupService';
import { featureFlags } from '@/services/featureFlags';

// Initialize services
errorTracker.initialize();
healthCheck.initialize();
backupService.initialize();
featureFlags.initialize();

// Initialize app immediately if DOM is ready
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initializeApp);
} else {
  initializeApp();
}
