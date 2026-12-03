import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
String formatDate(dynamic timestamp) {
  if (timestamp == null || timestamp is! Timestamp) {
    return 'Date non disponible';
  }

  final date = timestamp.toDate().toLocal();

  final jour = date.day.toString().padLeft(2, '0');
  final mois = date.month.toString().padLeft(2, '0');
  final annee = date.year;
  final heure = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');

  return '$jour/$mois/$annee à $heure:$minute';
}
class AttendanceList extends StatelessWidget {
  const AttendanceList({super.key});
   @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Veuillez vous connecter.')),
      );
    }
    return Scaffold(
       appBar: AppBar(
        title: const Text('Liste des présences'),
        backgroundColor: const Color(0xFF173F78),
        foregroundColor: Colors.white,
      ),
       body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('sessions')
            .where('teacherId', isEqualTo: user.uid)
            .snapshots(),
             builder: (context, sessionSnapshot) {
          if (sessionSnapshot.hasError) {
            return Center(
              child: Text('Erreur : ${sessionSnapshot.error}'),
            );
          }
          if (sessionSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          final sessions = sessionSnapshot.data?.docs ?? [];
          if (sessions.isEmpty) {
            return const Center(
              child: Text('Aucune séance créée.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final session = sessions[index];
              final data = session.data() as Map<String, dynamic>;
               return Card(
                 margin: const EdgeInsets.only(bottom: 16),
                 child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Text(
                          data['subject'] ?? 'Sans matière',
                           style: const TextStyle(
                           fontSize: 18,
                           fontWeight: FontWeight.bold,
                           ),
                         ),
                         const SizedBox(height: 5),
                          Text('Groupe : ${data['group'] ?? '-'}'),
                           const Divider(),
                           const Text(
                            'Étudiants présents',
                             style: TextStyle(
                              fontWeight: FontWeight.bold,
                             ),
                           ),
                           const SizedBox(height: 8),
                            StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance
                               .collection('attendances')
                               .where(
                                'sessionId',
                                isEqualTo: session.id,
                               )
                               .snapshots(),
                               builder: (context, attendanceSnapshot) {
                                if (attendanceSnapshot.hasError) {
                                  return Text(
                                     'Erreur de lecture : ${attendanceSnapshot.error}',
                                  );
                                }
                                 if (attendanceSnapshot.connectionState ==
                              ConnectionState.waiting) {
                                 return const LinearProgressIndicator();
                              }
                              final attendances = attendanceSnapshot.data?.docs ?? [];
                               if (attendances.isEmpty) {
                                return const Text(
                                  'Aucun étudiant présent pour cette séance.',
                            );
                               }
                               return Column(
                                children: [
                                   Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'Total : ${attendances.length} étudiant(s)',
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                   ),
                                   const SizedBox(height: 8),
                                    ...attendances.map((attendance) {
                                      final attendanceData =
                                       attendance.data()
                                       as Map<String, dynamic>;
                                       final scannedAt = attendanceData['scannedAt'];
                                       return ListTile(
                                        leading: const CircleAvatar(
                                          child: Icon(Icons.person),
                                        ),
                                        title: Text(
                                    attendanceData['studentEmail'] ??
                                        'Étudiant',
                                  ),
                                  subtitle: Text(
  'Présent\nScan : ${formatDate(scannedAt)}',
),
isThreeLine: true,
                                   trailing: const Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                   ),
                                       );
                                    }),
                                ],
                               );
                               },
                            ),
                      ],
                  ),

                 ),
               );
            },
          );


             },
       ),
       );
  }
    

}