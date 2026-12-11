"use client";

import { useEffect, useRef, useState, type FormEvent } from "react";
import { Check, X } from "lucide-react";
import { registerInterest, type HostType, type RegistrationType } from "@/lib/registerInterest";
import { normalizeMobile, validateFullName, validateIndianMobile } from "@/lib/validation";

// Any link to one of these hashes opens the dialog, on any page.
const HASHES: Record<string, RegistrationType> = {
  "#early-access": "early_access",
  "#list-your-charger": "host",
};

const COPY = {
  early_access: {
    title: "Get early access",
    body: "Be among the first to use PowerBunk when it launches in Tamil Nadu.",
    submit: "Get early access",
    done: "You're on the list.",
    doneBody: "We'll let you know on +91 {mobile} as soon as the app is ready.",
  },
  host: {
    title: "List your charger",
    body: "Leave your number. Our team will get in touch and help you get your charger live.",
    submit: "List your charger",
    done: "Request received.",
    doneBody: "Our team will contact you on +91 {mobile} to help you list your charger.",
  },
};

type Errors = Partial<Record<"name" | "mobile" | "hostType" | "consent", string>>;

export function RegisterDialog() {
  const dialog = useRef<HTMLDialogElement>(null);
  const form = useRef<HTMLFormElement>(null);
  const panel = useRef<HTMLDivElement>(null);
  const [type, setType] = useState<RegistrationType>("early_access");
  const [status, setStatus] = useState<"idle" | "sending" | "done">("idle");
  const [errors, setErrors] = useState<Errors>({});
  const [failure, setFailure] = useState<string | null>(null);
  const [mobile, setMobile] = useState("");

  useEffect(() => {
    const d = dialog.current!;
    const sync = () => {
      const t = HASHES[window.location.hash];
      if (t && !d.open) {
        setType(t);
        setStatus("idle");
        setErrors({});
        setFailure(null);
        form.current?.reset();
        d.showModal();
        // Focus the panel, not the close button, so no focus ring shows on open; Tab still reaches every field.
        panel.current?.focus();
      } else if (!t && d.open) {
        d.close();
      }
    };
    // Drop the hash on close (Esc, button, backdrop) so the same link opens it again.
    const onClose = () => {
      if (HASHES[window.location.hash]) history.replaceState(null, "", window.location.pathname + window.location.search);
    };
    sync();
    window.addEventListener("hashchange", sync);
    d.addEventListener("close", onClose);
    return () => {
      window.removeEventListener("hashchange", sync);
      d.removeEventListener("close", onClose);
    };
  }, []);

  async function onSubmit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const data = new FormData(e.currentTarget);
    const name = String(data.get("name") ?? "").trim();
    const phone = normalizeMobile(String(data.get("mobile") ?? ""));
    const hostType = data.get("hostType") as HostType | null;
    const consent = data.get("consent") === "on";

    const next: Errors = {
      name: validateFullName(name) ?? undefined,
      mobile: validateIndianMobile(phone) ?? undefined,
      hostType: type === "host" && !hostType ? "Choose one." : undefined,
      consent: consent ? undefined : "Tick this so we can contact you.",
    };
    setErrors(next);
    if (Object.values(next).some(Boolean)) return;

    setStatus("sending");
    setFailure(null);
    try {
      await registerInterest({ name, mobile: phone, type, consent, ...(type === "host" && hostType ? { hostType } : {}) });
      setMobile(phone);
      setStatus("done");
    } catch (err) {
      setFailure(err instanceof Error ? err.message : "Couldn't send your details. Check your connection and try again.");
      setStatus("idle");
    }
  }

  const c = COPY[type];
  const close = () => dialog.current?.close();

  return (
    <dialog
      ref={dialog}
      aria-labelledby="register-title"
      onClick={(e) => e.target === dialog.current && close()}
      className="m-auto w-[calc(100%-32px)] max-w-[440px] rounded-[28px] bg-paper p-0 text-ink backdrop:bg-ink/50 backdrop:backdrop-blur-sm"
    >
      <div ref={panel} tabIndex={-1} className="relative p-7 outline-none sm:p-9">
        <button
          type="button"
          onClick={close}
          aria-label="Close"
          className="absolute right-4 top-4 grid size-10 place-items-center rounded-full transition-colors hover:bg-mist"
        >
          <X size={20} />
        </button>

        {status === "done" ? (
          <div className="py-6 text-center" role="status">
            <span className="mx-auto grid size-16 place-items-center rounded-full bg-ink text-paper">
              <Check size={30} strokeWidth={2.5} />
            </span>
            <h2 id="register-title" className="mt-6 text-3xl font-extrabold tracking-tight wide">
              {c.done}
            </h2>
            <p className="mt-3 text-graphite">{c.doneBody.replace("{mobile}", mobile)}</p>
            <button type="button" onClick={close} className="btn-dark mt-8 w-full">
              Done
            </button>
          </div>
        ) : (
          <form ref={form} onSubmit={onSubmit} noValidate>
            <h2 id="register-title" className="pr-10 text-3xl font-extrabold tracking-tight wide">
              {c.title}
            </h2>
            <p className="mt-2 text-graphite">{c.body}</p>

            <Field id="reg-name" label="Your name" error={errors.name}>
              <input
                id="reg-name"
                name="name"
                autoComplete="name"
                maxLength={100}
                aria-invalid={!!errors.name}
                aria-describedby={errors.name ? "reg-name-error" : undefined}
                className="h-12 w-full rounded-xl bg-mist px-4 outline-none ring-ink focus:ring-2 aria-[invalid=true]:ring-2"
              />
            </Field>

            <Field id="reg-mobile" label="Mobile number" error={errors.mobile}>
              <div className="flex h-12 items-center rounded-xl bg-mist ring-ink focus-within:ring-2 has-[[aria-invalid=true]]:ring-2">
                <span className="pl-4 pr-2 text-graphite">+91</span>
                <input
                  id="reg-mobile"
                  name="mobile"
                  type="tel"
                  inputMode="numeric"
                  autoComplete="tel-national"
                  maxLength={15}
                  aria-invalid={!!errors.mobile}
                  aria-describedby={errors.mobile ? "reg-mobile-error" : undefined}
                  className="h-full w-full rounded-r-xl bg-transparent pr-4 outline-none"
                />
              </div>
            </Field>

            {type === "host" && (
              <fieldset className="mt-5" aria-describedby={errors.hostType ? "reg-host-error" : undefined}>
                <legend className="text-sm font-semibold">Where is your charger?</legend>
                <div className="mt-2 grid grid-cols-2 gap-2">
                  {(
                    [
                      ["Individual", "At home"],
                      ["Commercial", "Shop, hotel or office"],
                    ] as const
                  ).map(([value, hint]) => (
                    <label
                      key={value}
                      className="cursor-pointer rounded-xl bg-mist px-4 py-3 ring-ink has-[:checked]:bg-ink has-[:checked]:text-paper has-[:focus-visible]:ring-2"
                    >
                      <input type="radio" name="hostType" value={value} className="sr-only" />
                      <span className="block font-semibold">{hint}</span>
                      <span className="block text-xs opacity-70">{value}</span>
                    </label>
                  ))}
                </div>
                {errors.hostType && (
                  <p id="reg-host-error" className="mt-2 text-sm font-medium">
                    {errors.hostType}
                  </p>
                )}
              </fieldset>
            )}

            <label className="mt-6 flex cursor-pointer items-start gap-3 text-sm text-graphite">
              <input
                type="checkbox"
                name="consent"
                className="mt-0.5 size-[18px] shrink-0 accent-black"
                aria-invalid={!!errors.consent}
                aria-describedby={errors.consent ? "reg-consent-error" : undefined}
              />
              <span>
                I agree to receive updates about PowerBunk, as described in the{" "}
                <a href="/privacy" className="text-ink underline underline-offset-2">
                  Privacy Policy
                </a>
                .
              </span>
            </label>
            {errors.consent && (
              <p id="reg-consent-error" className="mt-2 text-sm font-medium">
                {errors.consent}
              </p>
            )}

            {failure && (
              <p role="alert" className="mt-5 rounded-xl border border-ink px-4 py-3 text-sm">
                {failure}
              </p>
            )}

            <button type="submit" disabled={status === "sending"} className="btn-dark mt-7 w-full">
              {status === "sending" ? "Sending…" : c.submit}
            </button>
          </form>
        )}
      </div>
    </dialog>
  );
}

function Field({ id, label, error, children }: { id: string; label: string; error?: string; children: React.ReactNode }) {
  return (
    <div className="mt-5">
      <label htmlFor={id} className="text-sm font-semibold">
        {label}
      </label>
      <div className="mt-2">{children}</div>
      {error && (
        <p id={`${id}-error`} className="mt-2 text-sm font-medium">
          {error}
        </p>
      )}
    </div>
  );
}
