import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'homepagestaff.dart';
import 'homepagetechs.dart';
import 'homepagemanager.dart';
import 'addcontact.dart';

class ContactList extends StatelessWidget {

  final String category;
  final String currentUserRole;
  final String currentUserId;


  const ContactList({
    super.key,
    required this.category,
    required this.currentUserRole,
    required this.currentUserId,
  });

  Future<void> showEditDialog(
      BuildContext context,
      Map<String, dynamic> data,
      ) async {
    final nameController = TextEditingController(text: data['name']);
    final emailController = TextEditingController(text: data['email']);
    final phoneController = TextEditingController(text: data['phone']);

    await showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text("Edit Contact",),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          buildField(
            label: "NAME",
            controller: nameController,
          ),
          buildField(
            label: "EMAIL",
            controller: emailController,
          ),
          buildField(
            label: "PHONE",
            controller: phoneController,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: (){
            Navigator.pop(context);
          },
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () async {
            await FirebaseFirestore.instance.collection('users').doc(data['user_id']).update({
              'name': nameController.text,
              'email': emailController.text,
              'phone': phoneController.text,
            });
            Navigator.pop(context);
          },
          child: const Text("Save"),
        ),
      ],
    ),
    );
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    int maxlines = 1,
}) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxlines,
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
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0288D1),
        centerTitle: true,
        title: const Text('CONTACT LIST',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
          ),
        ),
        actions: <Widget>[

          if (currentUserRole == 'manager')
            IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: (){
                Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AddUser(category: category, currentUserId: currentUserId, currentUserRole: 'manager',
                      ),
                    ),
                );
              },
            ),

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
                case 'manager':
                  destination = Homepagemanager(currentUserRole: 'manager', currentUserId: currentUserId,);
                  break;
                default:
                  destination = Homepagestaff(currentUserId: currentUserId, currentUserRole: currentUserRole,);
              }

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => destination),
                    (route) => false,
              );
            },
          ),
        ],
      ),
      body: category =="supplier"
        ? supplierList()
        : userList(),

    );
  }

  Widget userList() {

    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
        .collection('users')
        .where(
          'role',
          isEqualTo: category,
        ).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs =  snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String,dynamic>;
              return buildUserCard(
                context,
                data,
              );
            },
          );
        },
    );
  }

  Widget supplierList() {

    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
        .collection('suppliers').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String,dynamic>;
              return buildSupplierCard(data);
            },
          );
        }
    );
  }

  Widget buildUserCard(
      BuildContext context,
      Map<String, dynamic> data,
      ) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFECEFF1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundImage: data['imageUrl'] != null &&
                        data['imageUrl'] != ""
                        ? NetworkImage(data['imageUrl'])
                        : null,
                    child: data['imageUrl'] == null ||
                        data['imageUrl'] == ""
                        ? const Icon(Icons.person)
                        : null,
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Text(
                      data['name'],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Text("ID: ${data['user_id']}",
                  style: const TextStyle(fontSize: 17)),
              Text("Email: ${data['email']}",
                  style: const TextStyle(fontSize: 17)),
              Text("Phone: ${data['phone']}",
                  style: const TextStyle(fontSize: 17)),

              if (currentUserRole == "manager") ...[
                const SizedBox(height: 15),
                const Divider(),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [

                    ElevatedButton.icon(
                      onPressed: () {
                        showEditDialog(context, data);
                      },
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text("Edit"),
                    ),

                    const SizedBox(width: 10),

                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(data['user_id'])
                            .delete();
                      },
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text("Delete"),
                    ),
                  ],
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSupplierCard(
    Map<String, dynamic> data,
  ) {
    return Card(
      margin: const EdgeInsets.all(12),
      child:ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.person),
        ),
        title: Text(
          data['name'],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("ID: ${data['supplier_id']}"),
            Text("COMPANY: ${data['company_Name']}"),
            Text("EMAIL: ${data['email']}"),
            Text("PHONE: ${data['phone']}"),
          ],
        ),
      ),
    );
  }
}
