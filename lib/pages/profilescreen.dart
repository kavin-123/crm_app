import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class ProfileScreen extends StatefulWidget {
  final String? name;
  final String? email;
  final String? profileImageUrl;

  const ProfileScreen({
    Key? key,
    this.name,
    this.email,
    this.profileImageUrl,
  }) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? imageUrl;
  final currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    loadProfileData();
  }

  void loadProfileData() async {
    if (currentUser == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser!.uid)
        .get();

    setState(() {
      final String? fetchedImageUrl = doc.data()?['profileImage'] as String?;
      if (fetchedImageUrl != null && fetchedImageUrl.isNotEmpty) {
        imageUrl = fetchedImageUrl;
      } else {
        imageUrl = null;
      }
    });
  }

  Future<void> pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return;

    File imageFile = File(pickedFile.path);

    // Upload to Firebase Storage
    final ref = FirebaseStorage.instance
        .ref()
        .child('profile_images')
        .child('${currentUser!.uid}.jpg');

    try {
      await ref.putFile(imageFile);
    } catch (e) {
      print(e);
    }

    // Get URL
    String downloadUrl = await ref.getDownloadURL();

    // Save URL to Firestore
    await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser!.uid)
        .set({'profileImage': downloadUrl}, SetOptions(merge: true));

    setState(() {
      imageUrl = downloadUrl;
    });
  }

  Future<void> logoutUser(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Logout failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(currentUser!.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey,
                    child: CircularProgressIndicator(),
                  );
                }

                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey,
                    child: Icon(Icons.person, size: 60),
                  );
                }

                var data = snapshot.data!.data() as Map<String, dynamic>;
                String? profileImage = data['profileImage'];

                return CircleAvatar(
                  radius: 60,
                  backgroundImage: (widget.profileImageUrl != null &&
                          widget.profileImageUrl!.isNotEmpty)
                      ? NetworkImage(widget.profileImageUrl!)
                      : null,
                  child: (profileImage == null || profileImage.isEmpty)
                      ? const Icon(Icons.person, size: 60)
                      : null,
                  backgroundColor: Colors.grey[200],
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              widget.name ?? 'No Name',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.email ?? '',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text("Edit Profile"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                pickAndUploadImage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text("Change Password"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                "Logout",
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                logoutUser(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
