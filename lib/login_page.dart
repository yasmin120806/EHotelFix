import 'package:ehotelfix/changepassword.dart';
import 'package:flutter/material.dart' hide NotificationListener;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

import 'homepagestaff.dart';
import 'homepagetechs.dart';
import 'homepagemanager.dart';
import 'notification_listener.dart';

String hashPassword(String password) {
  return sha256.convert(utf8.encode(password)).toString();
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  bool hidePassword = true;
  final idController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> login() async {

    final user_id = idController.text.trim();
    final password = passwordController.text.trim();

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user_id)
        .get();

    if (!doc.exists) {
      showError("User not found");
      return;
    }

    final data = doc.data()!;

    if (data['password'] != hashPassword(password)) {
      showError("Wrong password");
      return;
    }

    final role = data['role'];
    final firstLogin = data['firstLogin'] ?? false;

    if (firstLogin == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ChangePassword(
                user_id: user_id,
                role: role,
            ),
        ),
      );
      return;
    }

    if (role == 'staff') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => Homepagestaff(currentUserId: user_id, currentUserRole: 'staff',),
        ),
          (route) => false,
      );
    }

    else if (role == 'technician') {
      NotificationListener.startListening(user_id);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => Homepagetechs(currentUserId: user_id, currentUserRole: 'technician',),
        ),
          (route) => false,
      );
    }

    else if (role == 'manager') {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => Homepagemanager(currentUserRole: 'manager', currentUserId: user_id,),
        ),
          (route) => false,
      );
    }
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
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
            fontSize: 18,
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
        const SizedBox(height:20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
              child: Opacity(
                  opacity: 0.15,
                  child: Image.asset("assets/images/EHOTEL.jpg", fit: BoxFit.cover,
                  ),
              ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child:Center(
              child:Container(
                width: 330,
                height: 470,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Color(0xFFE0F7FA),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "EHOTELFIX", style: TextStyle(
                      color: Colors.black,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height:30),

                    buildField(
                        label: "USER ID",
                        controller: idController
                    ),

                    const Text("PASSWORD"),
                    TextField(
                        controller: passwordController,
                        obscureText: hidePassword,
                      decoration: InputDecoration(
                        suffixIcon: IconButton(
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                        ),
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

                    const SizedBox(height:15),

                    ElevatedButton(
                        onPressed: login,
                        style: ElevatedButton.styleFrom(
                          fixedSize: const Size(150,70),
                        ),
                        child: const Text("LOGIN",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
