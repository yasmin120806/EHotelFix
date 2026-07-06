import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ehotelfix/homepagestaff.dart';
import 'package:ehotelfix/homepagetechs.dart';

class Complainthistory extends StatelessWidget {

  final String currentUserRole;
  final String currentUserId;

  const Complainthistory({
    super.key,
    required this.currentUserRole,
    required this.currentUserId
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF81D4f4),
        centerTitle: true,
        title: const Text("COMPLAINT HISTORY",
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontFamily: 'Roboto',
        ),
        ),
        actions : <Widget>[
          IconButton(
            icon: const Icon(Icons.home_filled, color: Colors.white),
            onPressed: (){

              Widget destination;

              switch(currentUserRole) {
                case 'staff':
                  destination = Homepagestaff(currentUserId: currentUserId, currentUserRole: 'staff',);
                  break;
                case 'technician':
                  destination = Homepagetechs(currentUserId: currentUserId, currentUserRole: 'technician',);
                  break;
                default:
                  destination = Homepagestaff(currentUserId: currentUserId, currentUserRole: '',);
              }

              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => destination),
              );
            },
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('complaints').where('reportedBy', isEqualTo: currentUserId,).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
            final docs = snapshot.data!.docs;

            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context,index) {
                final data = docs[index].data() as Map<String, dynamic>;
                return buildComplaintCard(
                  context,
                    data,
                );
              }
            );
          }
      ),
    );
  }

  Widget buildComplaintCard(
      BuildContext context,
      Map<String, dynamic> data,
      ) {
    final Timestamp reported = data['dateReported'] as Timestamp;
    final DateTime reportedDate = reported.toDate();

    Color statusColor;

    switch(data['status']) {
      case 'Pending': statusColor = Colors.orange;
      break;
      case 'In Progress': statusColor = Colors.yellow;
      break;
      case 'Completed': statusColor = Colors.green;
      break;
      default: statusColor = Colors.black12;
    }
    return Container(
      margin: const EdgeInsets.all(12),
      width: 300,
      height: 500,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: statusColor,
      ),
      child:Card(
        color: statusColor,
        child: ListTile(
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              if(data['imageUrl'] != null && data['imageUrl'] != '')
                ClipRRect(borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  data['imageUrl'],
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),

              Text(data['assetType'] ?? '', style: TextStyle(fontSize: 20, color: Colors.white),),

              Text("Room Number: ${data['roomnum']}", style: TextStyle(fontSize: 18, color: Colors.white),),
              Text("Asset ID: ${data['assetID']}", style: TextStyle(fontSize: 18, color: Colors.white),),
              Text("Description: ${data['description']}", style: TextStyle(fontSize: 18, color: Colors.white),),
              Text("Date Reported: ${reportedDate.day}/${reportedDate.month}/${reportedDate.year}", style: TextStyle(fontSize: 18, color: Colors.white),),

              const SizedBox(height: 8),

              Text("Status: ${data['status']}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 20,
              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
