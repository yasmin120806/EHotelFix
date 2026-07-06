import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'taskassign.dart';
import 'homepagemanager.dart';

class TaskManager extends StatelessWidget {

  final String currentUserId;
  final String currentUserRole;

  const TaskManager({
    super.key,
    required this.currentUserId,
    required this.currentUserRole,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0277BD),
        centerTitle: true,
        title: const Text('TASK MANAGER',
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
                MaterialPageRoute(builder: (_) => Homepagemanager(currentUserRole: 'manager', currentUserId: currentUserId,)),
              );
            },
          )
        ]
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildSectionTitle("RECENT"),
            buildComplaintList("Pending"),
            buildSectionTitle("ASSIGNED"),
            buildComplaintList("Assigned"),
            buildSectionTitle("UPDATED"),
            buildComplaintList("Completed"),
            const SizedBox(height: 30),
          ]
        ),
      )
    );
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 15,
        top: 20,
        bottom: 10,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget buildComplaintList(String status) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('complaints').where('status', isEqualTo: status).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text("No Complaints"),
          );
          }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            data['id'] = docs[index].id;
            return buildComplaintCard(
              context,
              data,
            );
          }
        );
      }
    );
  }

  Widget buildComplaintCard(
      BuildContext context,
      Map<String, dynamic> data,
      ){
    Color color;

    switch(data['status']) {
      case 'Pending': color = Colors.orange;
      break;
      case 'In Progress': color = Colors.yellow;
      break;
      case 'Completed': color = Colors.green;
      break;
      default: color = Colors.black12;
    }
    return GestureDetector(
      onTap:(){
        Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => TaskDetails(
              complaintData: data,
            ),
            ),
        );
      },

      child: Card(
        color: color,
        margin: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 8,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
       ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Room ${data['roomnum']}", style: TextStyle(fontSize: 20, color: Colors.white),),
              const SizedBox(height: 6),
              Text("Asset ID: ${data['assetID']}", style: TextStyle(fontSize: 18, color: Colors.white),),
              const SizedBox(height: 6),
              Text("Description: ${data['description']}", style: TextStyle(fontSize: 18, color: Colors.white),),
              const SizedBox(height: 6),
              Text(data['status'], style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),),
            ],
          ),

      ),
    )
    );
  }
}
