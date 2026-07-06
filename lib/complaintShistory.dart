import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import 'homepagemanager.dart';

class ComplaintShistory extends StatelessWidget {

  final String currentUserRole;
  final String currentUserId;

  const ComplaintShistory({
    super.key,
    required this.currentUserRole,
    required this.currentUserId,
  });

  Future<void> generateReport() async {
    final snapshot = await FirebaseFirestore.instance.collection("complaints").get();
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(build: (context) => [
        pw.Center(
          child: pw.Text(
            "EHOTELFIX Complaint Report",
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.SizedBox(height: 20),
        pw.Text("Generated: ${DateFormat('dd/MM/yyyy hh:mm').format(DateTime.now())}",),
        pw.SizedBox(height: 20),

        pw.Table.fromTextArray(
            headers: [
              "Room",
              "Asset",
              "Asset ID",
              "Description",
              "Action Taken",
              "Reported",
            ],
          data: snapshot.docs.map((doc) {
            final data = doc.data();
            return [
              data['roomnum'],
              data['assetType'],
              data['assetID'],
              data['description'],
              data['repairAction'],
              DateFormat("dd/MM/yyyy").format(
                (data['dateReported'] as Timestamp).toDate(),
              ),
            ];
          }).toList(),
        )
      ])
    );
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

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
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => Homepagemanager(currentUserRole: currentUserRole, currentUserId: currentUserId,)),
              );
            },
          ),
          ElevatedButton.icon(
            onPressed: generateReport,
            icon: const Icon(Icons.picture_as_pdf, color: Colors.white,),
            label: const Text("Generate Report"),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('complaints').snapshots(),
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
          color: statusColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Card(
          color: statusColor,
          elevation: 8,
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
                    fontSize: 20
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }
}

