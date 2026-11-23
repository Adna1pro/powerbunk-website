"use client";

import React, { useState, useEffect, useRef } from "react";
import { X, ArrowRight, Loader2 } from "lucide-react";

import {
  validateFullName,
  validateIndianMobile,
} from "@/lib/validation";

import { registerInterest } from "@/lib/registerInterest";

import { SuccessAnimation } from "@/components/ui/SuccessAnimation";

interface EarlyAccessModalProps {
  isOpen: boolean;
  onClose: () => void;
}

export const EarlyAccessModal: React.FC<EarlyAccessModalProps> = ({
  isOpen,
  onClose,
}) => {
  // Form fields
  const [fullName, setFullName] = useState("");
  const [mobile, setMobile] = useState("");
  const [consent, setConsent] = useState(false);

  // Validation errors
  const [errors, setErrors] = useState<{
    name?: string;
    phone?: string;
    consent?: string;
  }>({});

  // Firebase submission state
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitError, setSubmitError] = useState("");

  // Success animation state
  const [isSubmitted, setIsSubmitted] = useState(false);

  // Prevent repeated submissions before React state updates
  const submittingRef = useRef(false);

  // Modal accessibility and lifecycle
  useEffect(() => {
    if (!isOpen) {
      setIsSubmitted(false);
      setErrors({});
      setSubmitError("");
      return;
    }

    const previousOverflow = document.body.style.overflow;

    document.body.style.overflow = "hidden";

    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === "Escape" && !submittingRef.current) {
        onClose();
      }
    };

    window.addEventListener("keydown", handleKeyDown);

    return () => {
      document.body.style.overflow = previousOverflow;
      window.removeEventListener("keydown", handleKeyDown);
    };
  }, [isOpen, onClose]);

  // Reset the form when closed and reopened
  const handleClose = () => {
    if (submittingRef.current) return;

    setFullName("");
    setMobile("");
    setConsent(false);
    setErrors({});
    setSubmitError("");
    setIsSubmitted(false);

    onClose();
  };

  // Firebase registration
  const handleSubmit = async (
    event: React.FormEvent<HTMLFormElement>
  ) => {
    event.preventDefault();

    // Prevent duplicate submissions
    if (submittingRef.current) return;

    // Validate fields
    const nameErr = validateFullName(fullName);
    const phoneErr = validateIndianMobile(mobile);

    const consentErr = !consent
      ? "Please agree to receive updates."
      : undefined;

    if (nameErr || phoneErr || consentErr) {
      setErrors({
        name: nameErr || undefined,
        phone: phoneErr || undefined,
        consent: consentErr,
      });

      return;
    }

    setErrors({});
    setSubmitError("");

    submittingRef.current = true;
    setIsSubmitting(true);

    try {
      // Send registration to the existing Next.js API.
      // The API saves the record in Firestore.
      await registerInterest({
        name: fullName.trim(),
        mobile: mobile.trim(),
        type: "early_access",
        consent,
      });

      // Only show success after Firebase confirms the save.
      setIsSubmitted(true);

    } catch (error) {
      console.error("Early Access registration failed");

      const errorMessage =
        error instanceof Error
          ? error.message
          : "Something went wrong. Please try again.";

      setSubmitError(errorMessage);

    } finally {
      submittingRef.current = false;
      setIsSubmitting(false);
    }
  };

  if (!isOpen) return null;

  return (
    <div
      className="
        fixed inset-0 z-50
        flex items-center justify-center
        p-4 sm:p-6
        bg-black/60 backdrop-blur-sm
        animate-in fade-in duration-200
      "
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="early-access-title"
        className="
          relative
          w-full max-w-lg
          max-h-[90dvh] overflow-y-auto
          bg-white
          rounded-3xl
          p-6 sm:p-8
          shadow-2xl
          border border-gray-100
          text-left font-sans
        "
        onClick={(event) => event.stopPropagation()}
      >
        {/* Close Button */}
        <button
          type="button"
          onClick={handleClose}
          disabled={isSubmitting}
          className="
            absolute top-5 right-5
            w-9 h-9 rounded-full
            bg-gray-100 hover:bg-gray-200
            flex items-center justify-center
            text-gray-500
            transition
            disabled:opacity-50
            disabled:cursor-not-allowed
          "
          aria-label="Close dialog"
        >
          <X className="w-5 h-5" />
        </button>

        {isSubmitted ? (
          /*
           * Success appears ONLY after the Firebase API
           * confirms the document has been saved.
           */
          <SuccessAnimation
            themeColor="#FF7900"
            heading="Thank You!"
            message="Thanks for your interest in PowerBunk. We'll notify you when the app is ready."
            onDone={handleClose}
          />
        ) : (
          <div>
            {/* Header */}
            <div className="mb-6">
              <span
                className="
                  inline-block
                  text-xs font-bold
                  uppercase tracking-widest
                  text-[#FF7900]
                  bg-[#FFF3E8]
                  px-3.5 py-1
                  rounded-full
                  border border-[#FFE0C2]
                "
              >
                Early Access
              </span>

              <h3
                id="early-access-title"
                className="
                  text-2xl sm:text-3xl
                  font-extrabold font-heading
                  text-[#10143F]
                  tracking-tight
                  mt-3 mb-1.5
                "
              >
                Get Early Access
              </h3>

              <p className="text-base text-[#64748B]">
                Be among the first to experience PowerBunk.
              </p>
            </div>

            {/* Registration Form */}
            <form
              onSubmit={handleSubmit}
              className="space-y-4"
              noValidate
            >
              {/* Full Name */}
              <div>
                <label
                  htmlFor="early-access-name"
                  className="
                    block text-sm font-semibold
                    text-[#10143F] mb-1.5
                  "
                >
                  Full Name
                  <span className="text-red-500"> *</span>
                </label>

                <input
                  id="early-access-name"
                  type="text"
                  name="fullName"
                  autoComplete="name"
                  required
                  disabled={isSubmitting}
                  value={fullName}
                  onChange={(event) => {
                    setFullName(event.target.value);

                    if (errors.name) {
                      setErrors((previous) => ({
                        ...previous,
                        name: undefined,
                      }));
                    }
                  }}
                  placeholder="Enter your full name"
                  aria-invalid={Boolean(errors.name)}
                  aria-describedby={
                    errors.name
                      ? "early-access-name-error"
                      : undefined
                  }
                  className={`
                    w-full px-4 py-3
                    rounded-2xl
                    bg-[#F8F2FF]/60
                    border
                    text-base text-[#10143F]
                    focus:outline-none
                    focus:ring-2
                    focus:ring-[#FF7900]
                    transition
                    disabled:opacity-60
                    ${
                      errors.name
                        ? "border-red-400 bg-red-50/20"
                        : "border-gray-200"
                    }
                  `}
                />

                {errors.name && (
                  <p
                    id="early-access-name-error"
                    role="alert"
                    className="text-xs text-red-500 mt-1 font-medium"
                  >
                    {errors.name}
                  </p>
                )}
              </div>

              {/* Mobile Number */}
              <div>
                <label
                  htmlFor="early-access-mobile"
                  className="
                    block text-sm font-semibold
                    text-[#10143F] mb-1.5
                  "
                >
                  Mobile Number
                  <span className="text-red-500"> *</span>
                </label>

                <div className="flex items-center gap-2">
                  <span
                    className="
                      px-3.5 py-3
                      rounded-2xl
                      bg-gray-100
                      border border-gray-200
                      text-base font-semibold
                      text-gray-700
                      select-none
                    "
                  >
                    +91
                  </span>

                  <input
                    id="early-access-mobile"
                    type="tel"
                    name="mobile"
                    inputMode="numeric"
                    autoComplete="tel-national"
                    maxLength={10}
                    required
                    disabled={isSubmitting}
                    value={mobile}
                    onChange={(event) => {
                      const digits = event.target.value
                        .replace(/\D/g, "")
                        .slice(0, 10);

                      setMobile(digits);

                      if (errors.phone) {
                        setErrors((previous) => ({
                          ...previous,
                          phone: undefined,
                        }));
                      }
                    }}
                    placeholder="Enter your 10-digit mobile number"
                    aria-invalid={Boolean(errors.phone)}
                    aria-describedby={
                      errors.phone
                        ? "early-access-mobile-error"
                        : undefined
                    }
                    className={`
                      min-w-0 flex-1
                      px-4 py-3
                      rounded-2xl
                      bg-[#F8F2FF]/60
                      border
                      text-base text-[#10143F]
                      focus:outline-none
                      focus:ring-2
                      focus:ring-[#FF7900]
                      transition
                      disabled:opacity-60
                      ${
                        errors.phone
                          ? "border-red-400 bg-red-50/20"
                          : "border-gray-200"
                      }
                    `}
                  />
                </div>

                {errors.phone && (
                  <p
                    id="early-access-mobile-error"
                    role="alert"
                    className="text-xs text-red-500 mt-1 font-medium"
                  >
                    {errors.phone}
                  </p>
                )}
              </div>

              {/* Consent Checkbox */}
              <div className="pt-1">
                <label
                  className="
                    flex items-start gap-2.5
                    cursor-pointer select-none
                  "
                >
                  <input
                    type="checkbox"
                    checked={consent}
                    disabled={isSubmitting}
                    onChange={(event) => {
                      setConsent(event.target.checked);

                      if (errors.consent) {
                        setErrors((previous) => ({
                          ...previous,
                          consent: undefined,
                        }));
                      }
                    }}
                    required
                    className="
                      mt-1 w-4 h-4
                      rounded
                      text-[#FF7900]
                      focus:ring-[#FF7900]
                      border-gray-300
                    "
                  />

                  <span className="text-sm text-gray-600 leading-snug">
                    I agree to receive updates about PowerBunk.
                  </span>
                </label>

                {errors.consent && (
                  <p
                    role="alert"
                    className="text-xs text-red-500 mt-1 font-medium"
                  >
                    {errors.consent}
                  </p>
                )}
              </div>

              {/* Firebase Submission Error */}
              {submitError && (
                <div
                  role="alert"
                  className="
                    text-sm text-red-600
                    bg-red-50
                    border border-red-200
                    rounded-xl
                    px-4 py-3
                  "
                >
                  {submitError}
                </div>
              )}

              {/* Submit Button */}
              <div className="pt-3">
                <button
                  type="submit"
                  disabled={isSubmitting}
                  className="
                    w-full
                    inline-flex items-center justify-center
                    gap-2
                    py-4 px-6
                    rounded-full
                    bg-[#FF7900]
                    text-white
                    font-semibold text-base
                    hover:bg-[#E56D00]
                    transition
                    active:scale-95
                    shadow-lg shadow-[#FF7900]/25
                    disabled:opacity-60
                    disabled:cursor-not-allowed
                    disabled:active:scale-100
                  "
                >
                  {isSubmitting ? (
                    <>
                      <Loader2
                        className="w-5 h-5 animate-spin"
                        aria-hidden="true"
                      />
                      <span>Submitting...</span>
                    </>
                  ) : (
                    <>
                      <span>Join Early Access</span>

                      <ArrowRight
                        className="w-5 h-5"
                        aria-hidden="true"
                      />
                    </>
                  )}
                </button>
              </div>
            </form>
          </div>
        )}
      </div>
    </div>
  );
};