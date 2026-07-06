import 'dart:io';
import 'package:ehotelfix/homepagemanager.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:image_picker/image_picker.dart';

class AddUser extends StatefulWidget {

  final String category;
  final String currentUserId;
  final String currentUserRole;


  const AddUser({
    super.key,
    required this.category,
    required this.currentUserId,
    required this.currentUserRole,
  });

  @override
  State<AddUser> createState() => _AddUserState();
}

class _AddUserState extends State<AddUser> {

  final _formKey = GlobalKey<FormState>();
  final userIdController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  File? selectedImage;
  final ImagePicker picker = ImagePicker();

  Future<void> pickImage() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<String> uploadImage(
      String user_id,)
  async {
    if (selectedImage == null) {
      return "";
    }

    final ref = FirebaseStorage.instance.ref().child("profilePictures").child("$user_id.jpg");
    await ref.putFile(selectedImage!);
    return await ref.getDownloadURL();
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    int maxlines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxlines,
          validator: validator,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFD6EAF8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 15,
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Future<void> createUser() async {

    String user_id = userIdController.text.trim();
    String imageUrl = await uploadImage(user_id);

    await FirebaseFirestore.instance
      .collection('users')
      .doc(user_id)
      .set({
      'user_id': user_id,
      'name': nameController.text,
      'email': emailController.text,
      'phone': phoneController.text,
      'role' : widget.category,
      'password': '${user_id}@123',
      'firstLogin': true,
      'imageUrl': imageUrl,
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0288D1),
        title: Text('${widget.category} List',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
            ),
        ),
          actions: [
            IconButton(
              icon: const Icon(Icons.home_filled, color: Colors.white),
              onPressed: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => Homepagemanager(currentUserRole: 'manager', currentUserId: widget.currentUserId,)),
                );
              },
            )
          ]
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Form(
          key: _formKey,
        child: Column(
          children: [

            buildField(
              label: "USER ID",
              controller: userIdController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "User ID is required";
                }
                return null;
              },
            ),

            buildField(
              label: "NAME",
              controller: nameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Name is required";
                }
                return null;
              },
            ),

            buildField(
              label: "EMAIL",
              controller: emailController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Email is required";
                }
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim())) {
                  return "Enter a valid email";
                }
                return null;
              },
            ),

            buildField(
              label: "PHONE",
              controller: phoneController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Phone Number is required";
                }
                if (!RegExp(r'^[0-9]{10,11}$').hasMatch(value.trim())) {
                  return "Enter a valid phone number";
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            const Text("PROFILE PICTURE",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            ),
            const SizedBox(height: 8),

            GestureDetector(
              onTap: pickImage,

              child: CircleAvatar(
                radius: 50,
                backgroundImage: selectedImage != null ? FileImage(selectedImage!):null,
                child: selectedImage == null
                  ? const Icon(Icons.camera_alt_rounded, size: 50, color: Colors.white)
                  : null,
              ),
            ),

            ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    createUser();
                  }
                },
                child: const Text("ADD"),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
