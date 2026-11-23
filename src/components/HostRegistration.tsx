"use client";

import React, { useState, useRef } from "react";
import {
  X,
  ArrowRight,
  ArrowLeft,
  Check,
  CheckCircle2,
  Camera,
  Image as ImageIcon,
  MapPin,
  User,
  Building,
  Zap,
  Plug,
  AlertCircle,
  Plus,
  Minus,
  RefreshCw,
  Trash2,
  Edit3,
} from "lucide-react";
import { isValidIndianMobile } from "@/lib/validations";
import { generateTemporaryOtp, verifyTemporaryOtp } from "@/lib/temporaryOtp";

interface HostRegistrationProps {
  isOpen: boolean;
  onClose: () => void;
}

interface UploadedPhoto {
  id: string;
  dataUrl: string;
  name: string;
  size: number;
  label: string;
}

export const HostRegistration: React.FC<HostRegistrationProps> = ({
  isOpen,
  onClose,
}) => {
  // Navigation & Flow State
  const [step, setStep] = useState<number>(1);
  const [isSubmitted, setIsSubmitted] = useState<boolean>(false);

  // Screen 1: Mobile Number
  const [mobile, setMobile] = useState<string>("");

  // Screen 2: OTP Verification
  const [generatedOtp, setGeneratedOtp] = useState<string>("");
  const [enteredOtp, setEnteredOtp] = useState<string>("");
  const [otpError, setOtpError] = useState<string | null>(null);

  // Screen 3: Host Type
  const [hostType, setHostType] = useState<"individual" | "commercial">("individual");

  // Screen 4: Charging Facility
  const [facilityType, setFacilityType] = useState<"socket" | "charger">("socket");
  const [chargerCount, setChargerCount] = useState<number>(1);

  // Screen 5: Photos
  const [photos, setPhotos] = useState<UploadedPhoto[]>([]);
  const [photoError, setPhotoError] = useState<string | null>(null);
  const [showPhotoOptions, setShowPhotoOptions] = useState<boolean>(false);
  const [replaceTargetId, setReplaceTargetId] = useState<string | null>(null);

  const cameraInputRef = useRef<HTMLInputElement | null>(null);
  const galleryInputRef = useRef<HTMLInputElement | null>(null);

  // Screen 6: Location
  const [coordinates, setCoordinates] = useState<{ lat: number; lng: number } | null>(null);
  const [isLocating, setIsLocating] = useState<boolean>(false);
  const [locationStatus, setLocationStatus] = useState<"idle" | "detected" | "denied">("idle");
  const [address, setAddress] = useState<string>("");
  const [area, setArea] = useState<string>("");
  const [city, setCity] = useState<string>("");
  const [pincode, setPincode] = useState<string>("");
  const [locationError, setLocationError] = useState<string | null>(null);

  // General error banner
  const [formError, setFormError] = useState<string | null>(null);

  if (!isOpen) return null;

  // Handlers
  const handleMobileSubmit = () => {
    if (!isValidIndianMobile(mobile)) {
      setFormError("Please enter a valid 10-digit Indian mobile number.");
      return;
    }
    setFormError(null);
    const newOtp = generateTemporaryOtp();
    setGeneratedOtp(newOtp);
    setEnteredOtp("");
    setOtpError(null);
    setStep(2);
  };

  const handleVerifyOtp = () => {
    if (enteredOtp.length !== 6) {
      setOtpError("Please enter the complete 6-digit verification code.");
      return;
    }
    if (!verifyTemporaryOtp(enteredOtp, generatedOtp)) {
      setOtpError("The verification code does not match. Please re-enter the code shown above.");
      return;
    }
    setOtpError(null);
    setStep(3);
  };

  const handleRegenerateOtp = () => {
    const newOtp = generateTemporaryOtp();
    setGeneratedOtp(newOtp);
    setEnteredOtp("");
    setOtpError(null);
  };

  const handleFileProcess = (file: File) => {
    setPhotoError(null);

    // Validate supported image formats
    const validFormats = ["image/jpeg", "image/png", "image/webp", "image/jpg"];
    if (!validFormats.includes(file.type)) {
      setPhotoError("Unsupported format. Please select a JPEG, PNG, or WebP photo.");
      return;
    }

    // Limit image size to 5 MB
    const maxSizeBytes = 5 * 1024 * 1024;
    if (file.size > maxSizeBytes) {
      setPhotoError("Photo size exceeds 5 MB. Please select a smaller photo.");
      return;
    }

    const reader = new FileReader();
    reader.onload = (e) => {
      const dataUrl = e.target?.result as string;
      if (!dataUrl) return;

      if (replaceTargetId) {
        // Replacing existing photo
        setPhotos((prev) =>
          prev.map((p) =>
            p.id === replaceTargetId
              ? {
                  ...p,
                  dataUrl,
                  name: file.name,
                  size: file.size,
                }
              : p
          )
        );
        setReplaceTargetId(null);
      } else {
        // Adding new photo
        const newPhoto: UploadedPhoto = {
          id: Math.random().toString(36).substring(2, 9),
          dataUrl,
          name: file.name,
          size: file.size,
          label:
            facilityType === "socket"
              ? photos.length === 0
                ? "Socket Photo"
                : "Parking Area Photo"
              : `Charger #${photos.length + 1} Photo`,
        };
        setPhotos((prev) => [...prev, newPhoto]);
      }
      setShowPhotoOptions(false);
    };
    reader.readAsDataURL(file);
  };

  const handleFileInputChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = e.target.files;
    if (files && files[0]) {
      handleFileProcess(files[0]);
    }
    // Reset file input value so same file can be re-selected if desired
    e.target.value = "";
  };

  const handleTriggerAddPhoto = () => {
    setReplaceTargetId(null);
    setShowPhotoOptions(true);
  };

  const handleTriggerReplacePhoto = (photoId: string) => {
    setReplaceTargetId(photoId);
    setShowPhotoOptions(true);
  };

  const handleRemovePhoto = (photoId: string) => {
    setPhotos((prev) => prev.filter((p) => p.id !== photoId));
  };

  const handleUseMyLocation = () => {
    if (!navigator.geolocation) {
      setLocationStatus("denied");
      setLocationError("Geolocation is not supported by your browser. Please enter your address manually.");
      return;
    }

    setIsLocating(true);
    setLocationError(null);

    navigator.geolocation.getCurrentPosition(
      (position) => {
        setIsLocating(false);
        setCoordinates({
          lat: position.coords.latitude,
          lng: position.coords.longitude,
        });
        setLocationStatus("detected");
      },
      (error) => {
        setIsLocating(false);
        setLocationStatus("denied");
        setLocationError("Location access was denied or timed out. Please enter your address details below.");
      },
      { enableHighAccuracy: true, timeout: 10000, maximumAge: 0 }
    );
  };

  const handleLocationSubmit = () => {
    if (!address.trim() || !city.trim()) {
      setLocationError("Please provide at least your street address and city to continue.");
      return;
    }
    setLocationError(null);
    setStep(7);
  };

  const handleFinalSubmit = () => {
    // Validate required fields before finalizing local workflow
    if (!isValidIndianMobile(mobile)) {
      setStep(1);
      return;
    }
    if (photos.length === 0) {
      setStep(5);
      return;
    }
    if (!address.trim() || !city.trim()) {
      setStep(6);
      return;
    }
    setIsSubmitted(true);
  };

  const handleResetAndClose = () => {
    setStep(1);
    setMobile("");
    setGeneratedOtp("");
    setEnteredOtp("");
    setOtpError(null);
    setHostType("individual");
    setFacilityType("socket");
    setChargerCount(1);
    setPhotos([]);
    setPhotoError(null);
    setCoordinates(null);
    setLocationStatus("idle");
    setAddress("");
    setArea("");
    setCity("");
    setPincode("");
    setLocationError(null);
    setFormError(null);
    setIsSubmitted(false);
    onClose();
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 sm:p-6 bg-black/60 backdrop-blur-sm animate-in fade-in duration-200">
      <div className="bg-white rounded-3xl shadow-2xl border border-gray-100 w-full max-w-xl max-h-[92vh] flex flex-col overflow-hidden">
        {/* Hidden File Inputs for Camera and Gallery */}
        <input
          ref={cameraInputRef}
          type="file"
          accept="image/jpeg,image/png,image/webp,image/jpg"
          capture="environment"
          onChange={handleFileInputChange}
          className="hidden"
        />
        <input
          ref={galleryInputRef}
          type="file"
          accept="image/jpeg,image/png,image/webp,image/jpg"
          onChange={handleFileInputChange}
          className="hidden"
        />

        {/* Modal Top Bar */}
        <div className="p-6 border-b border-gray-100 flex items-center justify-between bg-[#F5F8FF]">
          <div>
            <div className="flex items-center gap-2">
              <span className="text-[11px] font-bold uppercase tracking-wider text-[#0066FF] bg-blue-50 px-2.5 py-0.5 rounded-full border border-blue-100">
                Host Registration
              </span>
              {!isSubmitted && (
                <span className="text-[11px] text-gray-500 font-medium">
                  Step {step} of 7
                </span>
              )}
            </div>
            <h3 className="text-xl font-extrabold text-[#0B1F44] mt-1">
              Become a Host
            </h3>
          </div>

          <button
            type="button"
            onClick={handleResetAndClose}
            className="w-8 h-8 rounded-full bg-gray-100 hover:bg-gray-200 flex items-center justify-center text-gray-500 hover:text-gray-800 transition"
            aria-label="Close registration"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        {/* Progress Bar */}
        {!isSubmitted && (
          <div className="w-full bg-gray-100 h-1.5">
            <div
              className="bg-[#0066FF] h-1.5 transition-all duration-300 ease-out"
              style={{ width: `${(step / 7) * 100}%` }}
            />
          </div>
        )}

        {/* Modal Body */}
        <div className="flex-1 overflow-y-auto p-6 sm:p-8">
          {formError && (
            <div className="mb-5 p-3.5 bg-red-50 border border-red-200 rounded-xl flex items-center gap-2.5 text-xs text-red-600">
              <AlertCircle className="w-4 h-4 shrink-0" />
              <span>{formError}</span>
            </div>
          )}

          {/* SCREEN 8 / COMPLETED STATE */}
          {isSubmitted ? (
            <div className="text-center py-6 space-y-6">
              <div className="w-16 h-16 rounded-full bg-green-50 text-[#22C55E] border border-green-200 flex items-center justify-center mx-auto shadow-sm">
                <Check className="w-8 h-8 stroke-[3]" />
              </div>

              <div>
                <h4 className="text-2xl sm:text-3xl font-extrabold text-[#0B1F44]">
                  Registration Completed
                </h4>
                <p className="text-sm text-gray-500 mt-2 max-w-md mx-auto leading-relaxed">
                  Your host registration details have been recorded locally. You can review or adjust your details at any time.
                </p>
              </div>

              {/* Summary Card */}
              <div className="bg-[#F5F8FF] p-5 rounded-2xl border border-gray-100 text-left text-xs space-y-2.5 max-w-md mx-auto">
                <div className="flex justify-between items-center py-1 border-b border-gray-200/60">
                  <span className="text-gray-500">Mobile Number:</span>
                  <span className="font-semibold text-[#0B1F44]">+91 {mobile}</span>
                </div>
                <div className="flex justify-between items-center py-1 border-b border-gray-200/60">
                  <span className="text-gray-500">Host Type:</span>
                  <span className="font-semibold text-[#0B1F44] capitalize">{hostType}</span>
                </div>
                <div className="flex justify-between items-center py-1 border-b border-gray-200/60">
                  <span className="text-gray-500">Facility:</span>
                  <span className="font-semibold text-[#0B1F44]">
                    {facilityType === "socket"
                      ? "Home Socket"
                      : `${chargerCount} EV Charger${chargerCount > 1 ? "s" : ""}`}
                  </span>
                </div>
                <div className="flex justify-between items-center py-1 border-b border-gray-200/60">
                  <span className="text-gray-500">Photos Attached:</span>
                  <span className="font-semibold text-[#0B1F44]">{photos.length} Photo{photos.length > 1 ? "s" : ""}</span>
                </div>
                <div className="flex justify-between items-start py-1">
                  <span className="text-gray-500">Location:</span>
                  <span className="font-semibold text-[#0B1F44] text-right">
                    {address}, {area ? `${area}, ` : ""}{city} {pincode ? `- ${pincode}` : ""}
                  </span>
                </div>
              </div>

              <div className="flex flex-col sm:flex-row items-center justify-center gap-3 pt-2">
                <button
                  type="button"
                  onClick={() => setIsSubmitted(false)}
                  className="w-full sm:w-auto px-6 py-3 border border-gray-200 text-gray-700 rounded-full text-xs font-semibold hover:bg-gray-50 transition"
                >
                  Edit Registration
                </button>
                <button
                  type="button"
                  onClick={handleResetAndClose}
                  className="w-full sm:w-auto px-7 py-3 bg-[#0066FF] text-white rounded-full text-xs font-semibold hover:bg-blue-600 transition shadow-sm"
                >
                  Close
                </button>
              </div>
            </div>
          ) : (
            <>
              {/* SCREEN 1 — MOBILE NUMBER */}
              {step === 1 && (
                <div className="space-y-6">
                  <div>
                    <h4 className="text-2xl sm:text-3xl font-extrabold text-[#0B1F44]">
                      Let&apos;s Get Started.
                    </h4>
                    <p className="text-sm text-gray-500 mt-1.5">
                      Enter your mobile number to begin registering your charger.
                    </p>
                  </div>

                  <div>
                    <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-2">
                      Mobile Number (+91)
                    </label>
                    <div className="relative">
                      <span className="absolute left-4 top-1/2 -translate-y-1/2 text-gray-500 font-semibold text-sm">
                        +91
                      </span>
                      <input
                        type="tel"
                        value={mobile}
                        onChange={(e) => {
                          const val = e.target.value.replace(/\D/g, "").slice(0, 10);
                          setMobile(val);
                          setFormError(null);
                        }}
                        placeholder="98765 43210"
                        className="w-full pl-14 pr-4 py-3.5 bg-[#F5F8FF] border border-gray-200 rounded-2xl text-sm font-medium text-gray-900 focus:outline-none focus:border-[#0066FF] focus:bg-white transition"
                      />
                    </div>
                  </div>

                  <button
                    type="button"
                    onClick={handleMobileSubmit}
                    disabled={!isValidIndianMobile(mobile)}
                    className="w-full py-4 bg-[#0066FF] text-white rounded-full text-sm font-semibold hover:bg-blue-600 active:scale-[0.99] transition disabled:opacity-40 disabled:cursor-not-allowed shadow-md shadow-blue-500/20"
                  >
                    Continue
                  </button>
                </div>
              )}

              {/* SCREEN 2 — OTP VERIFICATION */}
              {step === 2 && (
                <div className="space-y-6">
                  <div>
                    <h4 className="text-2xl sm:text-3xl font-extrabold text-[#0B1F44]">
                      Verify Your Number.
                    </h4>
                    <p className="text-sm text-gray-500 mt-1.5">
                      Enter the 6-digit verification code below to confirm +91 {mobile}.
                    </p>
                  </div>

                  {/* Clearly displayed temporary OTP for local testing */}
                  <div className="p-4 bg-blue-50/70 border border-blue-200/70 rounded-2xl text-center space-y-1">
                    <span className="text-xs font-semibold text-gray-500 uppercase tracking-wider block">
                      Temporary Verification Code
                    </span>
                    <span className="text-3xl font-mono font-extrabold tracking-widest text-[#0066FF]">
                      {generatedOtp}
                    </span>
                  </div>

                  <div>
                    <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-2">
                      Enter 6-Digit Code
                    </label>
                    <input
                      type="text"
                      value={enteredOtp}
                      onChange={(e) => {
                        const val = e.target.value.replace(/\D/g, "").slice(0, 6);
                        setEnteredOtp(val);
                        setOtpError(null);
                      }}
                      placeholder="• • • • • •"
                      maxLength={6}
                      className="w-full text-center tracking-[0.4em] font-mono text-xl py-3.5 bg-[#F5F8FF] border border-gray-200 rounded-2xl focus:outline-none focus:border-[#0066FF] focus:bg-white transition"
                    />
                    {otpError && (
                      <p className="text-xs text-red-500 mt-2 font-medium">
                        {otpError}
                      </p>
                    )}
                  </div>

                  <div className="space-y-3 pt-2">
                    <button
                      type="button"
                      onClick={handleVerifyOtp}
                      disabled={enteredOtp.length !== 6}
                      className="w-full py-4 bg-[#0066FF] text-white rounded-full text-sm font-semibold hover:bg-blue-600 active:scale-[0.99] transition disabled:opacity-40 disabled:cursor-not-allowed shadow-md shadow-blue-500/20"
                    >
                      Verify &amp; Continue
                    </button>

                    <button
                      type="button"
                      onClick={handleRegenerateOtp}
                      className="w-full py-3 bg-gray-50 text-gray-600 rounded-full text-xs font-semibold hover:bg-gray-100 flex items-center justify-center gap-1.5 transition"
                    >
                      <RefreshCw className="w-3.5 h-3.5" />
                      <span>Generate New OTP</span>
                    </button>
                  </div>

                  <div className="pt-2">
                    <button
                      type="button"
                      onClick={() => setStep(1)}
                      className="inline-flex items-center gap-1.5 text-xs font-semibold text-gray-500 hover:text-[#0B1F44] transition"
                    >
                      <ArrowLeft className="w-3.5 h-3.5" />
                      <span>Back</span>
                    </button>
                  </div>
                </div>
              )}

              {/* SCREEN 3 — HOST TYPE */}
              {step === 3 && (
                <div className="space-y-6">
                  <div>
                    <h4 className="text-2xl sm:text-3xl font-extrabold text-[#0B1F44]">
                      Where Will You Host?
                    </h4>
                    <p className="text-sm text-gray-500 mt-1.5">
                      Choose the property type for your charging point.
                    </p>
                  </div>

                  <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                    {/* Individual Card */}
                    <button
                      type="button"
                      onClick={() => setHostType("individual")}
                      className={`p-6 rounded-2xl border-2 text-left transition-all relative ${
                        hostType === "individual"
                          ? "border-[#0066FF] bg-blue-50/30 shadow-md shadow-blue-500/10"
                          : "border-gray-200 hover:border-gray-300 bg-white"
                      }`}
                    >
                      <div className="w-11 h-11 rounded-xl bg-blue-100 text-[#0066FF] flex items-center justify-center mb-3">
                        <User className="w-5 h-5" />
                      </div>
                      <h5 className="font-bold text-[#0B1F44] text-lg mb-1">Individual</h5>
                      <span className="text-xs font-semibold text-[#0066FF] block mb-1">
                        Home or Apartment
                      </span>
                      <p className="text-xs text-gray-500 leading-relaxed">
                        Private driveway, residential parking space, or independent house socket.
                      </p>
                      {hostType === "individual" && (
                        <div className="absolute top-4 right-4 w-6 h-6 rounded-full bg-[#0066FF] text-white flex items-center justify-center">
                          <Check className="w-3.5 h-3.5 stroke-[3]" />
                        </div>
                      )}
                    </button>

                    {/* Commercial Card */}
                    <button
                      type="button"
                      onClick={() => setHostType("commercial")}
                      className={`p-6 rounded-2xl border-2 text-left transition-all relative ${
                        hostType === "commercial"
                          ? "border-[#0066FF] bg-blue-50/30 shadow-md shadow-blue-500/10"
                          : "border-gray-200 hover:border-gray-300 bg-white"
                      }`}
                    >
                      <div className="w-11 h-11 rounded-xl bg-purple-100 text-purple-600 flex items-center justify-center mb-3">
                        <Building className="w-5 h-5" />
                      </div>
                      <h5 className="font-bold text-[#0B1F44] text-lg mb-1">Commercial</h5>
                      <span className="text-xs font-semibold text-purple-600 block mb-1">
                        Business or Commercial Property
                      </span>
                      <p className="text-xs text-gray-500 leading-relaxed">
                        Offices, restaurants, hotels, retail stores, or commercial premises.
                      </p>
                      {hostType === "commercial" && (
                        <div className="absolute top-4 right-4 w-6 h-6 rounded-full bg-[#0066FF] text-white flex items-center justify-center">
                          <Check className="w-3.5 h-3.5 stroke-[3]" />
                        </div>
                      )}
                    </button>
                  </div>

                  <div className="flex items-center justify-between pt-4">
                    <button
                      type="button"
                      onClick={() => setStep(2)}
                      className="inline-flex items-center gap-1.5 px-4 py-2.5 text-xs font-semibold text-gray-500 hover:text-[#0B1F44] transition"
                    >
                      <ArrowLeft className="w-3.5 h-3.5" />
                      <span>Back</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => setStep(4)}
                      className="px-7 py-3.5 bg-[#0066FF] text-white rounded-full text-sm font-semibold hover:bg-blue-600 transition shadow-md shadow-blue-500/20"
                    >
                      Continue
                    </button>
                  </div>
                </div>
              )}

              {/* SCREEN 4 — CHARGING FACILITY */}
              {step === 4 && (
                <div className="space-y-6">
                  <div>
                    <h4 className="text-2xl sm:text-3xl font-extrabold text-[#0B1F44]">
                      What Do You Have?
                    </h4>
                    <p className="text-sm text-gray-500 mt-1.5">
                      Select your charging infrastructure.
                    </p>
                  </div>

                  <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                    {/* Home Socket Card */}
                    <button
                      type="button"
                      onClick={() => setFacilityType("socket")}
                      className={`p-6 rounded-2xl border-2 text-left transition-all relative ${
                        facilityType === "socket"
                          ? "border-[#0066FF] bg-blue-50/30 shadow-md shadow-blue-500/10"
                          : "border-gray-200 hover:border-gray-300 bg-white"
                      }`}
                    >
                      <div className="w-11 h-11 rounded-xl bg-amber-100 text-amber-700 flex items-center justify-center mb-3">
                        <Plug className="w-5 h-5" />
                      </div>
                      <h5 className="font-bold text-[#0B1F44] text-lg mb-1">Home Socket</h5>
                      <p className="text-xs text-gray-500 leading-relaxed">
                        Standard 15A / 16A 3-pin heavy-duty power socket for portable chargers.
                      </p>
                      {facilityType === "socket" && (
                        <div className="absolute top-4 right-4 w-6 h-6 rounded-full bg-[#0066FF] text-white flex items-center justify-center">
                          <Check className="w-3.5 h-3.5 stroke-[3]" />
                        </div>
                      )}
                    </button>

                    {/* EV Charger Card */}
                    <button
                      type="button"
                      onClick={() => setFacilityType("charger")}
                      className={`p-6 rounded-2xl border-2 text-left transition-all relative ${
                        facilityType === "charger"
                          ? "border-[#0066FF] bg-blue-50/30 shadow-md shadow-blue-500/10"
                          : "border-gray-200 hover:border-gray-300 bg-white"
                      }`}
                    >
                      <div className="w-11 h-11 rounded-xl bg-green-100 text-[#22C55E] flex items-center justify-center mb-3">
                        <Zap className="w-5 h-5" />
                      </div>
                      <h5 className="font-bold text-[#0B1F44] text-lg mb-1">EV Charger</h5>
                      <p className="text-xs text-gray-500 leading-relaxed">
                        Dedicated Level 2 AC wallbox or permanent charging station.
                      </p>
                      {facilityType === "charger" && (
                        <div className="absolute top-4 right-4 w-6 h-6 rounded-full bg-[#0066FF] text-white flex items-center justify-center">
                          <Check className="w-3.5 h-3.5 stroke-[3]" />
                        </div>
                      )}
                    </button>
                  </div>

                  {/* Quantity selector if EV Charger */}
                  {facilityType === "charger" && (
                    <div className="p-5 bg-[#F5F8FF] rounded-2xl border border-gray-200 flex items-center justify-between">
                      <div>
                        <h6 className="text-sm font-bold text-[#0B1F44]">
                          How many chargers do you have?
                        </h6>
                        <p className="text-xs text-gray-500 mt-0.5">
                          Specify the number of available charging ports
                        </p>
                      </div>

                      <div className="flex items-center gap-3 bg-white px-3.5 py-2 rounded-full border border-gray-200 shadow-sm">
                        <button
                          type="button"
                          onClick={() => setChargerCount((prev) => Math.max(1, prev - 1))}
                          disabled={chargerCount <= 1}
                          className="w-7 h-7 rounded-full bg-gray-100 flex items-center justify-center hover:bg-gray-200 disabled:opacity-40 transition"
                          aria-label="Decrease charger count"
                        >
                          <Minus className="w-3.5 h-3.5 text-gray-700" />
                        </button>
                        <span className="font-bold text-base text-[#0B1F44] min-w-[24px] text-center font-mono">
                          {chargerCount}
                        </span>
                        <button
                          type="button"
                          onClick={() => setChargerCount((prev) => Math.min(20, prev + 1))}
                          className="w-7 h-7 rounded-full bg-gray-100 flex items-center justify-center hover:bg-gray-200 transition"
                          aria-label="Increase charger count"
                        >
                          <Plus className="w-3.5 h-3.5 text-gray-700" />
                        </button>
                      </div>
                    </div>
                  )}

                  <div className="flex items-center justify-between pt-4">
                    <button
                      type="button"
                      onClick={() => setStep(3)}
                      className="inline-flex items-center gap-1.5 px-4 py-2.5 text-xs font-semibold text-gray-500 hover:text-[#0B1F44] transition"
                    >
                      <ArrowLeft className="w-3.5 h-3.5" />
                      <span>Back</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => setStep(5)}
                      className="px-7 py-3.5 bg-[#0066FF] text-white rounded-full text-sm font-semibold hover:bg-blue-600 transition shadow-md shadow-blue-500/20"
                    >
                      Continue
                    </button>
                  </div>
                </div>
              )}

              {/* SCREEN 5 — PHOTOS */}
              {step === 5 && (
                <div className="space-y-6">
                  <div>
                    <h4 className="text-2xl sm:text-3xl font-extrabold text-[#0B1F44]">
                      Show Us Your Charger.
                    </h4>
                    <p className="text-sm text-gray-500 mt-1.5">
                      {facilityType === "socket"
                        ? "Please upload a photo of your socket. You may also add a photo of the parking space."
                        : chargerCount === 1
                        ? "Please upload a photo of your EV charger."
                        : `Please upload a photo for each of your ${chargerCount} chargers.`}
                    </p>
                  </div>

                  {photoError && (
                    <div className="p-3 bg-red-50 border border-red-200 rounded-xl flex items-center gap-2 text-xs text-red-600">
                      <AlertCircle className="w-4 h-4 shrink-0" />
                      <span>{photoError}</span>
                    </div>
                  )}

                  {/* Uploaded Photos List */}
                  {photos.length > 0 && (
                    <div className="space-y-3">
                      {photos.map((photo, idx) => (
                        <div
                          key={photo.id}
                          className="p-3.5 bg-[#F5F8FF] border border-gray-200 rounded-2xl flex items-center justify-between gap-3"
                        >
                          <div className="flex items-center gap-3">
                            <img
                              src={photo.dataUrl}
                              alt={photo.label}
                              className="w-14 h-14 rounded-xl object-cover border border-gray-200 bg-white"
                            />
                            <div>
                              <span className="text-xs font-bold text-[#0B1F44] block">
                                {photo.label}
                              </span>
                              <span className="text-[11px] text-gray-500 block truncate max-w-[180px]">
                                {photo.name}
                              </span>
                              <span className="text-[10px] text-gray-400">
                                {(photo.size / (1024 * 1024)).toFixed(2)} MB
                              </span>
                            </div>
                          </div>

                          <div className="flex items-center gap-2">
                            <button
                              type="button"
                              onClick={() => handleTriggerReplacePhoto(photo.id)}
                              className="px-2.5 py-1.5 bg-white border border-gray-200 hover:border-gray-300 rounded-lg text-[11px] font-semibold text-gray-700 hover:bg-gray-50 flex items-center gap-1 transition"
                            >
                              <Edit3 className="w-3 h-3" />
                              <span>Replace</span>
                            </button>
                            <button
                              type="button"
                              onClick={() => handleRemovePhoto(photo.id)}
                              className="p-1.5 text-gray-400 hover:text-red-600 rounded-lg transition"
                              aria-label="Remove photo"
                            >
                              <Trash2 className="w-4 h-4" />
                            </button>
                          </div>
                        </div>
                      ))}
                    </div>
                  )}

                  {/* Add Photo Action Area */}
                  {!showPhotoOptions ? (
                    <button
                      type="button"
                      onClick={handleTriggerAddPhoto}
                      className="w-full py-4 border-2 border-dashed border-gray-200 hover:border-[#0066FF] rounded-2xl flex items-center justify-center gap-2 text-sm font-semibold text-[#0066FF] hover:bg-blue-50/20 transition"
                    >
                      <Plus className="w-4 h-4" />
                      <span>Add Photo</span>
                    </button>
                  ) : (
                    <div className="p-5 border-2 border-dashed border-[#0066FF]/40 bg-blue-50/20 rounded-2xl space-y-3">
                      <div className="flex items-center justify-between">
                        <span className="text-xs font-bold text-[#0B1F44] uppercase tracking-wider">
                          {replaceTargetId ? "Replace Photo" : "Select Photo Source"}
                        </span>
                        <button
                          type="button"
                          onClick={() => {
                            setShowPhotoOptions(false);
                            setReplaceTargetId(null);
                          }}
                          className="text-xs text-gray-400 hover:text-gray-600"
                        >
                          Cancel
                        </button>
                      </div>

                      <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                        <button
                          type="button"
                          onClick={() => cameraInputRef.current?.click()}
                          className="p-4 bg-white border border-gray-200 hover:border-[#0066FF] rounded-xl flex items-center justify-center gap-2.5 text-xs font-semibold text-[#0B1F44] hover:bg-blue-50/30 transition shadow-sm"
                        >
                          <Camera className="w-4 h-4 text-[#0066FF]" />
                          <span>Take Photo</span>
                        </button>

                        <button
                          type="button"
                          onClick={() => galleryInputRef.current?.click()}
                          className="p-4 bg-white border border-gray-200 hover:border-[#0066FF] rounded-xl flex items-center justify-center gap-2.5 text-xs font-semibold text-[#0B1F44] hover:bg-blue-50/30 transition shadow-sm"
                        >
                          <ImageIcon className="w-4 h-4 text-[#22C55E]" />
                          <span>Choose from Gallery</span>
                        </button>
                      </div>

                      <p className="text-[11px] text-gray-400 text-center">
                        Supported: JPEG, PNG, WebP • Max 5 MB per photo
                      </p>
                    </div>
                  )}

                  {photos.length === 0 && (
                    <p className="text-xs text-amber-600 font-medium text-center">
                      At least one photo is required to continue.
                    </p>
                  )}

                  <div className="flex items-center justify-between pt-4">
                    <button
                      type="button"
                      onClick={() => setStep(4)}
                      className="inline-flex items-center gap-1.5 px-4 py-2.5 text-xs font-semibold text-gray-500 hover:text-[#0B1F44] transition"
                    >
                      <ArrowLeft className="w-3.5 h-3.5" />
                      <span>Back</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => setStep(6)}
                      disabled={photos.length === 0}
                      className="px-7 py-3.5 bg-[#0066FF] text-white rounded-full text-sm font-semibold hover:bg-blue-600 transition disabled:opacity-40 disabled:cursor-not-allowed shadow-md shadow-blue-500/20"
                    >
                      Continue
                    </button>
                  </div>
                </div>
              )}

              {/* SCREEN 6 — LOCATION */}
              {step === 6 && (
                <div className="space-y-6">
                  <div>
                    <h4 className="text-2xl sm:text-3xl font-extrabold text-[#0B1F44]">
                      Where Is Your Charger?
                    </h4>
                    <p className="text-sm text-gray-500 mt-1.5">
                      Enter the address so drivers can easily navigate to your charger.
                    </p>
                  </div>

                  {locationError && (
                    <div className="p-3 bg-amber-50 border border-amber-200 rounded-xl flex items-center gap-2 text-xs text-amber-800">
                      <AlertCircle className="w-4 h-4 shrink-0 text-amber-600" />
                      <span>{locationError}</span>
                    </div>
                  )}

                  {/* Geolocation Trigger */}
                  <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 p-4 bg-[#F5F8FF] border border-gray-200 rounded-2xl">
                    <div>
                      <span className="text-xs font-bold text-[#0B1F44] block">
                        Pinpoint With Geolocation
                      </span>
                      <p className="text-[11px] text-gray-500">
                        Detect your exact GPS coordinates
                      </p>
                    </div>

                    <button
                      type="button"
                      onClick={handleUseMyLocation}
                      disabled={isLocating}
                      className="inline-flex items-center justify-center gap-2 px-5 py-2.5 bg-[#0066FF] text-white rounded-full text-xs font-semibold hover:bg-blue-600 transition disabled:opacity-50 shadow-sm"
                    >
                      <MapPin className="w-3.5 h-3.5" />
                      <span>{isLocating ? "Detecting..." : "Use My Location"}</span>
                    </button>
                  </div>

                  {/* Coordinates Confirmation */}
                  {coordinates && (
                    <div className="p-3.5 bg-green-50/80 border border-green-200 rounded-2xl flex items-center justify-between text-xs text-green-900">
                      <div className="flex items-center gap-2">
                        <CheckCircle2 className="w-4 h-4 text-[#22C55E] shrink-0" />
                        <span>
                          Coordinates: <strong>{coordinates.lat.toFixed(5)}° N, {coordinates.lng.toFixed(5)}° E</strong>
                        </span>
                      </div>
                      <span className="font-bold text-[#22C55E] text-[11px] uppercase tracking-wider">
                        Confirmed
                      </span>
                    </div>
                  )}

                  {/* Editable Address Fields */}
                  <div className="space-y-3.5">
                    <div>
                      <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-1.5">
                        Street Address / Building *
                      </label>
                      <input
                        type="text"
                        value={address}
                        onChange={(e) => {
                          setAddress(e.target.value);
                          setLocationError(null);
                        }}
                        placeholder="House / Flat No., Street, Landmark"
                        className="w-full px-4 py-3 bg-[#F5F8FF] border border-gray-200 rounded-xl text-sm text-gray-900 focus:outline-none focus:border-[#0066FF] focus:bg-white transition"
                      />
                    </div>

                    <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
                      <div>
                        <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-1.5">
                          Area / Locality
                        </label>
                        <input
                          type="text"
                          value={area}
                          onChange={(e) => setArea(e.target.value)}
                          placeholder="e.g. Gandhipuram"
                          className="w-full px-4 py-3 bg-[#F5F8FF] border border-gray-200 rounded-xl text-sm text-gray-900 focus:outline-none focus:border-[#0066FF] focus:bg-white transition"
                        />
                      </div>

                      <div>
                        <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-1.5">
                          City / Town *
                        </label>
                        <input
                          type="text"
                          value={city}
                          onChange={(e) => {
                            setCity(e.target.value);
                            setLocationError(null);
                          }}
                          placeholder="e.g. Coimbatore"
                          className="w-full px-4 py-3 bg-[#F5F8FF] border border-gray-200 rounded-xl text-sm text-gray-900 focus:outline-none focus:border-[#0066FF] focus:bg-white transition"
                        />
                      </div>

                      <div>
                        <label className="block text-xs font-bold text-gray-700 uppercase tracking-wider mb-1.5">
                          Pincode
                        </label>
                        <input
                          type="text"
                          value={pincode}
                          onChange={(e) => setPincode(e.target.value.replace(/\D/g, "").slice(0, 6))}
                          placeholder="641012"
                          maxLength={6}
                          className="w-full px-4 py-3 bg-[#F5F8FF] border border-gray-200 rounded-xl text-sm text-gray-900 focus:outline-none focus:border-[#0066FF] focus:bg-white transition"
                        />
                      </div>
                    </div>
                  </div>

                  <div className="flex items-center justify-between pt-4">
                    <button
                      type="button"
                      onClick={() => setStep(5)}
                      className="inline-flex items-center gap-1.5 px-4 py-2.5 text-xs font-semibold text-gray-500 hover:text-[#0B1F44] transition"
                    >
                      <ArrowLeft className="w-3.5 h-3.5" />
                      <span>Back</span>
                    </button>
                    <button
                      type="button"
                      onClick={handleLocationSubmit}
                      className="px-7 py-3.5 bg-[#0066FF] text-white rounded-full text-sm font-semibold hover:bg-blue-600 transition shadow-md shadow-blue-500/20"
                    >
                      Continue
                    </button>
                  </div>
                </div>
              )}

              {/* SCREEN 7 — REVIEW */}
              {step === 7 && (
                <div className="space-y-6">
                  <div>
                    <h4 className="text-2xl sm:text-3xl font-extrabold text-[#0B1F44]">
                      Almost Done!
                    </h4>
                    <p className="text-sm text-gray-500 mt-1.5">
                      Review your host information before submitting.
                    </p>
                  </div>

                  {/* Summary Overview */}
                  <div className="bg-[#F5F8FF] p-5 rounded-2xl border border-gray-200 space-y-3.5 text-xs">
                    {/* Mobile */}
                    <div className="flex justify-between items-center py-1 border-b border-gray-200/60">
                      <div>
                        <span className="text-gray-500 block">Mobile Number</span>
                        <span className="font-bold text-[#0B1F44] text-sm">+91 {mobile}</span>
                      </div>
                      <button
                        type="button"
                        onClick={() => setStep(1)}
                        className="text-xs font-semibold text-[#0066FF] hover:underline"
                      >
                        Edit
                      </button>
                    </div>

                    {/* Host Type */}
                    <div className="flex justify-between items-center py-1 border-b border-gray-200/60">
                      <div>
                        <span className="text-gray-500 block">Host Type</span>
                        <span className="font-bold text-[#0B1F44] text-sm capitalize">
                          {hostType === "individual"
                            ? "Individual (Home or Apartment)"
                            : "Commercial (Business Property)"}
                        </span>
                      </div>
                      <button
                        type="button"
                        onClick={() => setStep(3)}
                        className="text-xs font-semibold text-[#0066FF] hover:underline"
                      >
                        Edit
                      </button>
                    </div>

                    {/* Facility */}
                    <div className="flex justify-between items-center py-1 border-b border-gray-200/60">
                      <div>
                        <span className="text-gray-500 block">Charging Facility</span>
                        <span className="font-bold text-[#0B1F44] text-sm">
                          {facilityType === "socket"
                            ? "Home Socket (15A/16A)"
                            : `EV Charger (${chargerCount} port${chargerCount > 1 ? "s" : ""})`}
                        </span>
                      </div>
                      <button
                        type="button"
                        onClick={() => setStep(4)}
                        className="text-xs font-semibold text-[#0066FF] hover:underline"
                      >
                        Edit
                      </button>
                    </div>

                    {/* Photos */}
                    <div className="py-1 border-b border-gray-200/60">
                      <div className="flex justify-between items-center mb-2">
                        <span className="text-gray-500">
                          Uploaded Photos ({photos.length})
                        </span>
                        <button
                          type="button"
                          onClick={() => setStep(5)}
                          className="text-xs font-semibold text-[#0066FF] hover:underline"
                        >
                          Edit
                        </button>
                      </div>
                      <div className="flex gap-2.5 overflow-x-auto pb-1">
                        {photos.map((photo) => (
                          <img
                            key={photo.id}
                            src={photo.dataUrl}
                            alt={photo.label}
                            className="w-14 h-14 rounded-xl object-cover border border-gray-200 bg-white shrink-0"
                          />
                        ))}
                      </div>
                    </div>

                    {/* Location */}
                    <div className="flex justify-between items-start py-1">
                      <div>
                        <span className="text-gray-500 block">Location</span>
                        <span className="font-bold text-[#0B1F44] text-sm block">
                          {address}, {area ? `${area}, ` : ""}{city} {pincode ? `- ${pincode}` : ""}
                        </span>
                        {coordinates && (
                          <span className="text-[11px] text-gray-500 block mt-0.5">
                            GPS: {coordinates.lat.toFixed(5)}° N, {coordinates.lng.toFixed(5)}° E
                          </span>
                        )}
                      </div>
                      <button
                        type="button"
                        onClick={() => setStep(6)}
                        className="text-xs font-semibold text-[#0066FF] hover:underline shrink-0"
                      >
                        Edit
                      </button>
                    </div>
                  </div>

                  <div className="flex items-center justify-between pt-4">
                    <button
                      type="button"
                      onClick={() => setStep(6)}
                      className="inline-flex items-center gap-1.5 px-4 py-2.5 text-xs font-semibold text-gray-500 hover:text-[#0B1F44] transition"
                    >
                      <ArrowLeft className="w-3.5 h-3.5" />
                      <span>Back</span>
                    </button>
                    <button
                      type="button"
                      onClick={handleFinalSubmit}
                      className="px-8 py-3.5 bg-[#0066FF] text-white rounded-full text-sm font-semibold hover:bg-blue-600 active:scale-95 transition shadow-md shadow-blue-500/20"
                    >
                      Submit
                    </button>
                  </div>
                </div>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  );
};
