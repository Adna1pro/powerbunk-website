// Mirrors the checks in src/app/api/register/route.ts so users see errors before the request.

export function validateFullName(name: string): string | null {
  const trimmed = (name || "").trim();
  if (!trimmed) return "Enter your name.";
  if (trimmed.length < 2 || trimmed.length > 100 || !/^[\p{L}][\p{L}\p{M} .'-]*$/u.test(trimmed)) {
    return "Enter a valid name, using letters only.";
  }
  return null;
}

/** Strips spaces, dashes, a leading +91/91 or 0, so "+91 98400 12345" becomes "9840012345". */
export function normalizeMobile(phone: string): string {
  const digits = (phone || "").replace(/\D/g, "");
  if (digits.length === 12 && digits.startsWith("91")) return digits.slice(2);
  if (digits.length === 11 && digits.startsWith("0")) return digits.slice(1);
  return digits;
}

export function validateIndianMobile(mobile: string): string | null {
  if (!mobile) return "Enter your mobile number.";
  return /^[6-9]\d{9}$/.test(mobile) ? null : "Enter a valid 10-digit mobile number.";
}
