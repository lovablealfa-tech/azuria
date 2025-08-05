import { describe, it, expect, vi } from 'vitest'
import { render, screen } from '@testing-library/react'
import AnalyticsDashboard from '@/components/analytics/AnalyticsDashboard'

// Mock dos hooks
vi.mock('@/hooks/useAnalytics', () => ({
  useAnalytics: () => ({
    isLoading: false,
    data: {
      totalCalculations: 1250,
      totalUsers: 89,
      conversionRate: 12.5,
      avgMargin: 23.8
    }
  })
}))

vi.mock('recharts', () => ({
  ResponsiveContainer: ({ children }: { children: React.ReactNode }) => <div data-testid="chart-container">{children}</div>,
  LineChart: ({ children }: { children: React.ReactNode }) => <div data-testid="line-chart">{children}</div>,
  Line: () => <div data-testid="line" />,
  XAxis: () => <div data-testid="x-axis" />,
  YAxis: () => <div data-testid="y-axis" />,
  CartesianGrid: () => <div data-testid="cartesian-grid" />,
  Tooltip: () => <div data-testid="tooltip" />,
}))

describe('AnalyticsDashboard', () => {
  it('should render the analytics dashboard', () => {
    render(<AnalyticsDashboard />)
    
    expect(screen.getByText('Dashboard Analytics')).toBeInTheDocument()
    expect(screen.getByText('Visão geral das métricas da plataforma')).toBeInTheDocument()
  })

  it('should display key metrics', () => {
    render(<AnalyticsDashboard />)
    
    expect(screen.getByText('Total de Cálculos')).toBeInTheDocument()
    expect(screen.getByText('1,250')).toBeInTheDocument()
    expect(screen.getByText('Usuários Ativos')).toBeInTheDocument()
    expect(screen.getByText('89')).toBeInTheDocument()
  })

  it('should render charts', () => {
    render(<AnalyticsDashboard />)
    
    expect(screen.getByTestId('chart-container')).toBeInTheDocument()
    expect(screen.getByTestId('line-chart')).toBeInTheDocument()
  })

  it('should show proper metric formatting', () => {
    render(<AnalyticsDashboard />)
    
    expect(screen.getByText('12.5%')).toBeInTheDocument() // conversion rate
    expect(screen.getByText('23.8%')).toBeInTheDocument() // avg margin
  })
})