import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'homepagemanager.dart';

class TaskDetails extends StatefulWidget {
  final Map<String, dynamic> complaintData;

  const TaskDetails({
    super.key,
    required this.complaintData,
  });

  @override
  State<TaskDetails> createState() => _TaskDetailsState();
}
class _TaskDetailsState extends State<TaskDetails> {
  String assignType = "Internal";
  String? selectedTechnician;
  String? selectedSupplier;

  Future<void> assignTask() async {

    final receiver = assignType == "Internal"
        ? selectedTechnician
        : selectedSupplier;

    await FirebaseFirestore.instance
        .collection('complaints')
        .doc(widget.complaintData['id'])
        .update({
      'status': 'Assigned',
      'assignType': assignType,
      'assignedTo': receiver,
      'assignedDate': Timestamp.now(),
    });

    await FirebaseFirestore.instance
        .collection('notifications')
        .add({
      'title': 'New Task Assigned',
      'message':
      'Repair ${widget.complaintData['assetID']} in Room ${widget.complaintData['roomnum']}',
      'to': receiver,
      'role': assignType == "Internal"
          ? 'technician'
          : 'supplier',
      'timestamp': Timestamp.now(),
      'type':'task',
      'isRead': false,
    });

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();
    selectedTechnician = widget.complaintData['assignedTo'];
    selectedSupplier = widget.complaintData['assignedTo'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0277BD),
        centerTitle: true,
        title: const Text('TASK DETAILS',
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
                MaterialPageRoute(builder: (_) => Homepagemanager(currentUserRole: '', currentUserId: '',)),
              );
              },
          )
        ],
      ),
      body: Padding(
          padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Room Number: ${widget.complaintData['roomnum']}"),
            const SizedBox(height:15),
            Text("Asset ID: ${widget.complaintData['assetID']}"),
            const SizedBox(height:15),
            Text("Asset Type: ${widget.complaintData['assetType']}"),
            const SizedBox(height: 15),
            Text("Description: ${widget.complaintData['description']}"),
            const SizedBox(height:15),
            Text("Photos: ${widget.complaintData['imageUrl']}"),
            const SizedBox(height: 15),
            Text("Technician"),
            Row(
              children: [
                Expanded(
                  child: RadioListTile(
                      title: const Text("Internal"),
                      value: "Internal",
                      groupValue: assignType,
                      onChanged: (value) {
                        setState(() {
                          assignType = value!;
                        });
                      },
                  ),
                ),
                Expanded(
                  child: RadioListTile(
                    title: const Text("External"),
                    value: "External",
                    groupValue: assignType,
                    onChanged: (value) {
                      setState(() {
                        assignType = value!;
                      });
                    },
                  ),
                )
              ],
            ),
            const SizedBox(height: 15),

            if (assignType == "Internal")
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'technician').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  return DropdownButton<String>(
                    value:selectedTechnician,
                    hint: const Text("Select Technician"),
                    isExpanded: true,
                    items: snapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return DropdownMenuItem<String>(
                        value: data['user_id'],
                        child: Text("${data['name']} (${data['user_id']})"),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedTechnician = value;
                      });
                    }
                  );
                }
              ),

            if (assignType == "External")
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('suppliers').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  return DropdownButton<String>(
                      value: selectedSupplier,
                      hint: const Text("Select Supplier"),
                      isExpanded: true,
                      items: snapshot.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return DropdownMenuItem<String>(
                          value: data['user_id'],
                          child: Text(data['company_Name']),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedSupplier = value;
                        });
                      }
                  );
                }
                ),
            const SizedBox(height: 50),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: assignTask,
                  child: const Text("ASSIGN"),
              ),
            ),
            const Divider(),
            const SizedBox(height: 10),
            const Text("REPAIR REPORT",),
            const SizedBox(height:15),
            Text("Action Taken: ${widget.complaintData['repairAction'] ?? '-'}"),
            Text("Parts Used: ${widget.complaintData['partsUsed'] ?? '-'}"),
            Text("Notes: ${widget.complaintData['notes'] ?? '-'}"),
            if(widget.complaintData['repairImageUrl'] != null && widget.complaintData['repairImageUrl'] != '')
              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Image.network(
                  widget.complaintData['repairImageUrl'],
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            if (widget.complaintData['completedDate'] != null)
              Text(
                "Completed: ${(widget.complaintData['completedDate'] as Timestamp).toDate()}",
              ),
          ]
        ),
      ),
    );
  }
}
