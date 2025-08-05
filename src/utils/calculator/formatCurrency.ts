
export function formatCurrency(value: number): string {
  const isNegative = value < 0;
  const absValue = Math.abs(value);
  
  // Convert to string with 2 decimal places
  const fixed = absValue.toFixed(2);
  
  // Split into integer and decimal parts
  const [integerPart, decimalPart] = fixed.split('.');
  
  // Add thousand separators (dots)
  const formattedInteger = integerPart.replace(/\B(?=(\d{3})+(?!\d))/g, '.');
  
  // Combine with comma as decimal separator
  const formatted = `${formattedInteger},${decimalPart}`;
  
  // Add currency symbol and handle negative values
  return isNegative ? `-R$ ${formatted}` : `R$ ${formatted}`;
}
