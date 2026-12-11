"use client";

import { useEffect, useRef, useState } from "react";
import { Watermark } from "./Watermark";

const STEPS = [
  ["List your charger", "Add its location, plug and price. Our team checks it and helps you go live."],
  ["Accept requests", "Drivers nearby send a charging request. Turn requests on or off whenever you like."],
  ["Get paid", "Drivers pay you for every charge. Your host dashboard tracks requests, views and earnings."],
];

const CHARGERS = [
  { label: "Socket", kw: 3.3 },
  { label: "AC charger", kw: 7.4 },
  { label: "DC fast", kw: 30 },
];

/** Eases the shown number toward `target` over ~350 ms; jumps straight there with reduced motion. */
function useRolling(target: number) {
  const [shown, setShown] = useState(target);
  const from = useRef(target);
  useEffect(() => {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
      from.current = target;
      setShown(target);
      return;
    }
    const start = performance.now();
    const a = from.current;
    let raf = 0;
    const tick = (t: number) => {
      const k = Math.min(1, (t - start) / 350);
      const v = a + (target - a) * (1 - (1 - k) ** 3);
      from.current = v;
      setShown(v);
      if (k < 1) raf = requestAnimationFrame(tick);
    };
    raf = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(raf);
  }, [target]);
  return shown;
}

const rupees = (n: number) => `₹${Math.round(n).toLocaleString("en-IN")}`;

export function Hosts() {
  return (
    <section id="become-a-host" className="relative overflow-x-clip bg-ink py-20 text-paper lg:py-32">
      <Watermark className="display -left-4 -bottom-[0.22em] text-[clamp(5rem,14vw,12rem)] text-[#111111]">side hustle</Watermark>
      <div className="wrap relative grid gap-16 lg:grid-cols-[minmax(0,1fr)_minmax(0,460px)] lg:gap-24">
        <div>
          <h2 className="display h-display">
            Got a charger?
            <br />
            Let it earn.
          </h2>
          <p className="mt-6 max-w-[38ch] text-xl leading-snug text-ash">
            Think Airbnb, but for EV charging. Homes, shops, hotels and offices: if you have a charger, or even a 15A socket, PowerBunk
            sends EV drivers your way.
          </p>
          <ol className="mt-14">
            {STEPS.map(([title, body], i) => (
              <li key={title} className="grid grid-cols-[56px_1fr] border-t border-coal py-7">
                <span className="display text-[2rem] leading-none">{i + 1}</span>
                <div>
                  <h3 className="text-xl font-semibold">{title}</h3>
                  <p className="mt-1 max-w-[44ch] text-ash">{body}</p>
                </div>
              </li>
            ))}
          </ol>
        </div>
        <Estimator />
      </div>
    </section>
  );
}

function Estimator() {
  const [charger, setCharger] = useState(1);
  const [hours, setHours] = useState(3);
  const [price, setPrice] = useState(15);
  const monthly = CHARGERS[charger].kw * hours * 30 * price;
  const shown = useRolling(monthly);

  return (
    <div className="relative self-start rounded-[32px] bg-paper p-7 text-ink sm:p-9 lg:sticky lg:top-[calc(var(--nav-h)+32px)]">
      <p className="absolute -top-4 right-6 rotate-[5deg] rounded-full bg-paper px-4 py-1.5 text-sm font-bold ring-1 ring-ink">
        Passive income, unlocked
      </p>
      <h3 className="text-2xl font-extrabold tracking-tight wide">What could your charger earn?</h3>

      <fieldset className="mt-7">
        <legend className="text-sm font-semibold">Charger</legend>
        <div className="mt-2 grid grid-cols-3 gap-1 rounded-full bg-mist p-1">
          {CHARGERS.map((c, i) => (
            <label
              key={c.label}
              className={`cursor-pointer rounded-full px-2 py-2.5 text-center text-sm font-semibold transition-colors has-[:focus-visible]:outline has-[:focus-visible]:outline-2 ${
                charger === i ? "bg-ink text-paper" : "text-graphite hover:text-ink"
              }`}
            >
              <input type="radio" name="charger" className="sr-only" checked={charger === i} onChange={() => setCharger(i)} />
              {c.label}
              <span className="block text-xs font-normal opacity-70">{c.kw} kW</span>
            </label>
          ))}
        </div>
      </fieldset>

      <Slider label="Hours booked a day" value={hours} min={1} max={12} step={1} onChange={setHours} format={(v) => `${v} h`} />
      <Slider label="Your price per unit" value={price} min={10} max={25} step={1} onChange={setPrice} format={(v) => `₹${v}/kWh`} />

      <div className="mt-8 border-t border-line pt-6">
        <p className="text-sm text-graphite">Drivers could pay you about</p>
        <p className="display mt-1 text-[clamp(2.75rem,6vw,3.75rem)] tabular-nums">
          <span aria-hidden>{rupees(shown)}</span>
          <span className="sr-only" aria-live="polite">
            {rupees(monthly)}
          </span>
          <span className="ml-2 text-lg font-semibold tracking-normal text-graphite">a month</span>
        </p>
        <p className="mt-3 text-xs leading-relaxed text-graphite">
          Estimate before electricity costs. Real earnings depend on how often drivers book you.
        </p>
      </div>

      <a href="#list-your-charger" className="btn-dark mt-7 w-full">
        List your charger
      </a>
    </div>
  );
}

function Slider(props: {
  label: string;
  value: number;
  min: number;
  max: number;
  step: number;
  onChange: (v: number) => void;
  format: (v: number) => string;
}) {
  const id = props.label.replace(/\s+/g, "-").toLowerCase();
  return (
    <div className="mt-6">
      <div className="flex items-baseline justify-between">
        <label htmlFor={id} className="text-sm font-semibold">
          {props.label}
        </label>
        <span className="text-sm tabular-nums text-graphite">{props.format(props.value)}</span>
      </div>
      <input
        id={id}
        type="range"
        min={props.min}
        max={props.max}
        step={props.step}
        value={props.value}
        onChange={(e) => props.onChange(Number(e.target.value))}
        className="mt-3 w-full accent-black"
      />
    </div>
  );
}
