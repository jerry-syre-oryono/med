import 'package:appwrite/appwrite.dart';
import 'package:flutter/material.dart';
import 'appwrite_client.dart';

class AuthService {
  final Account account = AppwriteService().account;
  final Databases db = AppwriteService().databases;

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    try {
      debugPrint('Starting signUp for $email');
      // Create user
      await account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: fullName,
      );
      debugPrint('User account created');
      
      // Login
      await account.createEmailPasswordSession(email: email, password: password);
      debugPrint('Session created');
      
      final user = await account.get();
      debugPrint('Fetched user ID: ${user.$id}');
      
      // Create user document
      await db.createDocument(
        databaseId: 'medminder_db',
        collectionId: 'users',
        documentId: user.$id,
        data: {
          'role': role,
          'full_name': fullName,
          'consent_given_at': DateTime.now().toIso8601String(),
          'fcm_tokens': [],
        },
      );
      debugPrint('User document created in database');
    } catch (e) {
      debugPrint('signUp Error: $e');
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      debugPrint('Logging in $email...');
      await account.createEmailPasswordSession(email: email, password: password);
      debugPrint('Login successful');
    } catch (e) {
      debugPrint('login Error: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await account.deleteSession(sessionId: 'current');
      debugPrint('Logged out');
    } catch (e) {
      debugPrint('logout Error: $e');
      rethrow;
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      await account.get();
      return true;
    } catch (e) {
      debugPrint('isLoggedIn check failed: Not logged in');
      return false;
    }
  }

  Future<String> getCurrentUserId() async {
    final user = await account.get();
    return user.$id;
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      debugPrint('Fetching current user info...');
      final user = await account.get();
      debugPrint('User account found: ${user.$id}');
      
      final doc = await db.getDocument(
        databaseId: 'medminder_db',
        collectionId: 'users',
        documentId: user.$id,
      );
      debugPrint('User document found: ${doc.data}');
      return doc.data;
    } catch (e) {
      debugPrint('getCurrentUser Error: $e');
      rethrow;
    }
  }
}
