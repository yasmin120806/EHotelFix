import 'package:ehotelfix/login_page.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'assetType.dart';
import 'contact_category.dart';
import 'taskmanager.dart';
import 'complaintShistory.dart';
import 'notificationpage.dart';
import 'notifcationservice.dart';

class Homepagemanager extends StatefulWidget {

  final String currentUserRole;
  final String currentUserId;

  const Homepagemanager({
    super.key,
    required this.currentUserRole,
    required this.currentUserId,
  });

  @override
  State<Homepagemanager> createState() => _HomepagemanagerState();
}

class _HomepagemanagerState extends State<Homepagemanager> {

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
        _buildHomeContentManager(context), // 0 homepage
        ComplaintShistory(currentUserRole: widget.currentUserRole, currentUserId: widget.currentUserId,), // 1 complaint history
        TaskManager(currentUserId: widget.currentUserId, currentUserRole: 'manager' ), //2 task
        ContactCategory(currentUserRole: widget.currentUserRole, currentUserId: widget.currentUserId), // 3 contact category/list)
        AssetType(currentUserRole: 'manager', assetType: '', currentUserId: widget.currentUserId,), // 4 asset type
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

    Widget _buildHomeContentManager(BuildContext context) {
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

                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Text("Loading...");
                          }

                          if (snapshot.hasError) {
                            return const Text("Error loading data");
                          }

                          if (!snapshot.hasData || !snapshot.data!.exists) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Hello!", style: TextStyle(fontSize: 16)),
                                Text(
                                  "ID: ${widget.currentUserId} (Not Found)",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            );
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
                                data["name"] ?? "Manager",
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
                          builder: (_) => NotificationPage(currentUserId: widget.currentUserId, currentUserRole: widget.currentUserRole,),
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
                    //complaint histories
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF0277BD), //tukar kaler please
                          foregroundColor: Colors.black,
                          fixedSize: const Size(280, 135),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          )
                      ),
                      child: const Text("COMPLAINT HISTORIES", style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)
                      ),
                      onPressed: () {
                        _goToTab(1);
                      },
                    ),
                    const SizedBox(height: 35),

                    //task 0xFF0277BD
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF0277BD),
                          foregroundColor: Colors.black,
                          fixedSize: const Size(280, 135),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          )
                      ),
                      child: const Text("TASK", style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)
                      ),
                      onPressed: () {
                        _goToTab(2);
                      },
                    ),
                    const SizedBox(height: 35),

                    //contact 0xFF29B6F6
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
                        _goToTab(3);
                      },
                    ),
                    const SizedBox(height: 35),

                    //assets 0xFF81D4f4
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF81D4f4),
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
                        _goToTab(4);
                      },
                    ),
                    const SizedBox(height: 35),


                    // Right side: Log Out Button Action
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
