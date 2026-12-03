import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

/// Our Firestore database is named "powerbunk", not "(default)".
FirebaseFirestore powerbunkDb() => FirebaseFirestore.instanceFor(
  app: Firebase.app(),
  databaseId: 'powerbunk',
);