import 'package:ehotelfix/login_page.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'notifcationservice.dart';
import 'notificationpage.dart';
import 'complaintform.dart';
import 'contact_category.dart';
import 'complainThistory.dart';
import 'assetType.dart';

class Homepagestaff extends StatefulWidget {

  final String currentUserId;
  final String currentUserRole;

  const Homepagestaff({
    super.key,
    required this.currentUserId,
    required this.currentUserRole,
  });
  
  @override
  State<Homepagestaff> createState() => _HomepagestaffState();
}

class _HomepagestaffState extends State<Homepagestaff> {

  final PageController _pageController = PageController();

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    NotificationService.checkReplacementDates();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToTab(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Confirm Logout"),
          content: const Text("Are you sure you want to log out of EHOTELFIX?"),
          actions: [
            TextButton(
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text("Logout"),
              onPressed: () {
                // Close the dialog box
                Navigator.pop(context);

                // Clear routing history and boot user back to the LoginPage
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                      (route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

    @override
    Widget build(BuildContext context) {
    NotificationService.checkReplacementDates();
      final pages = [
        _buildHomeContentStaff(context), // 0 homepage
        ComplaintForm(currentUserId: widget.currentUserId, currentUserRole: widget.currentUserRole), // 1 complaint form
        ContactCategory(currentUserRole: 'staff', currentUserId: widget.currentUserId,), // 2 contact category/list
        AssetType(currentUserRole: 'staff', assetType: '', currentUserId: widget.currentUserId,), // 3 asset type
        Complainthistory(currentUserRole: 'staff', currentUserId: widget.currentUserId), // 4 complaint history
      ];

      return Scaffold(
        backgroundColor: Color(0xFFE1F5FE),
        body: SafeArea(
          child: Stack(
            children: [
              Container(color: Color(0xFFE1F5FE)),
              Positioned.fill(
                child: Opacity(
                  opacity: 0.15,
                  child: Image.asset("assets/images/EHOTEL.jpg", fit: BoxFit.cover,
                  ),
                ),
              ),
              PageView(
                controller: _pageController,
                children: pages,
              ),
            ],
          ),
        ),
      );
    }

    Widget _buildHomeContentStaff(BuildContext context) {
      return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //HEADER
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Icon(Icons.person),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance
                          .collection("users")
                          .doc(widget.currentUserId)
                          .get(),
                      builder: (context, snapshot) {

                        if (!snapshot.hasData) {
                          return const Text("Loading...");
                        }

                        final data =
                        snapshot.data!.data() as Map<String, dynamic>;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Hello!",
                              style: TextStyle(fontSize: 16),
                            ),

                            Text(
                              data["name"] ?? "Staff",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NotificationPage(currentUserId: widget.currentUserId, currentUserRole: widget.currentUserRole
                            ,),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 45),

              Center(
                child:Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    //complaint form
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF0277BD),
                        foregroundColor: Colors.black,
                        fixedSize: const Size(280, 135),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        )
                      ),
                      child: const Text("DAMAGE EQUIPMENT\n COMPLAINT FORM", style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)
                      ),
                      onPressed: () {
                        _goToTab(1);
                      },
                    ),
                    const SizedBox(height: 35),

                    //contact list
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF0288D1),
                          foregroundColor: Colors.black,
                          fixedSize: const Size(280, 135),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          )
                      ),
                      child: const Text("CONTACT LIST", style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)
                      ),
                      onPressed: () {
                        _goToTab(2);
                      },
                    ),
                    const SizedBox(height: 35),

                    //assets 0xFF29B6F6
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF29B6F6),
                          foregroundColor: Colors.black,
                          fixedSize: const Size(280, 135),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          )
                      ),
                      child: const Text("ASSET LIST", style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)
                      ),
                      onPressed: () {
                        _goToTab(3);
                      },
                    ),
                    const SizedBox(height: 35),

                    //history(0xFF81D4f4)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF81D4f4),
                          foregroundColor: Colors.black,
                          fixedSize: const Size(280, 135),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          )
                      ),
                      child: const Text("COMPLAINT HISTORY", style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)
                      ),
                      onPressed: () {
                        _goToTab(4);
                      },
                    ),
                    const SizedBox(height: 35),

                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      icon: const Icon(Icons.logout, size: 20),
                      label: const Text("LOGOUT",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),),
                      onPressed: () => _showLogoutDialog(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
      );
    }
}
