
import "server-only";

import {
  applicationDefault,
  cert,
  getApps,
  initializeApp,
} from "firebase-admin/app";

import { getFirestore } from "firebase-admin/firestore";

const existingApps = getApps();

const adminApp =
  existingApps.length > 0
    ? existingApps[0]
    : initializeApp({
        credential:
          process.env.FIREBASE_PROJECT_ID &&
          process.env.FIREBASE_CLIENT_EMAIL &&
          process.env.FIREBASE_PRIVATE_KEY
            ? cert({
                projectId: process.env.FIREBASE_PROJECT_ID,
                clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
                privateKey: process.env.FIREBASE_PRIVATE_KEY.replace(
                  /\\n/g,
                  "\n"
                ),
              })
            : applicationDefault(),
      });

export const adminDb = getFirestore(adminApp, "powerbunk");
