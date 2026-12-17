import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'biz_card.dart';
import 'card_screen.dart';
import 'cards_list_screen.dart';
import 'cards_db.dart';

/// טופס יצירה / עריכה של כרטיס ביקור.
class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.editing});

  /// אם לא null - המסך במצב עריכה של הכרטיס הזה.
  final BizCard? editing;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _job = TextEditingController();
  final _phone = TextEditingController();
  final _site = TextEditingController();
  bool _saving = false;

  bool get _isEdit => widget.editing != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      // TODO 9: למלא את ארבעת ה-controllers מ-widget.editing!
      final c = widget.editing!;
      _name.text = c.name;
      _job.text = c.job;
      _phone.text = c.phone;
      _site.text = c.site;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _job.dispose();
    _phone.dispose();
    _site.dispose();
    super.dispose();
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _name.clear();
    _job.clear();
    _phone.clear();
    _site.clear();
  }

  void _showMsg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final card = BizCard(
      id: widget.editing?.id ?? '',
      name: _name.text.trim(),
      job: _job.text.trim(),
      phone: _phone.text.trim(),
      site: _site.text.trim(),
      createdAt: widget.editing?.createdAt,
    );

    setState(() => _saving = true);
    try {
      if (!_isEdit) {
        final data = {
          ...card.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        };
        // TODO 1: await CardsDb.cards.add(data) ולשמור במשתנה doc
        final doc = await CardsDb.cards.add(data);
        // TODO 2: final saved = card.withId(doc.id);
        final saved = card.withId(doc.id);
        // TODO 3: mounted, הודעה 'נשמר בענן', _clearForm(), מעבר ל-CardScreen(card: saved)
        if (!mounted) return;
        _showMsg('נשמר בענן');
        _clearForm();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CardScreen(card: saved)),
        );
      } else {
        // TODO 10: update למסמך הקיים, mounted, הודעה 'הכרטיס עודכן', Navigator.pop
        // update (ולא set) - כדי לשמור על createdAt והכרטיס לא ייעלם מהרשימה
        await CardsDb.cards.doc(widget.editing!.id).update(card.toMap());
        if (!mounted) return;
        _showMsg('הכרטיס עודכן');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) _showMsg('שגיאה: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _validateName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'חובה למלא שם';
    if (v.length > 40) return 'עד 40 תווים';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'עריכת כרטיס' : 'כרטיס ביקור חדש'),
        actions: [
          if (!_isEdit)
            TextButton.icon(
              icon: const Icon(Icons.list),
              label: const Text('הכרטיסים שלי'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CardsListScreen()),
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _name,
                  maxLength: 40,
                  decoration: const InputDecoration(
                    labelText: 'שם *',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: _validateName,
                ),
                TextFormField(
                  controller: _job,
                  decoration: const InputDecoration(
                    labelText: 'תפקיד',
                    prefixIcon: Icon(Icons.work),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'טלפון',
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _site,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'אתר',
                    prefixIcon: Icon(Icons.language),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.cloud_upload),
                  label: Text(_isEdit ? 'שמור שינויים' : 'שמור בענן'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
