"use client";

import React, { useState } from "react";
import Link from "next/link";
import { Navbar } from "@/components/layout/Navbar";
import { Footer } from "@/components/layout/Footer";
import { EarlyAccessModal } from "@/components/modals/EarlyAccessModal";
import { HostInterestModal } from "@/components/modals/HostInterestModal";
import { FileText, Mail, ArrowLeft } from "lucide-react";

export default function TermsPage() {
  const [isEarlyAccessOpen, setIsEarlyAccessOpen] = useState(false);
  const [isHostInterestOpen, setIsHostInterestOpen] = useState(false);

  return (
    <div className="min-h-screen flex flex-col bg-white">
      <Navbar
        onOpenEarlyAccess={() => setIsEarlyAccessOpen(true)}
        onOpenHostInterest={() => setIsHostInterestOpen(true)}
      />

      <main className="flex-1 max-w-4xl mx-auto px-6 sm:px-8 pt-32 pb-20 text-[#64748B]">
        <Link
          href="/"
          className="inline-flex items-center gap-2 text-sm font-semibold text-[#FF7900] hover:underline mb-8"
        >
          <ArrowLeft className="w-4 h-4" />
          <span>Back to Home</span>
        </Link>

        <div className="mb-8">
          <span className="text-xs font-bold tracking-widest text-[#FF7900] uppercase bg-[#FFF3E8] border border-[#FFE0C2] px-3.5 py-1 rounded-full">
            TERMS & CONDITIONS
          </span>
          <h1 className="text-3xl sm:text-5xl font-extrabold font-heading text-[#10143F] mt-4 mb-3 tracking-tight">
            Terms of Service
          </h1>
          <p className="text-xs sm:text-sm text-gray-400 font-mono">
            Last updated: November 2026 • PowerBunk, Tamil Nadu, India
          </p>
        </div>

        <div className="space-y-8 text-base leading-relaxed bg-[#FFF3E8]/20 p-8 sm:p-10 rounded-3xl border border-gray-100">
          <section className="space-y-3">
            <h2 className="text-xl font-bold font-heading text-[#10143F] flex items-center gap-2">
              <FileText className="w-5 h-5 text-[#FF7900]" />
              <span>1. Acceptance of Terms</span>
            </h2>
            <p>
              By accessing and using the PowerBunk platform, website, or community registration tools, you agree to comply with and be bound by these Terms of Service. If you do not agree with any portion of these terms, please refrain from using our services.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold font-heading text-[#10143F]">
              2. Host Responsibilities & Electrical Safety
            </h2>
            <p>
              Charger hosts agree to ensure that their listed electrical outlets, wallbox chargers, or commercial units conform to Indian standard electrical safety regulations (such as proper grounding, MCB protection, and rated capacity). PowerBunk provides matchmaking, discovery, and verified routing services.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold font-heading text-[#10143F]">
              3. Phased Rollout in Tamil Nadu
            </h2>
            <p>
              PowerBunk is launching in initial operational corridors across Tamil Nadu. Features, verified listings, and mobile application access will be granted in rolling cohorts.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold font-heading text-[#10143F]">
              4. Code of Conduct & Vehicle Charging
            </h2>
            <p>
              Drivers using shared residential or commercial host locations must treat host properties with care, adhere to designated parking boundaries, and disconnect responsibly when charging has concluded.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold font-heading text-[#10143F] flex items-center gap-2">
              <Mail className="w-5 h-5 text-[#8522E8]" />
              <span>5. Legal Inquiries</span>
            </h2>
            <p>
              For legal questions, partnerships, or host agreements, reach out to our team at:{" "}
              <a
                href="mailto:powerbunk@gmail.com"
                className="text-[#FF7900] font-semibold underline"
              >
                powerbunk@gmail.com
              </a>.
            </p>
          </section>
        </div>
      </main>

      <Footer
        onOpenEarlyAccess={() => setIsEarlyAccessOpen(true)}
        onOpenHostInterest={() => setIsHostInterestOpen(true)}
      />

      <EarlyAccessModal
        isOpen={isEarlyAccessOpen}
        onClose={() => setIsEarlyAccessOpen(false)}
      />
      <HostInterestModal
        isOpen={isHostInterestOpen}
        onClose={() => setIsHostInterestOpen(false)}
      />
    </div>
  );
}
