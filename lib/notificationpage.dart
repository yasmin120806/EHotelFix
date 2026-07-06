import 'package:ehotelfix/taskassign.dart';
import 'package:ehotelfix/tasktechnician.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationPage extends StatelessWidget {

  final String currentUserId;
  final String currentUserRole;


  const NotificationPage({
    super.key,
    required this.currentUserId,
    required this.currentUserRole,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("notifications")
            .where("to", isEqualTo: currentUserId)
            .orderBy("timestamp", descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("No notifications"),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final data =
              docs[index].data() as Map<String, dynamic>;

              return ListTile(
                  onTap: () async {
                    await docs[index].reference.update({
                      "isRead": true,
                    });
                    if (data["type"] == "task") {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TechnicianTask(currentUserId: currentUserId, currentUserRole: currentUserRole,),
                        ),
                      );
                    } else if (data["type"] == "complaint") {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TaskDetails(complaintData: data),
                        ),
                      );
                    }

                  },

                leading: Icon(
                    Icons.notifications,
                  color: data["isRead"] ? Colors.grey : Colors.blue,
                ),

                title: Text(data["title"],
                style: TextStyle(
                  fontWeight: data["isRead"]
                      ? FontWeight.normal
                      : FontWeight.bold,
                ),
                ),

                subtitle: Text(data["message"]),

                trailing: Text(
                  (data["timestamp"] as Timestamp)
                      .toDate()
                      .toString()
                      .substring(0, 16),
                ),
              );
            },
          );
        },
      ),
    );
  }
}