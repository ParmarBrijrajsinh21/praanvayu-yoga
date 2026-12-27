import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final picker = ImagePicker();

  File? selectedImage;
  String? savedImage;
  bool loading = false;

  Future<bool> requestGalleryPermission() async {
    final status = await Permission.photos.request();

    if (status.isGranted || status.isLimited) return true;

    if (status.isPermanentlyDenied) {
      if (!mounted) return false;

      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Permission Required'),
          content: const Text('Please enable photo permission from Settings.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
      return false;
    }

    return false;
  }

  Future<void> chooseImage(ImageSource source) async {
    if (source == ImageSource.gallery) {
      final allowed = await requestGalleryPermission();
      if (!allowed) return;
    }

    final image = await picker.pickImage(
      source: source,
      maxWidth: 300,
      imageQuality: 60,
    );

    if (image == null) return;

    setState(() {
      selectedImage = File(image.path);
    });
  }

  Future<void> uploadImage() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || selectedImage == null) return;

    setState(() => loading = true);

    try {
      final bytes = await selectedImage!.readAsBytes();
      final base64Image = base64Encode(bytes);

      if (base64Image.length >= 100000) {
        throw Exception('Image must be smaller than 100 KB.');
      }

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'email': user.email,
        'profileImage': base64Image,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile photo saved')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Upload failed: $e')));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> loadImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (doc.exists && mounted) {
      setState(() {
        savedImage = doc.data()?['profileImage'];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadImage();
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;

    if (selectedImage != null) {
      imageProvider = FileImage(selectedImage!);
    } else if (savedImage != null && savedImage!.isNotEmpty) {
      imageProvider = MemoryImage(base64Decode(savedImage!));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 65,
              backgroundImage: imageProvider,
              child: imageProvider == null
                  ? const Icon(Icons.person, size: 60)
                  : null,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => chooseImage(ImageSource.gallery),
              child: const Text('Choose from Gallery'),
            ),
            ElevatedButton(
              onPressed: () => chooseImage(ImageSource.camera),
              child: const Text('Take Photo'),
            ),
            ElevatedButton(
              onPressed: loading ? null : uploadImage,
              child: Text(loading ? 'Saving...' : 'Save Profile Photo'),
            ),
          ],
        ),
      ),
    );
  }
}
