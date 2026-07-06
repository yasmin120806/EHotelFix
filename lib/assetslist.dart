import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AssetDetails extends StatelessWidget {

  final String currentUserRole;
  final Map<String, dynamic> assetData;


  const AssetDetails({
    super.key,
    required this.currentUserRole,
    required this.assetData,
  });

  Future<void> showDisposeDialog(BuildContext context) async {
    final reasonController = TextEditingController();

    showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: const Text("Dispose Asset"),
            content: TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: "Reason for disposal",
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                  onPressed: (){
                    Navigator.pop(context);
                  },
                  child: const Text("Cancel"),),

              ElevatedButton(
                  onPressed: () async {
                    await FirebaseFirestore.instance.collection('assets').doc(assetData['assetId']).update({
                      'status': 'Disposed',
                      'isDeleted': true,
                      'disposedDate': Timestamp.now(),
                      'disposalReason': reasonController.text,
                    });
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: const Text("Dispose"),
              ),
            ],
          );
        }
    );
  }

  @override
  Widget build(BuildContext context) {

    final DateTime dateAdded = (assetData['dateAdded'] as Timestamp).toDate();
    final DateTime replacementDate = (assetData['replacementDate'] as Timestamp).toDate();
    final formatter = DateFormat('dd MM yyyy');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0288D1),
        centerTitle: true,
        title: Text(assetData['assetType'],
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontFamily: 'Roboto',
        ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Room Number: ${assetData['roomnum']}"),
            const SizedBox(height:15),
            Text("Asset ID: ${assetData['assetID']}"),
            const SizedBox(height:15),
            Text("Asset Type: ${assetData['assetType']}"),
            const SizedBox(height:15),
            Text("Asset Subtype: ${assetData['assetSubType']}"),
            const SizedBox(height:15),
            Text("Date Added: ${formatter.format(dateAdded)}"),
            const SizedBox(height:15),
            Text("Replacement Date: ${formatter.format(replacementDate)}"),
            const SizedBox(height:15),
          ],
      ),
      ),
      floatingActionButton: currentUserRole == 'manager'
          ? FloatingActionButton(
        onPressed: () {
          showDisposeDialog(context);
        },
        child: const Icon(Icons.delete),
      )
          : null,
    );
  }
}
