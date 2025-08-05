
import React, { Suspense, lazy } from "react";
import { Skeleton } from "@/components/ui/skeleton";
import { Card, CardContent } from "@/components/ui/card";

interface LazyComponentLoaderProps {
  importFunc: () => Promise<{ default: React.ComponentType<any> }>;
  fallback?: React.ReactNode;
  children?: React.ReactNode;
}

const DefaultFallback = () => (
  <Card className="w-full">
    <CardContent className="p-6">
      <div className="space-y-4">
        <Skeleton className="h-6 w-3/4" />
        <Skeleton className="h-4 w-full" />
        <Skeleton className="h-4 w-2/3" />
        <div className="grid grid-cols-2 gap-4 mt-6">
          <Skeleton className="h-10" />
          <Skeleton className="h-10" />
        </div>
      </div>
    </CardContent>
  </Card>
);

export const LazyComponentLoader: React.FC<LazyComponentLoaderProps> = ({
  importFunc,
  fallback = <DefaultFallback />,
  children,
  ...props
}) => {
  const LazyComponent = lazy(importFunc);

  return (
    <Suspense fallback={fallback}>
      <LazyComponent {...props}>
        {children}
      </LazyComponent>
    </Suspense>
  );
};

// Specific lazy loaders for heavy components
export const LazyProCalculator = () => (
  <LazyComponentLoader
    importFunc={() => import("@/components/calculators/ProCalculator")}
  />
);

export const LazyAdvancedProCalculator = () => (
  <LazyComponentLoader
    importFunc={() => import("@/components/calculators/AdvancedProCalculator")}
  />
);

export const LazyAnalyticsDashboard = () => (
  <LazyComponentLoader
    importFunc={() => import("@/components/analytics/AnalyticsDashboard")}
  />
);

export const LazyCompetitionAnalysis = () => (
  <LazyComponentLoader
    importFunc={() => import("@/components/analysis/CompetitionAnalysis")}
  />
);

export const LazyBatchCalculator = () => (
  <LazyComponentLoader
    importFunc={() => import("@/components/calculators/BatchCalculator")}
  />
);
