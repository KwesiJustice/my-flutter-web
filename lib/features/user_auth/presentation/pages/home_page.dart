

import 'package:flutter/material.dart';
import 'package:pos/global/toast.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("HomePage"),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: (), 
                child: Container(
                  height: 45,
                  width: 100,
                  decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(10)),
                  child: const Center(
                    child: Text(
                      "Create Data",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              StreamBuilder<List<UserModel>>(
                stream: _readData(),
                builder: (context, snapshot) {
                  if(snapshot.connectionState == ConnectionState.waiting){
                    return const Center(child: CircularProgressIndicator(),);
                  } if(snapshot.data!.isEmpty){
                    return const Center(child:Text("No Data Yet"));
                  }
                  final users = snapshot.data;
                  return Padding(padding: const EdgeInsets.all(8),
                  child: Column(
                    children: users!.map((user) {
                      return ListTile(
                        leading: GestureDetector(
                          onTap: (){
                            _deleteData(user.id!);
                          },
                          child: const Icon(Icons.delete),
                        ),
                        trailing: GestureDetector(
                          onTap: (){
                            _updateData(
                              UserModel(
                                id: user.id,
                                username: "John Wick",
                                adress: "Pakistan",)
                            );
                          },
                          child: const Icon(Icons.update),
                        ),
                        title: Text(user.username!),
                        subtitle: Text(user.adress!),
                      );
                    }).toList()
                  ),);
                }
              ),

              GestureDetector(
                onTap: () {
                  FirebaseAuth.instance.signOut();
                  Navigator.pushNamed(context, "/login");
                  showToast(message: "Successfully signed out");
                },
                child: Container(
                  height: 45,
                  width: 100,
                  decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(10)),
                  child: const Center(
                    child: Text(
                      "Sign out",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
                  ),
                ),
              )
            ],
          ),
        ));
  }

}

