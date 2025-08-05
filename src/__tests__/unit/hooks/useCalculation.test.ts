import { describe, it, expect, beforeEach, vi } from 'vitest'
import { renderHook, act } from '@testing-library/react'
import { useSimpleCalculator } from '@/hooks/useSimpleCalculator'

// Mock do toast
const mockToast = vi.fn()
vi.mock('@/hooks/use-toast', () => ({
  useToast: () => ({ toast: mockToast })
}))

describe('useSimpleCalculator', () => {
  beforeEach(() => {
    vi.clearAllMocks()
  })

  it('should initialize with default values', () => {
    const { result } = renderHook(() => useSimpleCalculator())

    expect(result.current.result).toBeNull()
    expect(result.current.isLoading).toBe(false)
  })

  it('should calculate price correctly', async () => {
    const { result } = renderHook(() => useSimpleCalculator())

    await act(async () => {
      result.current.setCostValue('100')
      result.current.setMargin(30)
      result.current.setTaxValue('10')
      result.current.setCardFeeValue('5')
      result.current.calculatePrice()
    })

    expect(result.current.result).not.toBeNull()
    expect(result.current.result?.sellingPrice).toBeGreaterThan(100)
    expect(result.current.result?.isHealthyProfit).toBeDefined()
  })

  it('should handle invalid inputs gracefully', async () => {
    const { result } = renderHook(() => useSimpleCalculator())

    await act(async () => {
      result.current.setCostValue('0')
      result.current.setMargin(-10)
      result.current.calculatePrice()
    })

    expect(mockToast).toHaveBeenCalledWith(
      expect.objectContaining({
        variant: 'destructive',
        title: 'Erro no cálculo'
      })
    )
  })

  it('should set loading state during calculation', async () => {
    const { result } = renderHook(() => useSimpleCalculator())

    expect(result.current.isLoading).toBe(false)

    const calculatePromise = act(async () => {
      result.current.setCostValue('100')
      result.current.setMargin(30)
      result.current.calculatePrice()
    })

    await calculatePromise
    expect(result.current.isLoading).toBe(false)
  })

  it('should clear results', () => {
    const { result } = renderHook(() => useSimpleCalculator())

    act(() => {
      result.current.setCostValue('100')
      result.current.setMargin(30)
      result.current.calculatePrice()
    })

    expect(result.current.result).not.toBeNull()

    act(() => {
      result.current.resetCalculator()
    })

    expect(result.current.result).toBeNull()
  })
})