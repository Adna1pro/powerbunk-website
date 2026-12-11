import type { Metadata } from "next";
import { LegalPage, contactLink } from "@/components/LegalPage";

export const metadata: Metadata = { title: "Terms of Service | PowerBunk" };

export default function TermsPage() {
  return (
    <LegalPage
      title="Terms of Service"
      sections={[
        [
          "Acceptance of terms",
          "By accessing and using the PowerBunk platform, website, or community registration tools, you agree to comply with and be bound by these Terms of Service. If you do not agree with any portion of these terms, please refrain from using our services.",
        ],
        [
          "Host responsibilities and electrical safety",
          "Charger hosts agree to ensure that their listed electrical outlets, wallbox chargers, or commercial units conform to Indian standard electrical safety regulations (such as proper grounding, MCB protection, and rated capacity). PowerBunk provides matchmaking, discovery, and verified routing services.",
        ],
        [
          "Phased rollout in Tamil Nadu",
          "PowerBunk is launching in initial operational corridors across Tamil Nadu. Features, verified listings, and mobile application access will be granted in rolling cohorts.",
        ],
        [
          "Code of conduct and vehicle charging",
          "Drivers using shared residential or commercial host locations must treat host properties with care, adhere to designated parking boundaries, and disconnect responsibly when charging has concluded.",
        ],
        ["Legal inquiries", <>For legal questions, partnerships, or host agreements, reach out to our team at {contactLink}.</>],
      ]}
    />
  );
}
