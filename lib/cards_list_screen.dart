import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'biz_card.dart';
import 'card_screen.dart';
import 'cards_db.dart';

/// רשימת כל הכרטיסים בענן, מתעדכנת בזמן אמת.
class CardsListScreen extends StatefulWidget {
  const CardsListScreen({super.key});

  @override
  State<CardsListScreen> createState() => _CardsListScreenState();
}

class _CardsListScreenState extends State<CardsListScreen> {
  Future<void> _askDelete(BizCard card) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('מחיקת כרטיס'),
        content: Text('למחוק את הכרטיס של "${card.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ביטול'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('מחק'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    // TODO 12: למחוק את המסמך, לבדוק mounted ולהציג 'נמחק'
    await CardsDb.cards.doc(card.id).delete();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('נמחק'),
        // בונוס: ביטול המחיקה - מחזיר את הכרטיס עם אותו מזהה
        action: SnackBarAction(
          label: 'ביטול',
          onPressed: () {
            CardsDb.cards.doc(card.id).set({
              ...card.toMap(),
              'createdAt': card.createdAt ?? FieldValue.serverTimestamp(),
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('הכרטיסים שלי')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        // TODO 4: CardsDb.cards.orderBy('createdAt', descending: true).snapshots()
        stream: CardsDb.cards.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('שגיאה: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // TODO 5: להמיר כל מסמך ב-snapshot.data!.docs ל-BizCard.fromDoc(doc)
          final cards = snapshot.data!.docs
              .map((doc) => BizCard.fromDoc(doc))
              .toList();

          // TODO 6: להציג את מספר הכרטיסים
          final countText = '${cards.length} כרטיסים בענן';

          // בונוס: מצב ריק
          if (cards.isEmpty) {
            return const Center(
              child: Text('אין עדיין כרטיסים. צרו את הראשון!'),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  countText,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: cards.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final card = cards[i];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          card.name.isEmpty ? '?' : card.name.characters.first,
                        ),
                      ),
                      title: Text(card.name),
                      subtitle: Text(card.job),
                      trailing: const Icon(Icons.chevron_left),
                      // TODO 7: לנווט ל-CardScreen(card: card)
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CardScreen(card: card),
                        ),
                      ),
                      // TODO 11: onLongPress שקורא ל-_askDelete(card)
                      onLongPress: () => _askDelete(card),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
