"use client";

import React, { useState, useEffect, useRef } from "react";
import { X, ArrowRight, Loader2 } from "lucide-react";

import {
  validateFullName,
  validateIndianMobile,
} from "@/lib/validation";

import { registerInterest } from "@/lib/registerInterest";

import { SuccessAnimation } from "@/components/ui/SuccessAnimation";

interface HostInterestModalProps {
  isOpen: boolean;
  onClose: () => void;
}

export const HostInterestModal: React.FC<HostInterestModalProps> = ({
  isOpen,
  onClose,
}) => {
  // Form fields
  const [fullName, setFullName] = useState("");
  const [mobile, setMobile] = useState("");
  const [hostType, setHostType] = useState<"Individual" | "Commercial" | "">("");
  const [consent, setConsent] = useState(false);

  // Field validation errors
  const [errors, setErrors] = useState<{
    name?: string;
    phone?: string;
    hostType?: string;
    consent?: string;
  }>({});

  // Firebase submission states
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitError, setSubmitError] = useState("");

  // Success animation state
  const [isSubmitted, setIsSubmitted] = useState(false);

  // Prevent repeated submissions
  const submittingRef = useRef(false);

  // Handle modal lifecycle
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
        handleClose();
      }
    };

    window.addEventListener("keydown", handleKeyDown);

    return () => {
      document.body.style.overflow = previousOverflow;
      window.removeEventListener("keydown", handleKeyDown);
    };
  }, [isOpen]);

  // Close and reset modal
  const handleClose = () => {
    if (submittingRef.current) return;

    setFullName("");
    setMobile("");
    setHostType("");
    setConsent(false);
    setErrors({});
    setSubmitError("");
    setIsSubmitted(false);

    onClose();
  };

  // Submit host registration to Firebase
  const handleSubmit = async (
    event: React.FormEvent<HTMLFormElement>
  ) => {
    event.preventDefault();

    if (submittingRef.current) return;

    const nameErr = validateFullName(fullName);
    const phoneErr = validateIndianMobile(mobile);
    const hostTypeErr = !hostType
      ? "Please select whether you are an Individual or Commercial host."
      : undefined;

    const consentErr = !consent
      ? "Please agree to be contacted about your hosting application."
      : undefined;

    if (nameErr || phoneErr || hostTypeErr || consentErr) {
      setErrors({
        name: nameErr || undefined,
        phone: phoneErr || undefined,
        hostType: hostTypeErr,
        consent: consentErr,
      });

      return;
    }

    setErrors({});
    setSubmitError("");

    submittingRef.current = true;
    setIsSubmitting(true);

    try {
      // Save host details through the existing Firebase API.
      await registerInterest({
        name: fullName.trim(),
        mobile: mobile.trim(),
        type: "host",
        hostType: hostType as "Individual" | "Commercial",
        consent,
      });

      // Show success only after Firebase confirms the save.
      setIsSubmitted(true);

    } catch (error) {
      setSubmitError(
        error instanceof Error
          ? error.message
          : "Unable to submit your interest. Please try again."
      );
    } finally {
      submittingRef.current = false;
      setIsSubmitting(false);
    }
  };

  if (!isOpen) return null;

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 sm:p-6 bg-black/60 backdrop-blur-sm animate-in fade-in duration-200"
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="host-modal-title"
        className="relative w-full max-w-lg max-h-[90dvh] overflow-y-auto bg-white rounded-3xl p-6 sm:p-8 shadow-2xl border border-gray-100 text-left font-sans"
        onClick={(event) => event.stopPropagation()}
      >
        {/* Close Button */}
        <button
          type="button"
          onClick={handleClose}
          disabled={isSubmitting}
          className="absolute top-5 right-5 w-9 h-9 rounded-full bg-gray-100 hover:bg-gray-200 flex items-center justify-center text-gray-500 transition disabled:opacity-50 disabled:cursor-not-allowed"
          aria-label="Close dialog"
        >
          <X className="w-5 h-5" />
        </button>

        {isSubmitted ? (
          <SuccessAnimation
            themeColor="#8522E8"
            heading="Thank You for Your Interest!"
            message="Our team will review your request and contact you soon."
            onDone={handleClose}
          />
        ) : (
          <div>
            {/* Header */}
            <div className="mb-6">
              <span className="text-xs font-bold uppercase tracking-widest text-[#8522E8] bg-[#F8F2FF] px-3.5 py-1 rounded-full border border-[#E9D5FF]">
                Hosting Application
              </span>

              <h3
                id="host-modal-title"
                className="text-2xl sm:text-3xl font-extrabold font-heading text-[#10143F] tracking-tight mt-3 mb-1.5"
              >
                Become a PowerBunk Host
              </h3>

              <p className="text-base text-[#64748B]">
                Share your charging facility and get started with PowerBunk.
              </p>
            </div>

            {/* Host Registration Form */}
            <form
              onSubmit={handleSubmit}
              className="space-y-4"
              noValidate
            >
              {/* Full Name */}
              <div>
                <label
                  htmlFor="host-full-name"
                  className="block text-sm font-semibold text-[#10143F] mb-1.5"
                >
                  Full Name <span className="text-red-500">*</span>
                </label>

                <input
                  id="host-full-name"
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
                    errors.name ? "host-name-error" : undefined
                  }
                  className={`w-full px-4 py-3 rounded-2xl bg-[#F8F2FF]/60 border text-base text-[#10143F] focus:outline-none focus:ring-2 focus:ring-[#8522E8] transition disabled:opacity-60 ${
                    errors.name
                      ? "border-red-400 bg-red-50/20"
                      : "border-gray-200"
                  }`}
                />

                {errors.name && (
                  <p
                    id="host-name-error"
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
                  htmlFor="host-mobile"
                  className="block text-sm font-semibold text-[#10143F] mb-1.5"
                >
                  Mobile Number <span className="text-red-500">*</span>
                </label>

                <div className="flex items-center gap-2">
                  <span className="px-3.5 py-3 rounded-2xl bg-gray-100 border border-gray-200 text-base font-semibold text-gray-700 select-none">
                    +91
                  </span>

                  <input
                    id="host-mobile"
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
                      errors.phone ? "host-mobile-error" : undefined
                    }
                    className={`min-w-0 flex-1 px-4 py-3 rounded-2xl bg-[#F8F2FF]/60 border text-base text-[#10143F] focus:outline-none focus:ring-2 focus:ring-[#8522E8] transition disabled:opacity-60 ${
                      errors.phone
                        ? "border-red-400 bg-red-50/20"
                        : "border-gray-200"
                    }`}
                  />
                </div>

                {errors.phone && (
                  <p
                    id="host-mobile-error"
                    role="alert"
                    className="text-xs text-red-500 mt-1 font-medium"
                  >
                    {errors.phone}
                  </p>
                )}
              </div>

              {/* Host Type Selection */}
              <div>
                <label className="block text-sm font-semibold text-[#10143F] mb-1.5">
                  Host Type <span className="text-red-500">*</span>
                </label>

                <div className="grid grid-cols-2 gap-3" role="radiogroup" aria-label="Host Type">
                  {/* Individual Option */}
                  <button
                    type="button"
                    role="radio"
                    aria-checked={hostType === "Individual"}
                    disabled={isSubmitting}
                    onClick={() => {
                      setHostType("Individual");
                      if (errors.hostType) {
                        setErrors((prev) => ({ ...prev, hostType: undefined }));
                      }
                    }}
                    className={`flex items-center justify-center gap-2.5 px-4 py-3 rounded-2xl border text-sm font-semibold transition-all disabled:opacity-60 cursor-pointer ${
                      hostType === "Individual"
                        ? "border-[#8522E8] bg-[#F8F2FF] text-[#8522E8] shadow-xs ring-2 ring-[#8522E8]/20"
                        : "border-gray-200 bg-white text-gray-700 hover:border-gray-300 hover:bg-gray-50"
                    }`}
                  >
                    <span
                      className={`w-4 h-4 rounded-full border flex items-center justify-center shrink-0 transition-colors ${
                        hostType === "Individual"
                          ? "border-[#8522E8] bg-[#8522E8]"
                          : "border-gray-300 bg-white"
                      }`}
                    >
                      {hostType === "Individual" && (
                        <span className="w-1.5 h-1.5 rounded-full bg-white" />
                      )}
                    </span>
                    <span>Individual</span>
                  </button>

                  {/* Commercial Option */}
                  <button
                    type="button"
                    role="radio"
                    aria-checked={hostType === "Commercial"}
                    disabled={isSubmitting}
                    onClick={() => {
                      setHostType("Commercial");
                      if (errors.hostType) {
                        setErrors((prev) => ({ ...prev, hostType: undefined }));
                      }
                    }}
                    className={`flex items-center justify-center gap-2.5 px-4 py-3 rounded-2xl border text-sm font-semibold transition-all disabled:opacity-60 cursor-pointer ${
                      hostType === "Commercial"
                        ? "border-[#8522E8] bg-[#F8F2FF] text-[#8522E8] shadow-xs ring-2 ring-[#8522E8]/20"
                        : "border-gray-200 bg-white text-gray-700 hover:border-gray-300 hover:bg-gray-50"
                    }`}
                  >
                    <span
                      className={`w-4 h-4 rounded-full border flex items-center justify-center shrink-0 transition-colors ${
                        hostType === "Commercial"
                          ? "border-[#8522E8] bg-[#8522E8]"
                          : "border-gray-300 bg-white"
                      }`}
                    >
                      {hostType === "Commercial" && (
                        <span className="w-1.5 h-1.5 rounded-full bg-white" />
                      )}
                    </span>
                    <span>Commercial</span>
                  </button>
                </div>

                {errors.hostType && (
                  <p
                    id="host-type-error"
                    role="alert"
                    className="text-xs text-red-500 mt-1.5 font-medium"
                  >
                    {errors.hostType}
                  </p>
                )}
              </div>

              {/* Consent Checkbox */}
              <div className="pt-1">
                <label className="flex items-start gap-2.5 cursor-pointer select-none">
                  <input
                    type="checkbox"
                    checked={consent}
                    required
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
                    className="mt-1 w-4 h-4 rounded text-[#8522E8] focus:ring-[#8522E8] border-gray-300"
                  />

                  <span className="text-sm text-gray-600 leading-snug">
                    I agree to be contacted about my hosting application.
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

              {/* Firebase Error Message */}
              {submitError && (
                <div
                  role="alert"
                  className="text-sm text-red-600 bg-red-50 border border-red-200 rounded-xl px-4 py-3"
                >
                  {submitError}
                </div>
              )}

              {/* Submit Button */}
              <div className="pt-3">
                <button
                  type="submit"
                  disabled={isSubmitting}
                  className="w-full inline-flex items-center justify-center gap-2 py-4 px-6 rounded-full bg-[#8522E8] text-white font-semibold text-base hover:bg-[#741BD0] transition active:scale-95 shadow-lg shadow-[#8522E8]/25 disabled:opacity-60 disabled:cursor-not-allowed disabled:active:scale-100"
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
                      <span>Submit Interest</span>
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