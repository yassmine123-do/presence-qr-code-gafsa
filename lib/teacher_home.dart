import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'create_session.dart';

class TeacherHome extends StatelessWidget{
  const TeacherHome({super.key});

  @override
  Widget build(BuildContext context){
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8FF),
      appBar: AppBar(
        title: const Text(
          'Espace Enseignant',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          ),
          backgroundColor: const Color(0xFF173F78),
          centerTitle: true,
          automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height:20),
            const Text('Bienvenue , Enseignant !',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            ),
            const SizedBox(height: 10),
            Text(
              user?.email ?? 'Enseignant',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height:30),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(20),
                leading: const Icon(
                  Icons.add_circle,
                  color: Color(0xFF078CCB),
                  size: 45,
                ),
                title: const Text(
                  'créer une séance',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                subtitle: const Text(
                  'Créer une nouvelle séance de cours',
                ),
                onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const CreateSession(),
    ),
  );

                },
              ),
            ),
            const SizedBox(height: 20),

           
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(20),
                leading: const Icon(
                  Icons.people,
                  color: Color(0xFF078CCB),
                  size: 45,
                ),
                title: const Text(
                  'Liste de présence',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                subtitle: const Text(
                  'Créer une nouvelle séance de cours',
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Liste des présence a développer',
                        ),
                        ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

           
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(20),
                leading: const Icon(
                  Icons.history,
                  color: Color(0xFF078CCB),
                  size: 45,
                ),
                title: const Text(
                  'Historique des séance',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                subtitle: const Text(
                  'Consulter les ancies séance ',
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Historique a développer',
                        ),
                        ),
                  );
                },
              ),
            ),
            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF173F78),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Déconnexion',
                style: TextStyle(fontSize:17),
                ),
                onPressed: () async{
                  await FirebaseAuth.instance.signOut();
                  if(!context.mounted) return;
                  Navigator.of(context).pop();
                },
              ),
            ),


            
            

          ],
        ),
        ),
    );
  }
}