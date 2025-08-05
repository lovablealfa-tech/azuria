
import { useCallback } from 'react';

export const usePageTracking = (trackEvent: Function) => {
  const trackPageView = useCallback((pageName: string, pageTitle?: string) => {
    trackEvent(
      'page_view',
      'navigation',
      'view',
      pageName,
      undefined,
      {
        page_name: pageName,
        page_title: pageTitle,
        referrer: document.referrer
      }
    );
  }, [trackEvent]);

  return { trackPageView };
};
