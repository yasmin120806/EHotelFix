# EHotelFix

A new Flutter project.

# Overview
EHotelFix is a Flutter-based Hotel Maintenance Management System developed as a Final Year Project. The application streamlines the process of reporting, managing, assigning, and resolving hotel maintenance issues by connecting staff, managers, technicians, and external suppliers through a centralized platform.
The system utilizes Firebase Firestore, Firebase Storage, and Firebase Authentication to provide real-time data synchronization, secure storage, and efficient maintenance workflow management.

# Features
 Manager
•	View all maintenance complaints
•	Assign maintenance tasks to technicians or external suppliers
•	Manage contact lists (Staff, Technicians, Suppliers)
•	Add, edit, and delete users
•	Manage hotel assets
•	View complaint history
•	Receive notifications when new complaints are submitted
•	Receive notifications when assets reach their replacement date
•	Monitor repair reports submitted by technicians
________________________________________
Technician
•	View assigned maintenance tasks
•	Update repair status
•	Submit repair reports
•	Upload repair images
•	Receive notifications when new tasks are assigned
•	View contact list
________________________________________
 Staff
•	Submit maintenance complaints
•	Upload complaint images
•	Track complaint status
•	View complaint history
•	View contact list

# Technologies Used
•	Flutter
•	Dart
•	Firebase Firestore
•	Firebase Storage
•	Firebase Authentication
•	Android Studio

# Main Modules
•	User Authentication
•	Complaint Submission
•	Complaint History
•	Task Assignment
•	Repair Report Submission
•	Contact Management
•	Asset Management
•	Notification Management

# Notifications
The application includes an in-app notification system that notifies users when:
•	A new maintenance complaint is submitted (Manager)
•	A maintenance task is assigned (Technician)
•	An asset reaches its replacement date (Manager)

# Validation
The application performs input validation to ensure data integrity.
Examples include:
•	Required fields
•	Email format validation
•	Phone number validation
•	Asset ID validation
•	Description validation

# Database
Firebase Firestore Collections:
users
complaints
assets
suppliers
notifications
Firebase Storage:
Complaint Images
Repair Images
Profile Pictures

# Future Improvements
•	Push notifications using Firebase Cloud Messaging (FCM)
•	Dashboard with maintenance analytics
•	Search and filtering
•	Role-based permission enhancements

Developed By
Yasmin Suhaimi
Diploma in Computer Science
Final Year Project


