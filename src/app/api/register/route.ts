import { NextRequest, NextResponse } from "next/server";
import { FieldValue } from "firebase-admin/firestore";
import { adminDb } from "@/lib/firebaseAdmin";

export const runtime = "nodejs";

export async function POST(request: NextRequest) {
  try {
    // Prevent excessively large request bodies
    const rawBody = await request.text();

    if (rawBody.length > 2048) {
      return NextResponse.json(
        { error: "Request is too large." },
        { status: 413 }
      );
    }

    const body = JSON.parse(rawBody);

    const name =
      typeof body.name === "string"
        ? body.name.trim()
        : "";

    const mobile =
      typeof body.mobile === "string"
        ? body.mobile.trim()
        : "";

    const type = body.type;
    const consent = body.consent === true;

    // Validate name
    if (
      name.length < 2 ||
      name.length > 100 ||
      !/^[\p{L}][\p{L}\p{M} .'-]*$/u.test(name)
    ) {
      return NextResponse.json(
        { error: "Please enter a valid name." },
        { status: 400 }
      );
    }

    // Validate Indian mobile number
    if (!/^[6-9]\d{9}$/.test(mobile)) {
      return NextResponse.json(
        { error: "Enter a valid 10-digit mobile number." },
        { status: 400 }
      );
    }

    // Validate registration type
    if (
      type !== "early_access" &&
      type !== "host"
    ) {
      return NextResponse.json(
        { error: "Invalid registration type." },
        { status: 400 }
      );
    }

    // Validate consent
    if (!consent) {
      return NextResponse.json(
        { error: "Consent is required." },
        { status: 400 }
      );
    }

    // Validate host type if registration is for host
    const hostType = body.hostType;
    if (type === "host") {
      if (hostType !== "Individual" && hostType !== "Commercial") {
        return NextResponse.json(
          { error: "Please select a valid Host Type (Individual or Commercial)." },
          { status: 400 }
        );
      }
    }

    // Select the correct Firestore collection
    const collectionName =
      type === "early_access"
        ? "early_access"
        : "host_interests";

    // Build document data for Firestore
    const docData: Record<string, unknown> = {
      name,
      mobile,
      countryCode: "+91",
      type,
      consent,
      createdAt: FieldValue.serverTimestamp(),
    };

    if (type === "host") {
      docData.hostType = hostType;
    }

    // Save registration to Firebase
    await adminDb.collection(collectionName).add(docData);

    return NextResponse.json(
      {
        success: true,
        message: "Registration saved successfully.",
      },
      { status: 201 }
    );

  } catch (error) {
    if (error instanceof SyntaxError) {
      return NextResponse.json(
        { error: "Invalid request format." },
        { status: 400 }
      );
    }

    console.error("Registration API error:", error);

    return NextResponse.json(
      {
        success: false,
        error: "Unable to save registration. Please try again.",
      },
      { status: 500 }
    );
  }
}