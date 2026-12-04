import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'features/auth/data/repositories/firebase_auth_repository.dart';
import 'features/posts/data/repositories/firestore_post_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(LostFoundApp(
    authRepository: FirebaseAuthRepository(FirebaseAuth.instance),
    postRepository: FirestorePostRepository(FirebaseFirestore.instance),
  ));
}
