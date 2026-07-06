import 'dart:io';
import 'package:ehotelfix/homepagetechs.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'homepagestaff.dart';

class ComplaintForm extends StatefulWidget {

  final String currentUserId;
  final String currentUserRole;

  const ComplaintForm({
    super.key,
    required this.currentUserId,
    required this.currentUserRole,
  });

  @override
  State<ComplaintForm> createState() => _ComplaintFormState();
}

class _ComplaintFormState extends State<ComplaintForm> {

    final _formKey = GlobalKey<FormState>();
    final roomnumController = TextEditingController();
    final assetTypeController = TextEditingController();
    final assetIDController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime? selectedDate;
    File? selectedImage;
    final ImagePicker picker = ImagePicker();

    Future<void> pickDate() async {
      DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2101),
      );
      if (picked != null){
        setState(() {
          selectedDate = picked;
        });
      }
    }

    Future<void> pickImage() async{
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
      );
      if (image != null) {
        setState(() {
          selectedImage = File(image.path);
        });
      }
    }

    Future<String> uploadComplaintImage() async {
      if (selectedImage == null) {
        return "";
      }
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final ref = FirebaseStorage.instance.ref().child("complaints").child("$fileName.jpg");

      await ref.putFile(selectedImage!);
      return await ref.getDownloadURL();
    }

    Future<void> submitComplaint() async {
      String imageUrl = await uploadComplaintImage();
      await FirebaseFirestore.instance.collection('complaints').add({
        'roomnum': roomnumController.text,
        'assetType': assetTypeController.text,
        'assetID': assetIDController.text,
        'description': descriptionController.text,
        'imageUrl': imageUrl,
        'dateReported': Timestamp.fromDate(selectedDate ?? DateTime.now(),),
        'status': 'Pending',
        'reportedBy':widget.currentUserId,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Complaint submitted successfully"),
        ),
      );
      final asset = await FirebaseFirestore.instance
          .collection("assets")
          .where("assetID", isEqualTo: assetIDController.text.trim())
          .get();

      if (asset.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Asset ID does not exist"),
          ),
        );
        return;
      }

      final managers = await FirebaseFirestore.instance
          .collection("users")
          .where("role", isEqualTo: "manager")
          .get();

      for (var manager in managers.docs) {
        await FirebaseFirestore.instance
            .collection("notifications")
            .add({
          "title": "New Complaint",
          "message":
          "New complaint for Room ${roomnumController.text} (${assetIDController.text}).",
          "to": manager["user_id"],
          "timestamp": Timestamp.now(),
          "isRead": false,
          "type": "complaint",

        });
      }
      Navigator.pop(context);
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
          const SizedBox(height:20),
        ],
      );
    }

    @override
    void dispose() {
      roomnumController.dispose();
      assetTypeController.dispose();
      assetIDController.dispose();
      descriptionController.dispose();

      super.dispose();
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0277BD),
        centerTitle: true,
        title: const Text('COMPLAINT FORM',
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
          ),
        ),
        actions: <Widget>[
          IconButton(
              icon: const Icon(Icons.home_filled, color: Colors.white),
              onPressed: (){
                Widget destination;

                switch(widget.currentUserRole){
                  case 'staff':
                    destination = Homepagestaff(currentUserId: widget.currentUserId, currentUserRole: 'staff',);
                    break;
                    case 'technician':
                    destination = Homepagetechs(currentUserId: widget.currentUserId, currentUserRole: 'technician',);
                    break;
                  default:
                    destination = Homepagestaff(currentUserId: widget.currentUserId, currentUserRole: '');
                }

                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (context) => destination),
                );
              },
          )
        ],
      ),
      body: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.15,
                child: Image.asset("assets/images/EHOTEL.jpg", fit: BoxFit.cover,
                ),
              ),
            ),


            //main form container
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
                  buildField(
                      label: "ROOM NUMBER",
                      controller: roomnumController,
                    validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Room number is required";
                        }
                        return null;
                    },
                  ),
                  const Text(
                    "DATE",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),

                  GestureDetector(
                    onTap: pickDate,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD6EAF8),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        selectedDate == null
                            ? "Select Date"
                            : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                      ),
                    ),
                  ),
                  const SizedBox(height:20),

                  buildField(
                      label: "ASSET TYPE",
                      controller: assetTypeController
                  ),

                  buildField(
                      label: "ASSET ID",
                      controller: assetIDController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Asset ID is required";
                      }
                      return null;
                    },
                  ),

                  buildField(
                      label: "DESCRIPTION",
                      controller: descriptionController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Description is required";
                      }
                      return null;
                    },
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
                      child: selectedImage == null
                        ? const Center(
                        child: Text("Upload Pictures"),
                      )
                        : ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.file(
                          selectedImage!,
                          fit: BoxFit.cover,
                        ),
                      ) ,
                    ),
                  ),
                  const SizedBox(height: 30),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 12,
                      ),
                    ),
                      onPressed:() {
                          if (_formKey.currentState!.validate()) {
                            submitComplaint();
                          }
                          },
                      child: const Text("SUBMIT",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                      ),
                  ),

                ]
              ),
              ),
                )
              )
            )
          ],
      ),
    );
  }
}