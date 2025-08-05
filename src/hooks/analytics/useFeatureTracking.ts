
import { useCallback } from 'react';

export const useFeatureTracking = (trackEvent: Function) => {
  const trackFeatureUsage = useCallback((feature: string, action: string, metadata?: Record<string, any>) => {
    trackEvent(
      'feature_used',
      'feature',
      action,
      feature,
      undefined,
      {
        feature_name: feature,
        ...metadata
      }
    );
  }, [trackEvent]);

  const trackConversion = useCallback((conversionType: string, value?: number, userType?: string) => {
    trackEvent(
      'conversion',
      'business',
      'convert',
      conversionType,
      value,
      {
        conversion_type: conversionType,
        user_type: userType || 'free'
      }
    );
  }, [trackEvent]);

  const trackError = useCallback((error: Error, context?: string) => {
    trackEvent(
      'error_occurred',
      'error',
      'exception',
      error.name,
      undefined,
      {
        error_message: error.message,
        error_stack: error.stack,
        context,
        user_agent: navigator.userAgent
      }
    );
  }, [trackEvent]);

  return {
    trackFeatureUsage,
    trackConversion,
    trackError
  };
};
