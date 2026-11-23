"use client";

import React, { useState } from "react";
import { ChevronDown, Zap } from "lucide-react";
import { SectionHeading } from "@/components/ui/SectionHeading";

interface FAQItem {
  question: string;
  answer: string;
}

const FAQS: FAQItem[] = [
  {
    question: "What is PowerBunk?",
    answer:
      "PowerBunk is an EV charging aggregator platform designed to help drivers discover available charging points across India, starting in Tamil Nadu. It also allows homeowners and businesses to list their chargers and earn money.",
  },
  {
    question: "How does charger sharing work?",
    answer:
      "If you have an EV charger or a suitable high-power plug point at your home or business, you can register as a host. Other EV drivers can find your charger on the PowerBunk app, book a session, charge their vehicle, and pay you through the platform.",
  },
  {
    question: "Is PowerBunk available across India?",
    answer:
      "We are starting our rollout in Tamil Nadu, to ensure high service quality, verified hosts, and reliable network coverage. Expansion to other cities and highway corridors will follow shortly.",
  },
  {
    question: "How do I become a host?",
    answer:
      "Click the 'Become a Host' button on our website or within the app, enter your name and phone number to register your interest. Our team will verify your charger specifications and help you onboard smoothly.",
  },
  {
    question: "What types of chargers can I list as a host?",
    answer:
      "You can list standard 15A/16A home sockets, Level 2 AC wallbox chargers (3.3 kW, 7.2 kW, 11 kW, 22 kW), or DC fast chargers if installed at commercial premises.",
  },
  {
    question: "How do drivers pay for charging?",
    answer:
      "Drivers pay securely through the PowerBunk mobile app using UPI, debit/credit cards, or net banking once the charging session is completed or confirmed.",
  },
  {
    question: "When will the mobile app be launched?",
    answer:
      "The PowerBunk mobile app is launching soon for both iOS and Android. You can sign up for Early Access right now on this website to receive priority invite codes.",
  },
];

export const FAQ: React.FC = () => {
  const [openIndex, setOpenIndex] = useState<number | null>(0);

  const toggleFAQ = (index: number) => {
    setOpenIndex((prev) => (prev === index ? null : index));
  };

  return (
    <section id="faq" className="py-20 sm:py-28 bg-[#FFFBF7] scroll-mt-24">
      <div className="max-w-4xl mx-auto px-6 sm:px-8">
        {/* Section Header */}
        <div className="text-center max-w-3xl mx-auto mb-14 sm:mb-16">
          <div className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-full bg-[#FFF0F8] border border-[#FFD5EC] text-xs font-bold tracking-wider uppercase text-[#EC3299] mb-4 shadow-xs">
            <Zap className="w-3.5 h-3.5 fill-[#EC3299]" />
            <span>COMMON INQUIRIES</span>
          </div>

          <h2 className="text-3xl sm:text-4xl lg:text-[48px] font-extrabold font-heading text-[#10143F] tracking-tight leading-[1.15] mb-3">
            Questions? <span className="italic text-[#FF7900]">Answered.</span>
          </h2>

          <p className="text-lg sm:text-[20px] text-[#64748B] font-normal leading-relaxed font-sans max-w-2xl mx-auto">
            Find answers to common questions about discovering chargers and joining as a host.
          </p>
        </div>

        {/* Accordion List */}
        <div className="space-y-4">
          {FAQS.map((item, index) => {
            const isOpen = openIndex === index;
            return (
              <div
                key={index}
                className={`rounded-2xl border transition-all duration-300 overflow-hidden ${
                  isOpen
                    ? "bg-[#F8F2FF]/40 border-[#E9D5FF] shadow-md shadow-[#8522E8]/5"
                    : "bg-white border-gray-100 hover:border-gray-200 shadow-xs"
                }`}
              >
                <button
                  type="button"
                  onClick={() => toggleFAQ(index)}
                  className="w-full px-6 sm:px-8 py-5 sm:py-6 flex items-center justify-between gap-4 text-left font-heading text-lg sm:text-[20px] font-bold text-[#10143F] focus:outline-hidden"
                  aria-expanded={isOpen}
                >
                  <span className="flex-1 pr-2">{item.question}</span>
                  <div
                    className={`w-8 h-8 rounded-full flex items-center justify-center shrink-0 transition-all duration-300 ${
                      isOpen
                        ? "bg-[#8522E8] text-white rotate-180"
                        : "bg-gray-100 text-gray-500 hover:bg-gray-200"
                    }`}
                  >
                    <ChevronDown className="w-5 h-5" />
                  </div>
                </button>

                {isOpen && (
                  <div className="px-6 sm:px-8 pb-6 sm:pb-7 pt-1 text-base sm:text-[17px] text-[#64748B] font-sans leading-relaxed border-t border-[#E9D5FF]/60 animate-in fade-in-50 duration-200">
                    <p>{item.answer}</p>
                  </div>
                )}
              </div>
            );
          })}
        </div>

        {/* Small Bottom Helper Note */}
        <div className="mt-12 text-center">
          <p className="text-sm text-gray-500">
            Have more questions? Reach out directly to our team at{" "}
            <a
              href="mailto:powerbunk@gmail.com"
              className="text-[#FF7900] font-semibold hover:underline"
            >
              powerbunk@gmail.com
            </a>
          </p>
        </div>
      </div>
    </section>
  );
};
