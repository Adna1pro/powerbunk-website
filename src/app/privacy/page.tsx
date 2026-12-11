import type { Metadata } from "next";
import { LegalPage, contactLink } from "@/components/LegalPage";

export const metadata: Metadata = { title: "Privacy Policy | PowerBunk" };

export default function PrivacyPage() {
  return (
    <LegalPage
      title="Privacy Policy"
      sections={[
        [
          "Introduction",
          'PowerBunk ("we", "our", or "us") is committed to respecting and protecting your privacy. This Privacy Policy details how we collect, use, and safeguard personal information when you access our EV charging aggregator platform and charger-sharing ecosystem, starting in Tamil Nadu.',
        ],
        [
          "Information we collect",
          "When you submit early access inquiries or register interest as a charger host, we collect your full name, 10-digit mobile contact number, and consent preferences. When utilizing discovery features, approximate location coordinates are used to display relevant nearby EV charging stations and hosts.",
        ],
        [
          "How we use it",
          "We use your contact details solely to send priority early access invites, onboard verified charging hosts, provide support, and improve the reliability of EV infrastructure in Tamil Nadu. We never sell, rent, or trade your personal data to third-party marketing companies.",
        ],
        [
          "Data security and storage",
          "We implement industry-standard encryption and operational safeguards to keep your personal records protected from unauthorized access, disclosure, or misuse.",
        ],
        [
          "Contact",
          <>If you have any questions or requests concerning your privacy rights, please contact our data team at {contactLink}.</>,
        ],
      ]}
    />
  );
}
