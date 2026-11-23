/**
 * Temporary OTP generation and validation helpers.
 * Kept separate from UI components for clean future integration
 * with authentication providers and SMS delivery services.
 */

export function generateTemporaryOtp(): string {
  // Generates a random 6-digit code between 100000 and 999999
  return Math.floor(100000 + Math.random() * 900000).toString();
}

export function verifyTemporaryOtp(enteredOtp: string, expectedOtp: string): boolean {
  if (!enteredOtp || !expectedOtp) return false;
  return enteredOtp.trim() === expectedOtp.trim();
}

