export function validateFullName(name: string): string | null {
  const trimmed = (name || "").trim();
  if (!trimmed) {
    return "Full Name is required.";
  }
  if (trimmed.length < 2) {
    return "Please enter a valid full name.";
  }
  if (!/^[a-zA-Z\s.'-]+$/.test(trimmed)) {
    return "Name can only contain letters and spaces.";
  }
  return null;
}

export function validateIndianMobile(phone: string): string | null {
  const digits = (phone || "").replace(/\D/g, "");
  if (!digits) {
    return "Mobile number is required.";
  }
  if (digits.length === 10 && /^[6-9]\d{9}$/.test(digits)) {
    return null;
  }
  if (digits.length === 12 && digits.startsWith("91") && /^[6-9]\d{9}$/.test(digits.slice(2))) {
    return null;
  }
  return "Please enter a valid 10-digit Indian mobile number.";
}
