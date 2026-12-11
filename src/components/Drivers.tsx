"use client";

import { useEffect, useRef, useState } from "react";
import { Phone, type Shot } from "./Phone";
import { Watermark } from "./Watermark";

const STEPS: (Shot & { title: string; body: string })[] = [
  {
    title: "Search any place.",
    body: "Type an area, a landmark or a charger's name. See free ports, speed, plug and distance at a glance.",
    src: "/app/search.webp",
    alt: "Search for Adyar showing chargers near Adyar with their speed, plug and distance",
    fit: "contain",
  },
  {
    title: "Sort by what matters now.",
    body: "Nearest, fastest, cheapest or most free. Show only DC fast chargers that are open now, in two taps.",
    src: "/app/filters.webp",
    alt: "Filters sheet with sort options, plug types and charger speed",
  },
  {
    title: "Set your EV once.",
    body: "Car, bike, scooter, auto or bus. Add your vehicle and the map only shows chargers that fit it.",
    src: "/app/vehicles.webp",
    alt: "Profile screen with My vehicles, charging requests, green impact and host dashboard",
  },
];

// Scroll distance each step stays on screen while the phone is pinned.
const STEP_SCROLL = "75svh";

/**
 * Scroll story: the phone pins in place and its screen changes as the reader scrolls,
 * on phones and laptops alike. The bars show progress and jump to a step when tapped.
 */
export function Drivers() {
  const track = useRef<HTMLDivElement>(null);
  const [progress, setProgress] = useState(0); // 0..1 across all steps
  const active = Math.min(STEPS.length - 1, Math.floor(progress * STEPS.length));

  const geometry = () => {
    const el = track.current!;
    const navH = parseFloat(getComputedStyle(document.documentElement).getPropertyValue("--nav-h")) || 64;
    const top = el.getBoundingClientRect().top + window.scrollY - navH; // scroll position where pinning starts
    const span = el.offsetHeight - (window.innerHeight - navH); // scroll distance while pinned
    return { top, span };
  };

  useEffect(() => {
    let raf = 0;
    const update = () => {
      raf = 0;
      const { top, span } = geometry();
      setProgress(span > 0 ? Math.min(1, Math.max(0, (window.scrollY - top) / span)) : 0);
    };
    const onScroll = () => {
      if (!raf) raf = requestAnimationFrame(update);
    };
    update();
    window.addEventListener("scroll", onScroll, { passive: true });
    window.addEventListener("resize", onScroll);
    return () => {
      cancelAnimationFrame(raf);
      window.removeEventListener("scroll", onScroll);
      window.removeEventListener("resize", onScroll);
    };
  }, []);

  const goTo = (i: number) => {
    const { top, span } = geometry();
    window.scrollTo({ top: top + span * ((i + 0.1) / STEPS.length), behavior: "smooth" });
  };

  const step = STEPS[active];

  return (
    <section id="find-a-charger" className="relative overflow-x-clip pt-20 lg:pt-32">
      <Watermark className="display -right-6 top-6 text-[clamp(5rem,15vw,13.5rem)] text-mist line-through decoration-[0.07em]">
        range anxiety
      </Watermark>
      <div className="wrap relative">
        <h2 className="display h-display max-w-[13ch]">Charging, minus the guesswork.</h2>
      </div>

      {/* Full text of every step for screen readers; the animated stage below repeats it visually. */}
      <ol className="sr-only">
        {STEPS.map((s) => (
          <li key={s.src}>
            {s.title} {s.body}
          </li>
        ))}
      </ol>

      <div ref={track} className="relative" style={{ height: `calc(${STEPS.length} * ${STEP_SCROLL} + 100svh - var(--nav-h))` }}>
        <div aria-hidden className="sticky top-[var(--nav-h)] h-[calc(100svh-var(--nav-h))] overflow-hidden">
          <div className="wrap relative grid h-full grid-rows-[minmax(0,1fr)_auto] items-center gap-5 py-5 lg:grid-cols-2 lg:grid-rows-1 lg:gap-16 lg:py-10">
            {/* Big faint step number in the empty space: a quiet "where am I" cue. */}
            <span
              key={`n${active}`}
              className="step-in display pointer-events-none absolute -left-2 top-4 select-none text-[clamp(10rem,30vw,18rem)] leading-[0.8] text-mist lg:top-10"
            >
              {active + 1}
            </span>

            <div className="relative order-2 pb-2 lg:order-1">
              <div className="flex max-w-[440px] gap-2">
                {STEPS.map((s, i) => (
                  <button
                    key={s.src}
                    type="button"
                    tabIndex={-1}
                    onClick={() => goTo(i)}
                    className="h-1.5 flex-1 overflow-hidden rounded-full bg-line"
                  >
                    <span
                      className="block h-full origin-left bg-ink"
                      style={{ transform: `scaleX(${Math.min(1, Math.max(0, progress * STEPS.length - i))})` }}
                    />
                  </button>
                ))}
              </div>
              <div key={active} className="step-in mt-6 max-w-[440px] lg:mt-10">
                <h3 className="text-[clamp(1.6rem,3vw,2.6rem)] font-extrabold leading-[1.05] tracking-tight wide">{step.title}</h3>
                <p className="mt-3 text-lg leading-relaxed text-graphite lg:mt-4">{step.body}</p>
              </div>
            </div>

            <div className="order-1 grid min-h-0 place-items-center lg:order-2">
              <div className="w-[min(60vw,calc((100svh-var(--nav-h))*0.25))] lg:w-[min(300px,calc((100svh-var(--nav-h))*0.4))]">
                <Phone shots={STEPS} active={active} />
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
