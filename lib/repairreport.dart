import 'dart:io';
import 'package:ehotelfix/homepagetechs.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class Repairreport extends StatefulWidget {
  final String complaintId;
  final Map<String, dynamic> complaintData;
  final String currentUserId;
  final String currentUserRole;


  const Repairreport({
    super.key,
    required this.complaintId,
    required this.complaintData,
    required this.currentUserId,
    required this.currentUserRole,
  });

  @override
  State<Repairreport> createState() => _RepairreportState();
}

class _RepairreportState extends State<Repairreport> {

  final _formKey = GlobalKey<FormState>();
  final actionController = TextEditingController();
  final partsController = TextEditingController();
  final notesController = TextEditingController();
  File? repairImage;
  final ImagePicker picker = ImagePicker();

  Future<void> pickImage() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
    );
    if (image != null) {
      setState(() {
        repairImage = File(image.path);
      });
    }
  }

  Future<String> uploadRepairImage() async {
    if(repairImage == null) {
      return "";
    }
    String fileName = DateTime.now().millisecondsSinceEpoch.toString();
    final ref = FirebaseStorage.instance.ref().child("repairPhotos").child("$fileName.jpg");
    await ref.putFile(repairImage!);
    return await ref.getDownloadURL();
  }

  Future<void> submitRepairReport() async {
    String imageUrl = await uploadRepairImage();
    await FirebaseFirestore.instance.collection('complaints').doc(widget.complaintId).update({
      'repairAction': actionController.text,
      'partsUsed': partsController.text,
      'notes': notesController.text,
      'repairImageUrl': imageUrl,
      'completedDate': Timestamp.now(),
      'status': 'Completed',
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Repair report submitted successfully"),
      ),
    );
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    int maxlines = 1,
    String? Function(String?)? validator,
}) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxlines,
          validator: validator,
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
        const SizedBox(height: 20),
      ]
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF039BE5),
        centerTitle: true,
        title: Text("${widget.complaintData['assetID']} REPAIR REPORT",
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
      ),
      body:Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.15,
              child: Image.asset("assets/images/EHOTEL.jpg", fit: BoxFit.cover,
            ),
            ),
          ),

          //report container
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Container(
                width: 330,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Color(0xFF0277BD),
                  borderRadius: BorderRadius.circular(30),
                ),
                  child: Form(
                    key: _formKey,
                child: Column(
                  children: [
                    Text("Complaint Information"),
                    const SizedBox(height: 10),
                    Text(
                      "Room Number: ${widget.complaintData['roomnum']}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text("Asset Type: ${widget.complaintData['assetType']}",),
                    Text("Asset ID: ${widget.complaintData['assetID']}",),
                    Text("Description: ${widget.complaintData['description']}",),
                    Text("Complaint Photo: ${widget.complaintData['imageUrl']}",),
                    const SizedBox(height: 20),

                    Text("Repair Report"),
                    const SizedBox(height: 10),
                    buildField(
                      label: "ACTION TAKEN",
                      controller: actionController,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Action is required";
                        }
                        return null;
                      },
                    ),
                    buildField(
                      label: "PARTS USED",
                      controller: partsController,
                    ),
                    buildField(
                      label: "NOTES",
                      controller: notesController,
                      maxlines: 5,
                    ),
                    const Text("PICTURES",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),

                    GestureDetector(
                      onTap: pickImage,
                      child: Container(
                        width: 300,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD6EAF8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: repairImage == null
                          ? const Center(
                          child: Text("Upload Pictures"),
                        )
                            : ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(
                            repairImage!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          submitRepairReport();
                        }
                      },
                      child: const Text("Finish Repair"),
                    )
                  ]
                )
                )
              )
            )
          )
        ],
      )
    );
  }
}
