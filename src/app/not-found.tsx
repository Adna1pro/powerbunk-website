import type { Metadata } from "next";

export const metadata: Metadata = { title: "Page not found | PowerBunk" };

export default function NotFound() {
  return (
    <main className="wrap flex min-h-[80svh] flex-col justify-center pb-24 pt-[calc(var(--nav-h)+48px)]">
      <p aria-hidden className="display select-none text-[clamp(6rem,22vw,16rem)] text-mist">
        404
      </p>
      <h1 className="display -mt-[0.35em] text-[clamp(2.5rem,6vw,4.5rem)]">Wrong turn.</h1>
      <p className="mt-5 max-w-[36ch] text-lg text-graphite">This page isn&apos;t on the map. Head back and find a charger instead.</p>
      <a href="/" className="btn-dark mt-9 self-start">
        Back to home
      </a>
    </main>
  );
}
