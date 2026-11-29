import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'cloud.dart';
import 'data.dart';
import 'screens.dart';

const orderStages = Track.orderStages;

int _ts(QueryDocumentSnapshot<Map<String, dynamic>> d) {
  final t = d.data()['ts'];
  return t is Timestamp ? t.millisecondsSinceEpoch : 1 << 50; // الطلب الذي لم يُزامَن بعد يُعتبر الأحدث
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: C.bg, scrolledUnderElevation: 0),
        body: !Cloud.ready
            ? const Pg('حسابي', 'الحسابات تحتاج اتصالاً بالخادم', [Panel(child: T('خدمة الحسابات غير مفعّلة بعد في هذا الإصدار. يمكنك الطلب كضيف عبر واتساب دون حساب.', c: C.dim))])
            : StreamBuilder<User?>(
                stream: FirebaseAuth.instance.authStateChanges(),
                initialData: FirebaseAuth.instance.currentUser,
                builder: (_, s) => s.data == null ? const _Login() : _Profile(s.data!),
              ),
      );
}

class _Login extends StatefulWidget {
  const _Login();
  @override
  State<_Login> createState() => _LoginState();
}

class _LoginState extends State<_Login> {
  bool reg = false, busy = false;
  String? err;
  final em = TextEditingController(), pw = TextEditingController(), nm = TextEditingController(), ph = TextEditingController();

  String _msg(String c) => switch (c) {
        'email-already-in-use' => 'هذا البريد مسجّل مسبقاً، سجّل الدخول',
        'invalid-email' => 'البريد الإلكتروني غير صالح',
        'weak-password' => 'كلمة السر ضعيفة (6 أحرف على الأقل)',
        'network-request-failed' => 'لا يوجد اتصال بالإنترنت',
        'user-not-found' || 'wrong-password' || 'invalid-credential' => 'البريد أو كلمة السر غير صحيحة',
        _ => 'تعذّر تنفيذ العملية ($c)',
      };

  Future<void> _go() async {
    setState(() { busy = true; err = null; });
    try {
      final a = FirebaseAuth.instance;
      if (reg) {
        final c = await a.createUserWithEmailAndPassword(email: em.text.trim(), password: pw.text);
        await c.user?.updateDisplayName(nm.text.trim());
        FirebaseFirestore.instance.doc('users/${c.user!.uid}').set({'name': nm.text.trim(), 'phone': ph.text.trim()}).catchError((_) {});
        Cart.i.setContact(nm.text, ph.text);
      } else {
        await a.signInWithEmailAndPassword(email: em.text.trim(), password: pw.text);
      }
    } on FirebaseAuthException catch (e) {
      err = _msg(e.code);
    } catch (_) {
      err = 'تعذّر الاتصال. تحقق من الإنترنت';
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _reset() async {
    if (em.text.trim().isEmpty) { setState(() => err = 'اكتب بريدك أولاً ثم اضغط "نسيت كلمة السر"'); return; }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: em.text.trim());
      setState(() => err = 'أرسلنا رابط إعادة التعيين إلى بريدك');
    } on FirebaseAuthException catch (e) {
      setState(() => err = _msg(e.code));
    }
  }

  @override
  Widget build(BuildContext context) => Pg(reg ? 'أنشئ حسابك' : 'تسجيل الدخول', reg ? 'تابع طلباتك وصيانتك من أي جهاز' : 'مرحباً بعودتك', [
        if (reg) ...[
          TextField(controller: nm, decoration: fld('الاسم', icon: const Icon(Icons.person_outline))),
          gap(8),
          TextField(controller: ph, keyboardType: TextInputType.phone, decoration: fld('رقم الهاتف', icon: const Icon(Icons.phone_outlined))),
          gap(8),
        ],
        TextField(controller: em, keyboardType: TextInputType.emailAddress, decoration: fld('البريد الإلكتروني', icon: const Icon(Icons.mail_outline))),
        gap(8),
        TextField(controller: pw, obscureText: true, decoration: fld('كلمة السر (6 أحرف على الأقل)', icon: const Icon(Icons.lock_outline))),
        if (err != null) ...[gap(8), T(err!, c: C.hot)],
        gap(14),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: busy ? null : _go, child: Text(busy ? '...' : (reg ? 'إنشاء الحساب' : 'دخول')))),
        TextButton(onPressed: () => setState(() { reg = !reg; err = null; }), child: Text(reg ? 'لدي حساب: تسجيل الدخول' : 'ليس لدي حساب: إنشاء حساب')),
        if (!reg) TextButton(onPressed: _reset, child: const Text('نسيت كلمة السر؟')),
      ]);
}

