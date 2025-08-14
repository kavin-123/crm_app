import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ContactManagementPage extends StatefulWidget {
  const ContactManagementPage({super.key});

  @override
  State<ContactManagementPage> createState() => _ContactManagementPageState();
}

class _ContactManagementPageState extends State<ContactManagementPage> {
  final List<Map<String, String>> contacts = [];

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  List<Map<String, String>> customFields = [];

  void addCustomField() {
    setState(() {
      customFields.add({"label": "", "value": ""});
    });
  }

  void saveContact() async {
    final contact = {
      "name": nameController.text.trim(),
      "email": emailController.text.trim(),
      "phone": phoneController.text.trim(),
      "customFields": customFields
          .map((field) => {
                "label": field["label"] ?? "",
                "value": field["value"] ?? "",
              })
          .toList(),
      "createdAt": FieldValue.serverTimestamp(),
    };
    await FirebaseFirestore.instance.collection("users").add(contact);
    setState(() {
      contacts.add({
        "name": contact["name"] as String,
        "email": contact["email"] as String,
        "phone": contact["phone"] as String,
        "customFields": contact["customFields"].toString(),
      });
      nameController.clear();
      emailController.clear();
      phoneController.clear();
      customFields.clear();
    });

    Navigator.pop(context);
  }

  void showAddContactDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Contact"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: "Phone"),
              ),
              const SizedBox(height: 10),
              const Text("Custom Fields",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              ...customFields.asMap().entries.map(
                (entry) {
                  int index = entry.key;
                  return Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (value) =>
                              customFields[index]["label"] = value,
                          decoration: const InputDecoration(
                              hintText: "Field Name (e.g. Company)"),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: TextField(
                          onChanged: (value) =>
                              customFields[index]["value"] = value,
                          decoration: const InputDecoration(hintText: "Value"),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: addCustomField,
                icon: const Icon(Icons.add),
                label: const Text("Add Custom Field"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: saveContact,
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contact Management"),
      ),
      body: contacts.isEmpty
          ? const Center(child: Text("No contacts yet"))
          : ListView.builder(
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final contact = contacts[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(contact["name"] ?? ""),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Email: ${contact["email"] ?? ""}"),
                        Text("Phone: ${contact["phone"] ?? ""}"),
                        if (contact["customFields"] != null &&
                            contact["customFields"]!.isNotEmpty)
                          Text("Custom: ${contact["customFields"]}"),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddContactDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
