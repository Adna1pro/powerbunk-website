"use client";

import { useEffect, useRef, useState } from "react";
import { Phone, type Shot } from "./Phone";
import { Watermark } from "./Watermark";

const STEPS: (Shot & { title: string; body: string })[] = [
  {
    title: "Search any place.",
    body: "Type an area, a landmark or a charger's name. See what's around it: free ports, speed in kW, plug and distance.",
    src: "/app/search.webp",
    alt: "Search for Adyar showing chargers near Adyar with their speed, plug and distance",
    fit: "contain",
  },
  {
    title: "Sort by what matters right now.",
    body: "Nearest, fastest, cheapest or most free. Show only DC fast chargers that are open now, in two taps.",
    src: "/app/filters.webp",
    alt: "Filters sheet with sort options, plug types and charger speed",
  },
  {
    title: "Car, bike, scooter, auto or bus.",
    body: "Add your EV once. The map then shows only the chargers that fit it.",
    src: "/app/vehicles.webp",
    alt: "Profile screen with My vehicles, charging requests, green impact and host dashboard",
  },
];

export function Drivers() {
  const [active, setActive] = useState(0);
  const steps = useRef<(HTMLLIElement | null)[]>([]);

  useEffect(() => {
    // The step crossing the middle of the viewport drives the sticky phone.
    const io = new IntersectionObserver(
      (entries) => {
        for (const e of entries) if (e.isIntersecting) setActive(Number((e.target as HTMLElement).dataset.i));
      },
      { rootMargin: "-50% 0px -50% 0px" },
    );
    steps.current.forEach((el) => el && io.observe(el));
    return () => io.disconnect();
  }, []);

  return (
    <section id="find-a-charger" className="relative overflow-x-clip py-24 lg:pb-12 lg:pt-36">
      <Watermark className="display -right-6 top-10 text-[clamp(5rem,15vw,13.5rem)] text-mist line-through decoration-[0.07em]">
        range anxiety
      </Watermark>
      <div className="wrap relative">
        <h2 className="display h-display max-w-[13ch]">Charging, minus the guesswork.</h2>

        <div className="mt-14 lg:mt-0 lg:grid lg:grid-cols-2 lg:gap-16">
          <ol>
            {STEPS.map((s, i) => (
              <li
                key={s.src}
                data-i={i}
                ref={(el) => {
                  steps.current[i] = el;
                }}
                className="border-t border-line py-12 first:border-0 lg:flex lg:min-h-[75vh] lg:items-center lg:border-0 lg:py-0"
              >
                <div className={`max-w-[440px] transition-opacity duration-500 ${active === i ? "lg:opacity-100" : "lg:opacity-25"}`}>
                  <h3 className="text-[clamp(1.75rem,3vw,2.6rem)] font-extrabold leading-[1.05] tracking-tight wide">{s.title}</h3>
                  <p className="mt-4 text-lg text-graphite">{s.body}</p>
                </div>
                <div className="mx-auto mt-10 w-[min(68vw,280px)] lg:hidden">
                  <Phone shots={[s]} />
                </div>
              </li>
            ))}
          </ol>

          <div className="hidden lg:block">
            <div className="sticky top-[max(calc(var(--nav-h)+24px),calc(50vh-320px))] mx-auto w-[min(300px,calc((100vh-140px)*0.45))]">
              <Phone shots={STEPS} active={active} />
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
