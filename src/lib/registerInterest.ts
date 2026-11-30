export type RegistrationType = "early_access" | "host";
export type HostType = "Individual" | "Commercial";

interface RegistrationData {
  name: string;
  mobile: string;
  type: RegistrationType;
  hostType?: HostType;
  consent: boolean;
}

export async function registerInterest(data: RegistrationData) {
  const response = await fetch("/api/register", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify(data),
  });

  let result: {
    success?: boolean;
    error?: string;
  };

  try {
    result = await response.json();
  } catch {
    throw new Error("Server response was invalid. Please try again.");
  }

  if (!response.ok || result.success !== true) {
    throw new Error(
      result.error || "Registration failed. Please try again."
    );
  }

  return result;
}