class _Profile extends StatelessWidget {
  final User u;
  const _Profile(this.u);
  @override
  Widget build(BuildContext context) => Pg('حسابي', u.email ?? '', [
        Panel(child: Row(children: [
          CircleAvatar(radius: 22, backgroundColor: C.brand, child: Text((u.displayName ?? u.email ?? '?').padRight(1)[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [T(u.displayName ?? 'عميلنا العزيز', w: FontWeight.w800), T(u.email ?? '', z: 12, c: C.dim)])),
        ])),
        if (u.uid == Cfg.adminUid) ...[
          gap(12),
          FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPage())), icon: const Icon(Icons.dashboard_customize_rounded), label: const Text('لوحة المالك')),
        ],
        gap(20),
        const T('طلباتي', z: 18, w: FontWeight.w800),
        gap(8),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('orders').where('uid', isEqualTo: u.uid).snapshots(),
          builder: (_, s) {
            final docs = [...?s.data?.docs]..sort((a, b) => _ts(b).compareTo(_ts(a)));
            if (docs.isEmpty) return const T('لا توجد طلبات بعد. أضف منتجات للسلة وأرسل طلبك وسيظهر هنا.', c: C.dim);
            return Column(children: [for (final d in docs) _OrderCard(d.id, d.data())]);
          },
        ),
        gap(16),
        OutlinedButton.icon(onPressed: () => FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout_rounded), label: const Text('تسجيل الخروج')),
      ]);
}

class _OrderCard extends StatelessWidget {
  final String id;
  final Map<String, dynamic> d;
  const _OrderCard(this.id, this.d);
  @override
  Widget build(BuildContext context) {
    final st = ((d['status'] ?? 0) as num).toInt().clamp(0, orderStages.length - 1).toInt();
    final total = ((d['total'] ?? 0) as num).toDouble();
    final n = ((d['items'] ?? []) as List).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(r: 18, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: T(id, w: FontWeight.w800)), T('\$${total.toStringAsFixed(0)} · $n بنود', z: 12, c: C.dim)]),
        gap(8),
        ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: (st + 1) / orderStages.length, minHeight: 6, backgroundColor: C.line, color: st == orderStages.length - 1 ? C.ok : C.brand)),
        gap(6),
        T(orderStages[st], z: 13, w: FontWeight.w700),
      ])),
    );
  }
}

// ───── لوحة المالك ─────
class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  @override
  State<AdminPage> createState() => _AdminState();
}

class _AdminState extends State<AdminPage> {
  final rate = TextEditingController(text: Cfg.rate.round().toString()), code = TextEditingController();
  final ban = TextEditingController(text: [for (final b in Store.banners) '${b['t']}|${b['s']}'].join('\n'));
  int stage = 0;
  final db = FirebaseFirestore.instance;
  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(backgroundColor: C.bg, scrolledUnderElevation: 0),
        body: Pg('لوحة المالك', 'سعر الصرف والصيانة والطلبات', [
          const Panel(r: 18, child: T('لتعديل سعر أو توفر أو صورة أي منتج: افتحه من الكتالوج واضغط أيقونة القلم في الأعلى. يظهر التغيير عند كل الزبائن فورًا.', z: 13)),
          gap(16),
          const T('شريط العروض في الرئيسية', w: FontWeight.w800),
          gap(4),
          const T('كل سطر عرض بصيغة: العنوان|الوصف (حتى 3 أسطر). اتركه فارغًا لإخفاء الشريط.', z: 12, c: C.dim),
          gap(8),
          TextField(controller: ban, maxLines: 4, decoration: fld('خصم 10\$ على أجهزة سامسونج|حتى نهاية الأسبوع')),
          gap(8),
          FilledButton(onPressed: () {
            final rows = [for (final l in ban.text.split('\n')) if (l.trim().isNotEmpty) {'t': l.split('|').first.trim(), 's': l.contains('|') ? l.split('|').sublist(1).join('|').trim() : ''}];
            db.doc('config/home').set({'banners': rows.take(3).toList()});
            _snack('تم نشر العروض');
          }, child: const Text('نشر العروض')),
          gap(20),
          const T('سعر الصرف لكل الزبائن', w: FontWeight.w800),
          gap(8),
          Row(children: [
            Expanded(child: TextField(controller: rate, keyboardType: TextInputType.number, decoration: fld('ليرة جديدة لكل 1 دولار'))),
            const SizedBox(width: 8),
            FilledButton(onPressed: () {
              final v = double.tryParse(rate.text.trim());
              if (v != null && v > 0) { db.doc('config/app').set({'rate': v}, SetOptions(merge: true)); _snack('تم نشر السعر الجديد'); }
            }, child: const Text('نشر')),
          ]),
          gap(20),
          const T('حالة جهاز في الصيانة', w: FontWeight.w800),
          gap(8),
          TextField(controller: code, textCapitalization: TextCapitalization.characters, decoration: fld('رقم الطلب، مثال: AY-1050')),
          gap(8),
          Wrap(spacing: 8, children: [for (var i = 0; i < Track.stages.length; i++) ChoiceChip(label: Text(Track.stages[i]), selected: stage == i, onSelected: (_) => setState(() => stage = i))]),
          gap(8),
          FilledButton(onPressed: () {
            if (code.text.trim().isEmpty) return;
            db.doc('repairs/${code.text.trim().toUpperCase()}').set({'stage': stage});
            _snack('تم الحفظ');
          }, child: const Text('حفظ حالة الجهاز')),
          gap(20),
          const T('كل الطلبات', w: FontWeight.w800),
          gap(8),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: db.collection('orders').snapshots(),
            builder: (_, s) {
              final docs = [...?s.data?.docs]..sort((a, b) => _ts(b).compareTo(_ts(a)));
              return Column(children: [for (final d in docs) _AdminOrder(d)]);
            },
          ),
        ]),
      );
}

