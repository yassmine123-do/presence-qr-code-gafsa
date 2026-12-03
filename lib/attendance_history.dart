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
class AttendanceHistory extends StatelessWidget {
  const AttendanceHistory({super.key});
   @override
    Widget build(BuildContext context) {
      final user = FirebaseAuth.instance.currentUser;
      return Scaffold(
        appBar: AppBar(
        title: const Text('Historique des présences'),
        backgroundColor: const Color(0xFF173F78),
        foregroundColor: Colors.white,
      ),
      body: user == null
      ? const Center(child: Text('Utilisateur non connecté'))
      : StreamBuilder<QuerySnapshot>(
         stream: FirebaseFirestore.instance
         .collection('sessions')
         .where('teacherId', isEqualTo: user.uid)
          .snapshots(),
           builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                    child: Text('Erreur : ${snapshot.error}'),
                  );
            }
             if (snapshot.connectionState ==  ConnectionState.waiting) {
              return const Center(
               child: CircularProgressIndicator(), 
              );
             }
             final sessions = snapshot.data?.docs ?? [];
              if (sessions.isEmpty) {
                 return const Center(
                    child: Text('Aucune séance enregistrée.'),
                  );
              }
               return ListView.builder(
                 padding: const EdgeInsets.all(16),
                 itemCount: sessions.length,
                 itemBuilder: (context, index) {
                  final session = sessions[index];
                  final data = session.data() as Map<String, dynamic>;
                   final subject = data['subject'] ?? 'Sans matière';
                   final group = data['group'] ?? '-';
                   final createdAt = data['createdAt'];
                   return Card(
                     margin: const EdgeInsets.only(bottom: 15),
                     child: Padding(
                       padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                             Text(
                              subject,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                             ),
                             const SizedBox(height: 8),
                              Text('Groupe : $group'),
                              const SizedBox(height: 8),
Row(
  children: [
    const Icon(Icons.calendar_today, size: 18),
    const SizedBox(width: 8),
    Expanded(
      child: Text(
        'Créée le : ${formatDate(createdAt)}',
      ),
    ),
  ],
),
                             const Divider(),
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
                                       return const Text(
                                    'Erreur de chargement des présences.',
                                  );
                                    }
                                    if (attendanceSnapshot.connectionState ==  ConnectionState.waiting) {
                                      return const LinearProgressIndicator();
                                    }
                                    final attendances =  attendanceSnapshot.data?.docs ?? [];
                                    return Row(
                                     children: [
                                      const Icon(
                                      Icons.people,
                                      color: Color(0xFF173F78),
                                    ),
                                    const SizedBox(width: 8),
                                     Text(
                                      '${attendances.length} étudiant(s) présent(s)',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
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