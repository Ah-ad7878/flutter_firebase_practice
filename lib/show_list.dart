import 'package:flutter_firebase_practice/model_class.dart';
import 'package:flutter_firebase_practice/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ShowList extends StatefulWidget {
  const ShowList({super.key});

  @override
  State<ShowList> createState() => _ShowListState();
}

class _ShowListState extends State<ShowList> {
  @override
  Widget build(BuildContext context) {
    final providerClass = context.watch<ProviderClass>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text(
          'ShowList',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20.sp,
            fontWeight: .bold,
          ),
        ),
      ),

      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: StreamBuilder<List<ModelClass>>(
          stream: providerClass.studentStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final students = snapshot.data ?? [];
            if (students.isEmpty) {
              return Center(
                child: Text(
                  'Abhi koi student add nahi hua.',
                  style: TextStyle(fontSize: 16.sp),
                ),
              );
            }

            return ListView.builder(
              itemCount: students.length,
              itemBuilder: (context, index) {
                final student = students[index];
                return Card(
                  elevation: 3,
                  margin: EdgeInsets.only(bottom: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),

                  child: ListTile(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/update',
                        arguments: student,
                      );
                    },

                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo,
                      child: Text(
                        student.name.isNotEmpty
                            ? student.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    title: Text(
                      '${student.name} (${student.className})',
                      style: TextStyle(fontSize: 16.sp, fontWeight: .bold),
                    ),

                    subtitle: Text(
                      '${student.email}\nPhone: ${student.phoneNumber}',
                      style: TextStyle(fontSize: 13.sp),
                    ),

                    isThreeLine: true,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
