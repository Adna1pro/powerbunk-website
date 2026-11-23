"use client";

import React, { useState } from "react";
import { ChevronDown } from "lucide-react";

interface FAQItem {
  q: string;
  a: string;
}

const FAQS: FAQItem[] = [
  {
    q: "What is PowerBunk?",
    a: "PowerBunk is an EV charging discovery and community hosting platform designed to make electric mobility effortless and connected, starting across Tamil Nadu.",
  },
  {
    q: "How does PowerBunk work?",
    a: "Drivers can discover verified charging points and community host locations along their journey. Property owners and businesses can list their charging facilities to support EV travelers and earn income.",
  },
  {
    q: "Can I be both a driver and a host?",
    a: "Yes. With PowerBunk, you can discover charging points while on the road and share your home socket or dedicated EV charger when it is available.",
  },
  {
    q: "Who can become a host?",
    a: "Both individuals (homeowners, residential apartment parking) and commercial businesses (hotels, restaurants, retail shops) with parking space can become hosts.",
  },
  {
    q: "Can I share a standard home socket?",
    a: "Yes. You can list a heavy-duty 15A/16A home socket or a dedicated AC wallbox EV charger.",
  },
  {
    q: "Where is PowerBunk launching?",
    a: "PowerBunk is launching initially across Tamil Nadu, connecting major cities, towns, and highway travel corridors.",
  },
  {
    q: "When will the Android app be available?",
    a: "The Android application is currently undergoing closed testing and will be officially available on Google Play Store soon for Tamil Nadu.",
  },
];

export const FAQ: React.FC = () => {
  const [openIndex, setOpenIndex] = useState<number | null>(0);

  const toggle = (idx: number) => {
    setOpenIndex(openIndex === idx ? null : idx);
  };

  return (
    <section id="faq" className="py-20 sm:py-28 bg-white">
      <div className="max-w-4xl mx-auto px-6 sm:px-8">
        {/* Section Heading (42-52px) */}
        <div className="text-center mb-12 sm:mb-16">
          <span className="text-xs font-bold tracking-widest text-[#0066FF] uppercase bg-blue-50 px-4 py-1.5 rounded-full inline-block mb-3.5 border border-blue-100">
            Common Inquiries
          </span>
          <h2 className="text-3xl sm:text-4xl lg:text-5xl font-bold font-heading text-[#0B1F44] tracking-tight">
            Questions? Answered.
          </h2>
        </div>

        {/* Minimal Accordion List (19-21px questions, 17-18px answers) */}
        <div className="space-y-4">
          {FAQS.map((item, idx) => {
            const isOpen = openIndex === idx;
            return (
              <div
                key={idx}
                className="rounded-2xl border border-gray-100 overflow-hidden transition-all bg-white hover:border-gray-200 shadow-sm"
              >
                <button
                  onClick={() => toggle(idx)}
                  className="w-full flex items-center justify-between p-6 sm:p-7 text-left transition-colors"
                  aria-expanded={isOpen}
                >
                  <span className="text-lg sm:text-[20px] font-bold font-heading text-[#0B1F44] pr-4 leading-snug">
                    {item.q}
                  </span>
                  <div
                    className={`w-9 h-9 rounded-full bg-[#F1F5FF] flex items-center justify-center shrink-0 text-gray-500 transition-transform duration-200 ${
                      isOpen ? "rotate-180 bg-blue-50 text-[#0066FF]" : ""
                    }`}
                  >
                    <ChevronDown className="w-5 h-5" />
                  </div>
                </button>

                {isOpen && (
                  <div className="px-6 pb-7 sm:px-7 sm:pb-7 pt-0 text-[17px] sm:text-[18px] text-gray-600 leading-relaxed border-t border-gray-100 font-sans">
                    <p className="pt-4">{item.a}</p>
                  </div>
                )}
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
};
