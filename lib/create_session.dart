import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';


class CreateSession extends StatefulWidget{
  const CreateSession({super.key});

  @override
  State<CreateSession> createState() => _CreateSessionState();

}
class _CreateSessionState extends State<CreateSession>{
  final subjectController = TextEditingController();
  final groupController =TextEditingController();

  bool isLoading = false;
  String? sessionId;

  Future<void> CreateSession() async {
    if (subjectController.text.trim().isEmpty ||
    groupController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir tous les champs'),
          ),
      );
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    debugPrint('PROJET FIREBASE : ${FirebaseFirestore.instance.app.options.projectId}');
debugPrint('UID UTILISATEUR : ${user?.uid}');

    if (user == null) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Veuillez vous connecter avant de créer une séance'),
    ),
  );
  return;
}
    setState(() {
      isLoading = true;
    });
    try {
      final doc = await FirebaseFirestore.instance
      .collection('sessions')
      .add({
        'teacherId': user.uid,
        'Subject':subjectController.text.trim(),
        'group':groupController.text.trim(),
        'createdAt':FieldValue.serverTimestamp(),
        'status':'active',
        });
        if (!mounted) return;
        setState(() {
          sessionId = doc.id;
        });
    }catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          ),
      );
    }finally{
      if(mounted){
        setState(() {
          isLoading = false;
        });
      }
    }


  }
  @override
  void dispose(){
    subjectController.dispose();
    groupController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer une séance'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.qr_code_2,
              size: 70,
              color: Colors.blue,
            ),
            const SizedBox(height: 15),
            const Text(
              'Nouvelle séance de présence',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              ),
              const SizedBox(height: 25),
              TextField(
                controller: subjectController,
                decoration: const InputDecoration(
                  labelText: 'Matiére / Module',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.book),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: groupController,
                decoration: const InputDecoration(
                  labelText: 'Groupe/ Classe',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.groups),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading || sessionId !=null
                  ?null
                  :CreateSession,
                  child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Créer la séance'),
                  ),
              ),
              if (sessionId !=null)...[
                const SizedBox(height: 25),
                const Text('Séance créé avec succés ! ',
                style: TextStyle(
                   fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
                ),
                const SizedBox(height: 25),
                QrImageView(
                  data: sessionId!,
                  version: QrVersions.auto,
                  size: 220,
                  ),
                  const Text('présentez ce QR Code aix étudiants.',
                  textAlign: TextAlign.center,
                  ),
              ],

          ],
        ),
      ),

    );
  }
}