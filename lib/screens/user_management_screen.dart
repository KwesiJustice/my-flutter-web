import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/firebase_auth_services.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:provider/provider.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final FirebaseAuthService _authService = FirebaseAuthService();
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (!userProvider.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('User Management')),
        body: const Center(child: Text('You do not have permission to access this page.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search by email or username',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _search = value.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No users found.'));
                }
                final users = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final email = (data['email'] ?? '').toString().toLowerCase();
                  final username = (data['username'] ?? '').toString().toLowerCase();
                  return email.contains(_search) || username.contains(_search);
                }).toList();
                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final doc = users[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final userId = doc.id;
                    final email = data['email'] ?? '';
                    final username = data['username'] ?? '';
                    final roles = List<String>.from(data['roles'] ?? ['customer']);
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(username.isNotEmpty ? username : email),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(email),
                            Wrap(
                              spacing: 8,
                              children: roles.map((role) => Chip(label: Text(role))).toList(),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PopupMenuButton<String>(
                              onSelected: (role) async {
                                final scaffoldCtx = context;
                                final alreadyHasRole = roles.contains(role);
                                if (alreadyHasRole) {
                                  ScaffoldMessenger.of(scaffoldCtx).showSnackBar(
                                    SnackBar(content: Text('User already has the $role role.')),
                                  );
                                  return;
                                }
                                final confirm = await showDialog<bool>(
                                  context: scaffoldCtx,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Add Role'),
                                    content: Text('Add $role role to this user?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
                                    ],
                                  ),
                                );
                                if (confirm == true && mounted) {
                                  await _authService.addRoleToUser(userId: userId, role: role);
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(scaffoldCtx).showSnackBar(
                                    SnackBar(content: Text('Role $role added.')),
                                  );
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(value: 'admin', child: Text('Add Admin')),
                                const PopupMenuItem(value: 'cashier', child: Text('Add Cashier')),
                                const PopupMenuItem(value: 'customer', child: Text('Add Customer')),
                              ],
                              icon: const Icon(Icons.add),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (role) async {
                                final scaffoldCtx = context;
                                if (!roles.contains(role)) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(scaffoldCtx).showSnackBar(
                                    SnackBar(content: Text('User does not have the $role role.')),
                                  );
                                  return;
                                }
                                final confirm = await showDialog<bool>(
                                  context: scaffoldCtx,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Remove Role'),
                                    content: Text('Remove $role role from this user?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
                                    ],
                                  ),
                                );
                                if (!mounted) return;
                                if (confirm == true && mounted) {
                                  await _authService.removeRoleFromUser(userId: userId, role: role);
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(scaffoldCtx).showSnackBar(
                                    SnackBar(content: Text('Role $role removed.')),
                                  );
                                }
                              },
                              itemBuilder: (context) => roles.map((role) => PopupMenuItem(
                                value: role,
                                child: Text('Remove $role'),
                              )).toList(),
                              icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
