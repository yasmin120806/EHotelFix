import 'package:flutter/material.dart';
import 'homepagestaff.dart';
import 'homepagetechs.dart';
import 'homepagemanager.dart';
import 'contactlist.dart';

class ContactCategory extends StatelessWidget {

  final String currentUserRole;
  final String currentUserId;

  const ContactCategory({
    super.key, 
    required this.currentUserRole,
    required this.currentUserId,
  });
  
  @override
    Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF0288D1),
        centerTitle: true,
        title: const Text("CONTACT LIST",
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

              switch(currentUserRole) {
                case 'staff':
                  destination = Homepagestaff(currentUserRole: 'staff', currentUserId: currentUserId,);
                  break;
                case 'technician':
                  destination = Homepagetechs(currentUserRole: 'technician', currentUserId: currentUserId,);
                  break;
                case 'manager':
                  destination = Homepagemanager(currentUserRole: 'manager', currentUserId: currentUserId,);
                  break;
                default:
                  destination = Homepagestaff(currentUserRole: '', currentUserId: '',);
              }

              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => destination),
              );
            },
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            buildCategoryButton(
              context,
              "STAFFS",
              "staff",
            ),
            const SizedBox(height: 20),

            buildCategoryButton(
              context,
              "TECHNICIANS",
              "technician",
            ),
            const SizedBox(height: 20),

            buildCategoryButton(
              context,
              "SUPPLIERS",
              "supplier",
            ),
            const SizedBox(height: 20),

            buildCategoryButton(
              context,
              "MANAGEMENTS",
              "manager",
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCategoryButton(
      BuildContext context,
      String title,
      String category,
      ) {
    return SizedBox(
      width: double.infinity,
      height: 70,

      child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ContactList(
                  category: category,
                  currentUserRole: currentUserRole,
                  currentUserId: currentUserId,
                ),
              ),
            );
          },
          child: Text(title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          ),
      ),
    );
  }
}
