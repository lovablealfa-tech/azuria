
export function parseInputValue(value: string | null | undefined): number {
  if (!value || typeof value !== 'string') return 0;
  
  // Remove currency symbols and extra spaces
  let sanitized = value.replace(/[R$\s]/g, '');
  
  // Handle Brazilian number format (1.000,50)
  if (sanitized.includes('.') && sanitized.includes(',')) {
    // Remove thousand separators (dots) and replace decimal comma with dot
    sanitized = sanitized.replace(/\./g, '').replace(',', '.');
  } else if (sanitized.includes(',') && !sanitized.includes('.')) {
    // Only comma present, treat as decimal separator
    sanitized = sanitized.replace(',', '.');
  }
  // If only dots present, assume US format (already correct)
  
  const result = parseFloat(sanitized);
  return isNaN(result) ? 0 : result;
}
