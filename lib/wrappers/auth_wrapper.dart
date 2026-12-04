import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../screens/auth/login_screen.dart';
import '../screens/home/admin_home_screen.dart';
import '../screens/home/participant_home_screen.dart';

/// Wrapper yang menangani state autentikasi dan mengarahkan user ke screen yang sesuai
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // Loading state saat mengecek auth state
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Belum login -> tampilkan Login Screen
        if (!authSnapshot.hasData || authSnapshot.data == null) {
          return const LoginScreen();
        }

        // Sudah login -> ambil profil user dari Firestore
        final uid = authSnapshot.data!.uid;
        return FutureBuilder<UserModel?>(
          future: context.read<AuthService>().getUserProfile(uid),
          builder: (context, profileSnapshot) {
            // Loading profil
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // Error atau profil tidak ditemukan - buat profil default
            if (profileSnapshot.hasError || !profileSnapshot.hasData || profileSnapshot.data == null) {
              // Coba buat profil default berdasarkan Firebase Auth data
              final user = authSnapshot.data!;
              final defaultProfile = UserModel(
                uid: user.uid,
                displayName: user.displayName ?? user.email?.split('@')[0] ?? 'User',
                email: user.email ?? '',
                phone: null,
                role: 'participant', // Default role
                createdAt: Timestamp.now(),
                updatedAt: Timestamp.now(),
              );
              
              // Simpan ke Firestore secara async (fire and forget)
              context.read<AuthService>().updateUserProfile(
                uid: user.uid,
                displayName: defaultProfile.displayName,
                phone: null,
              ).catchError((e) {
                debugPrint('Gagal membuat profil default: $e');
              });

              // Arahkan ke dashboard participant (default)
              return const ParticipantHomeScreen();
            }

            final userProfile = profileSnapshot.data!;

            // Arahkan ke dashboard sesuai role
            if (userProfile.isAdmin) {
              return const AdminHomeScreen();
            } else {
              return const ParticipantHomeScreen();
            }
          },
        );
      },
    );
  }
}