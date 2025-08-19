import 'package:flutter/material.dart';
import 'package:flutter_application_1/student_module/student_model.dart';
import 'package:flutter_application_1/student_module/auth_service.dart';
import 'package:flutter_application_1/student_module/profile_screen.dart';

import 'student_service.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  late Future<Student> _futureStudent;

  @override
  void initState() {
    super.initState();
    _futureStudent = StudentService.read();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("List Student"),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed:
                () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                ),
            icon: Icon(Icons.person),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await AuthService.logout();
              if (!mounted) return;
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil('/login', (route) => false);
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditDialog(context),
        tooltip: 'Add Student',
        child: Icon(Icons.add),
      ),
    );
  }

  // Future<String> _readFakeData() {
  //   return Future.delayed(Duration(seconds: 2), () {
  //     return "Some Text";
  //   });
  // }

  Widget _buildBody() {
    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _futureStudent = StudentService.read();
        });
      },
      child: Center(
        child: FutureBuilder<Student>(
          future: _futureStudent,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildError(snapshot.error ?? 'Unknown error');
            }
            if (snapshot.connectionState == ConnectionState.done) {
              // Use .data to get the list of students
              return _buildDataModel(snapshot.data);
            } else {
              return CircularProgressIndicator();
            }
          },
        ),
      ),
    );
  }

  Widget _buildListView(List<Datum> items) {
    return ListView.builder(
      physics: BouncingScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Text(item.studentId.toString())),
            title: Text(
              item.name,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Created: ${item.createdAt}'),
                Text('Updated: ${item.updatedAt}'),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showAddOrEditDialog(context, datum: item),
                  tooltip: 'Edit',
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDelete(context, item.studentId),
                  tooltip: 'Delete',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddOrEditDialog(BuildContext context, {Datum? datum}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: datum?.name ?? '');
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(datum == null ? 'Add Student' : 'Edit Student'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Name'),
              validator:
                  (value) =>
                      value == null || value.isEmpty ? 'Enter a name' : null,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  Navigator.of(context).pop();
                  if (datum == null) {
                    // Add
                    await StudentService.create(
                      Datum(
                        studentId: 0,
                        name: nameController.text,
                        createdAt: '',
                        updatedAt: '',
                      ),
                    );
                  } else {
                    // Update
                    await StudentService.update(
                      datum.studentId,
                      Datum(
                        studentId: datum.studentId,
                        name: nameController.text,
                        createdAt: datum.createdAt,
                        updatedAt: '',
                      ),
                    );
                  }
                  setState(() {
                    _futureStudent = StudentService.read();
                  });
                }
              },
              child: Text(datum == null ? 'Add' : 'Update'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, int studentId) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Delete Student'),
            content: Text('Are you sure you want to delete this student?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await StudentService.delete(studentId);
                  setState(() {
                    _futureStudent = StudentService.read();
                  });
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: Text('Delete'),
              ),
            ],
          ),
    );
  }

  Widget _buildError(Object error) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error),
          Text(error.toString()),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _futureStudent = StudentService.read();
              });
            },
            icon: Icon(Icons.refresh),
            label: Text("Retry"),
          ),
        ],
      ),
    );
  }

  Widget _buildDataModel(Student? model) {
    if (model == null) {
      return SizedBox();
    } else {
      return _buildListView(model.data);
    }
  }
}
