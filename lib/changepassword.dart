import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

String hashPassword(String password) {
  return sha256.convert(utf8.encode(password)).toString();
}

class ChangePassword extends StatefulWidget {

  final String user_id;
  final String role;

  const ChangePassword({
    super.key,
    required this.user_id,
    required this.role,
  });

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {

  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  Future<void> savePassword() async {
    if(passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password don't match"),
        ),
      );
      return;
    }
    await FirebaseFirestore.instance.collection('users').doc(widget.user_id).update({
      'password': hashPassword(passwordController.text),
      'firstLogin': false,
    });
    Navigator.pop(context);
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    int maxlines = 1,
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
        TextField(
          controller: controller,
          maxLines: maxlines,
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
      ]
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CHANGE PASSWORD"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            buildField(
              label: "NEW PASSWORD",
              controller: passwordController,
            ),

            buildField(
              label: "CONFIRM PASSWORD",
              controller: confirmPasswordController,
            ),

            ElevatedButton(
                onPressed: savePassword,
                child: const Text("SAVE"),
            ),
          ],
        ),
      ),
    );
  }
}

