import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'homepagetechs.dart';
import 'repairreport.dart';

class TechnicianTask extends StatefulWidget {
  final String currentUserId;
  final String currentUserRole;


  const TechnicianTask({
    super.key,
    required this.currentUserId,
    required this.currentUserRole,
  });

  @override
  State<TechnicianTask> createState() => _TechnicianTaskState();
}

class _TechnicianTaskState extends State<TechnicianTask> {
  Map<String, dynamic> complaintData = {};

  @override
  void initState() {
    super.initState();
    print("Current technician = ${widget.currentUserId}");
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(backgroundColor: Color(0xFF039BE5),
          centerTitle: true,
          title: const Text("REPAIR TASK",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
            ),
          ),
          actions: <Widget>[
            IconButton(
              icon: const Icon(Icons.home_filled, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Homepagetechs(currentUserId: widget.currentUserId, currentUserRole: widget.currentUserRole,)),
                );
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: "New"),
              Tab(text: "Finished"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            newTasks(),
            finishedTasks(),
          ],
        ),
      ),
    );
  }

  Widget newTasks() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('complaints').where('assignedTo', isEqualTo: widget.currentUserId).where('status', isEqualTo: 'Assigned',).snapshots(),
      builder: (context, snapshot){
        if (!snapshot.hasData){
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty){
          return const Center(
            child:Text("No New Task"),
          );
        }
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            return taskCard(doc.id, data);
          }
        );
      },
    );
  }

  Widget finishedTasks() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('complaints').where('assignedTo', isEqualTo: widget.currentUserId).where('status', isEqualTo: 'Completed',).snapshots(),
      builder: (context, snapshot){
        if (!snapshot.hasData){
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty){
          return const Center(
            child:Text("No New Task"),
          );
        }
        return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              if (data['completedDate'] != null)
                Text("Completed: ${(data['completedDate'] as Timestamp).toDate()}",
                );
              return taskCard(doc.id, data);
            }
        );
      },
    );
  }

  Widget taskCard(String complaintId, Map<String, dynamic> data) {
    return Card(
        child: ExpansionTile(
          title: Text(data['assetType']),
          subtitle:
            Text("Room Number: ${data['roomnum']}", style: const TextStyle(fontSize: 18)),
            children: [
              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Asset ID: ${data['assetID']}", style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                    Text("Description: ${data['description']}", style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              ElevatedButton(
                  onPressed: () async {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => Repairreport(complaintId: complaintId, complaintData: data, currentUserId: widget.currentUserId, currentUserRole: widget.currentUserId,),
                        ),
                    );
                  },
                  child: const Text("Finish"),
              )
            ],
        ),
    );
  }
}
