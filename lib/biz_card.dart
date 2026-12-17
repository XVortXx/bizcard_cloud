import 'package:cloud_firestore/cloud_firestore.dart';

/// כרטיס ביקור.
/// שימו לב: id הוא שם המסמך ב-Firestore, ולכן הוא לא נשמר כשדה בתוך toMap().
class BizCard {
  final String id;
  final String name;
  final String job;
  final String phone;
  final String site;
  final Timestamp? createdAt;

  const BizCard({
    this.id = '',
    required this.name,
    this.job = '',
    this.phone = '',
    this.site = '',
    this.createdAt,
  });

  /// בונה כרטיס ממסמך Firestore (המזהה נלקח משם המסמך).
  factory BizCard.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return BizCard(
      id: doc.id,
      name: data['name'] as String? ?? '',
      job: data['job'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      site: data['site'] as String? ?? '',
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  /// השדות שנשמרים במסמך (בלי id ובלי createdAt).
  Map<String, dynamic> toMap() => {
        'name': name,
        'job': job,
        'phone': phone,
        'site': site,
      };

  /// עותק של הכרטיס עם מזהה חדש.
  BizCard withId(String newId) => BizCard(
        id: newId,
        name: name,
        job: job,
        phone: phone,
        site: site,
        createdAt: createdAt,
      );
}
