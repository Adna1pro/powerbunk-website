export function LegalPage({ title, sections }: { title: string; sections: [string, React.ReactNode][] }) {
  return (
    <main className="wrap pb-24 pt-[calc(var(--nav-h)+64px)] lg:pb-36">
      <h1 className="display text-[clamp(2.75rem,6vw,4.5rem)]">{title}</h1>
      <p className="mt-4 text-sm text-graphite">Last updated November 2026. PowerBunk, Tamil Nadu, India.</p>
      <div className="mt-14 max-w-[68ch]">
        {sections.map(([heading, body]) => (
          <section key={heading} className="border-t border-line py-8">
            <h2 className="text-xl font-semibold">{heading}</h2>
            <p className="mt-3 text-graphite">{body}</p>
          </section>
        ))}
      </div>
    </main>
  );
}

export const contactLink = (
  <a href="mailto:powerbunk.connect@gmail.com" className="font-semibold text-ink underline underline-offset-4">
    powerbunk.connect@gmail.com
  </a>
);