class _AdminOrder extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> d;
  const _AdminOrder(this.d);
  @override
  Widget build(BuildContext context) {
    final m = d.data();
    final items = [for (final x in (m['items'] ?? []) as List) '${x['t']} × ${x['q']}'].join('، ');
    final st = ((m['status'] ?? 0) as num).toInt().clamp(0, orderStages.length - 1).toInt();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(r: 18, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: T('${d.id} · ${m['name'] ?? ''}', w: FontWeight.w800)), T('\$${((m['total'] ?? 0) as num).toStringAsFixed(0)}', c: C.hot, w: FontWeight.w800)]),
        T('${m['phone'] ?? ''} · ${m['delivery'] == true ? 'توصيل' : 'من المحل'}', z: 12, c: C.dim),
        T(items, z: 12),
        DropdownButton<int>(
          value: st, isExpanded: true,
          items: [for (var i = 0; i < orderStages.length; i++) DropdownMenuItem(value: i, child: Text(orderStages[i]))],
          onChanged: (v) => d.reference.update({'status': v}),
        ),
      ])),
    );
  }
}

/// تعديل منتج عن بعد: السعر النهائي، التوفر، رابط الصورة، الوصف
void editItem(BuildContext c, Item x) {
  final p = TextEditingController(text: x.usd.toStringAsFixed(x.usd % 1 == 0 ? 0 : 1));
  final im = TextEditingController(text: x.img ?? ''), ds = TextEditingController(text: x.desc ?? '');
  bool out = x.out;
  String tag = x.tag;
  final ref = FirebaseFirestore.instance.collection('catalog').doc(x.key);
  showModalBottomSheet(
    context: c, isScrollControlled: true, backgroundColor: C.card, showDragHandle: true,
    builder: (_) => StatefulBuilder(
      builder: (ctx, set) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          T('تعديل: ${x.title}', z: 18, w: FontWeight.w800),
          gap(12),
          TextField(controller: p, keyboardType: TextInputType.number, decoration: fld('السعر النهائي بالدولار (0 = عند الطلب)')),
          gap(8),
          TextField(controller: im, decoration: fld('رابط الصورة (اختياري)')),
          gap(8),
          TextField(controller: ds, maxLines: 3, decoration: fld('وصف أو مواصفات (اختياري)')),
          Wrap(spacing: 8, children: [
            for (final e in const {'': 'بدون وسم', 'new': 'وصل حديثاً', 'deal': 'عرض اليوم'}.entries)
              ChoiceChip(label: Text(e.value), selected: tag == e.key, onSelected: (_) => set(() => tag = e.key)),
          ]),
          SwitchListTile(contentPadding: EdgeInsets.zero, value: !out, onChanged: (v) => set(() => out = !v), title: const Text('متوفر')),
          Row(children: [
            Expanded(child: FilledButton(onPressed: () {
              ref.set({'price': double.tryParse(p.text.trim()) ?? x.usd, 'out': out, 'img': im.text.trim(), 'desc': ds.text.trim(), 'tag': tag});
              Navigator.pop(ctx);
            }, child: const Text('حفظ'))),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: () { ref.delete(); Navigator.pop(ctx); }, child: const Text('الأصلي')),
          ]),
        ])),
      ),
    ),
  );
}
