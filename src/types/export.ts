
export interface ChartData {
  labels: string[];
  datasets: Array<{
    label: string;
    data: number[];
    backgroundColor?: string | string[];
    borderColor?: string;
  }>;
}

export interface ExportData {
  calculations: any[];
  marketplaceData?: any;
  period?: string;
  filters?: any;
  charts?: {
    trends: ChartData;
    categories: ChartData;
    volume: ChartData;
  };
  summary?: {
    totalCalculations: number;
    avgMargin: number;
    avgSellingPrice: number;
    totalRevenue: number;
    periodLabel: string;
  };
}

export interface ScheduleOptions {
  frequency: 'daily' | 'weekly' | 'monthly';
  time: string;
  emails: string[];
  format: 'pdf' | 'excel' | 'csv';
  enabled: boolean;
}

export interface ScheduledReport {
  id: string;
  reportName: string;
  frequency: 'daily' | 'weekly' | 'monthly';
  time: string;
  emails: string[];
  format: 'pdf' | 'excel' | 'csv';
  enabled: boolean;
  data: ExportData;
  createdAt: Date;
  nextExecution: Date;
}
