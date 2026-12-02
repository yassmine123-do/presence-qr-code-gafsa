import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'qr_scanner.dart';

class StudentHome extends StatelessWidget{
  const StudentHome({super.key});



  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8FF),
      appBar: AppBar(
        title: const Text(
          'Espace Etudiant',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF1F8FF),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child:Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Bienvenue !',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color:Color(0xFF173F78)
              ),
            ),
            const SizedBox(height: 10),
            Text(
              user?.email ?? 'Etudiant',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 30),
            //carte scanner QR
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: (){
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const QrScanner(),
                      ),
                    );
                },
                child: const Padding(
                  padding:EdgeInsets.all(25),
                  child: Column(
                    children: [
                      Icon(
                        Icons.qr_code_scanner,
                        size: 65,
                        color: Color(0xFF078CCB),
                        ),
                        SizedBox(height: 15),
                        Text(
                          'Scanner un QR Code',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF078CCB),
                          ),

                        ),
                        SizedBox(height: 8),
                        Text(
                          'Scanner lr QR Code de votre enseignant'
                          'pour enregistrer votre présence',
                          textAlign: TextAlign.center,
                          ),
                    ],
                  ),
                  ),

              ),
            ),
            SizedBox(height: 20),
            //Historique
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(18),
                leading: const Icon(
                  Icons.history,
                  size: 40,
                  color: Color(0xFF078CCB),
                ),
                title: const Text(
                  'Historique des présence',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'Consulter vos présences enregistrées',
                ),
                onTap: (){
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Historique a developper',
                      ),
                      ),
                  );
                },


              ),
            ),
            const Spacer(),
            //Déconnexion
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
                label: const Text(
                  'Déconnexion',
                  style: TextStyle(fontSize: 17),
                ),
                onPressed: () async {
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