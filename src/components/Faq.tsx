import { Plus } from "lucide-react";

const FAQS = [
  [
    "What is PowerBunk?",
    "One app for EV charging. It puts 10,000+ chargers across India on one map, shows which are free right now, and lets anyone with a charger share it and earn.",
  ],
  [
    "When can I download the app?",
    "Soon, on Android and iOS. We're launching first in Tamil Nadu. Get early access and we'll let you know as soon as it's ready.",
  ],
  [
    "Which vehicles does it work for?",
    "Cars, bikes, scooters, autos and buses. Add your EV and the map shows only chargers with a plug that fits.",
  ],
  [
    "What can I list as a host?",
    "A 15A or 16A home socket, an AC wallbox (3.3, 7.2, 11 or 22 kW), or a DC fast charger at a commercial site. Our team checks every charger before it goes live.",
  ],
  [
    "How do hosts get paid?",
    "Drivers pay you for each charge. Your host dashboard shows your requests, views and what you've earned this month.",
  ],
  [
    "Is PowerBunk only for Tamil Nadu?",
    "The charger map covers India. We're starting with drivers and hosts in Tamil Nadu, then opening up more states.",
  ],
];

export function Faq() {
  return (
    <section id="faq" className="py-24 lg:py-36">
      <div className="wrap grid gap-12 lg:grid-cols-[minmax(0,1fr)_minmax(0,1.25fr)] lg:gap-16">
        <div>
          <h2 className="display max-w-[9ch] text-[clamp(2.75rem,5vw,4.25rem)]">Questions, answered.</h2>
          <p className="mt-6 text-graphite">
            Something else? Write to{" "}
            <a href="mailto:powerbunk@gmail.com" className="font-semibold text-ink underline underline-offset-4">
              powerbunk@gmail.com
            </a>
          </p>
        </div>
        <div className="border-t border-ink">
          {FAQS.map(([q, a]) => (
            <details key={q} className="group border-b border-line">
              <summary className="flex cursor-pointer list-none items-center justify-between gap-6 py-6 text-lg font-semibold sm:text-xl">
                {q}
                <Plus size={22} className="shrink-0 transition-transform duration-300 group-open:rotate-45" aria-hidden />
              </summary>
              <p className="-mt-1 max-w-[60ch] pb-7 text-graphite">{a}</p>
            </details>
          ))}
        </div>
      </div>
    </section>
  );
}
