export function isValidIndianMobile(mobile: string): boolean {
  const cleaned = mobile.replace(/[\s\-+]/g, "");
  // Matches 10 digits optionally prefixed by 91 or 0
  const indianRegex = /^(?:91)?[6-9]\d{9}$/;
  return indianRegex.test(cleaned);
}

export function isValidEmail(email: string): boolean {
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(email.trim());
}

export function formatIndianMobile(value: string): string {
  const digits = value.replace(/\D/g, "").slice(0, 10);
  if (digits.length <= 5) return digits;
  return `${digits.slice(0, 5)} ${digits.slice(5)}`;
}

