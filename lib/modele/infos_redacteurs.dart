import 'package:flutter/material.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class ListeRedacteursPage extends StatefulWidget {
  const ListeRedacteursPage({super.key});

  @override
  State<ListeRedacteursPage> createState() => _ListeRedacteursPageState();
}

class _ListeRedacteursPageState extends State<ListeRedacteursPage> {
  final CollectionReference redacteursRef = FirebaseFirestore.instance
      .collection('redacteurs');

  // Fonction pour supprimer un rédacteur
  Future<void> supprimerRedacteur(String id) async {
    await redacteursRef.doc(id).delete();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rédacteur supprimé avec succès')),
    );
  }

  // Fonction pour modifier un rédacteur
  void modifierRedacteur(DocumentSnapshot doc) {
    final TextEditingController nomController = TextEditingController(
      text: doc['nom'],
    );
    final TextEditingController specialiteController = TextEditingController(
      text: doc['specialite'],
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Modifier le rédacteur"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomController,
              decoration: const InputDecoration(labelText: 'Nom du Rédacteur'),
            ),
            TextField(
              controller: specialiteController,
              decoration: const InputDecoration(
                labelText: 'Spécialité du Rédacteur',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
            child: const Text("Enregistrer"),
            onPressed: () async {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Modification enregistrée')),
              );
              await redacteursRef.doc(doc.id).update({
                'nom': nomController.text.trim(),
                'specialite': specialiteController.text.trim(),
              });
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Informations des Rédacteurs',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.pink,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: redacteursRef.orderBy('cree_le', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Erreur de chargement'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final redacteurs = snapshot.data!.docs;

          if (redacteurs.isEmpty) {
            return const Center(child: Text('Aucun rédacteur enregistré.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12.0),
            itemCount: redacteurs.length,
            itemBuilder: (context, index) {
              final doc = redacteurs[index];
              final nom = doc['nom'];
              final specialite = doc['specialite'];

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  title: Text("Nom: $nom"),
                  subtitle: Text("Spécialité: $specialite"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.grey),
                        onPressed: () => supprimerRedacteur(doc.id),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.grey),
                        onPressed: () => modifierRedacteur(doc),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.pushNamed(context, '/ajout_redacteur');
        },
      ),
    );
  }
}
