"use client";

import React, { useState } from "react";
import Link from "next/link";
import { Navbar } from "@/components/layout/Navbar";
import { Footer } from "@/components/layout/Footer";
import { EarlyAccessModal } from "@/components/modals/EarlyAccessModal";
import { HostInterestModal } from "@/components/modals/HostInterestModal";
import { ShieldCheck, Mail, ArrowLeft } from "lucide-react";

export default function PrivacyPage() {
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
          <span className="text-xs font-bold tracking-widest text-[#8522E8] uppercase bg-[#F8F2FF] border border-[#E9D5FF] px-3.5 py-1 rounded-full">
            LEGAL POLICY
          </span>
          <h1 className="text-3xl sm:text-5xl font-extrabold font-heading text-[#10143F] mt-4 mb-3 tracking-tight">
            Privacy Policy
          </h1>
          <p className="text-xs sm:text-sm text-gray-400 font-mono">
            Last updated: November 2026 • PowerBunk, Tamil Nadu, India
          </p>
        </div>

        <div className="space-y-8 text-base leading-relaxed bg-[#F8F2FF]/20 p-8 sm:p-10 rounded-3xl border border-gray-100">
          <section className="space-y-3">
            <h2 className="text-xl font-bold font-heading text-[#10143F] flex items-center gap-2">
              <ShieldCheck className="w-5 h-5 text-[#FF7900]" />
              <span>1. Introduction & Overview</span>
            </h2>
            <p>
              PowerBunk (&quot;we&quot;, &quot;our&quot;, or &quot;us&quot;) is committed to respecting and protecting your privacy. This Privacy Policy details how we collect, use, and safeguard personal information when you access our EV charging aggregator platform and charger-sharing ecosystem, starting in Tamil Nadu.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold font-heading text-[#10143F]">
              2. Information We Collect
            </h2>
            <p>
              When you submit early access inquiries or register interest as a charger host, we collect your full name, 10-digit mobile contact number, and consent preferences. When utilizing discovery features, approximate location coordinates are used to display relevant nearby EV charging stations and hosts.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold font-heading text-[#10143F]">
              3. Use of Personal Information
            </h2>
            <p>
              We use your contact details solely to send priority early access invites, onboard verified charging hosts, provide support, and improve the reliability of EV infrastructure in Tamil Nadu. We never sell, rent, or trade your personal data to third-party marketing companies.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold font-heading text-[#10143F]">
              4. Data Security & Storage
            </h2>
            <p>
              We implement industry-standard encryption and operational safeguards to keep your personal records protected from unauthorized access, disclosure, or misuse.
            </p>
          </section>

          <section className="space-y-3">
            <h2 className="text-xl font-bold font-heading text-[#10143F] flex items-center gap-2">
              <Mail className="w-5 h-5 text-[#8522E8]" />
              <span>5. Contact Our Privacy Team</span>
            </h2>
            <p>
              If you have any questions or requests concerning your privacy rights, please contact our data team at:{" "}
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
