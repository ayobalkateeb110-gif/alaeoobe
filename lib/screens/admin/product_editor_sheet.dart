import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../providers/app_state.dart';

class ProductEditorSheet extends StatefulWidget {
  final Product? existing;

  const ProductEditorSheet({super.key, this.existing});

  @override
  State<ProductEditorSheet> createState() => _ProductEditorSheetState();
}

class _ProductEditorSheetState extends State<ProductEditorSheet> {
  late ProductCategory _category;
  late ProductTag _tag;
  late bool _available;
  late TextEditingController _nameCtrl;
  late TextEditingController _brandCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _imageCtrl;
  late TextEditingController _descCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _category = p?.category ?? ProductCategory.phones;
    _tag = p?.tag ?? ProductTag.none;
    _available = p?.available ?? true;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _brandCtrl = TextEditingController(text: p?.brand ?? '');
    _priceCtrl = TextEditingController(
      text: p != null && p.priceUsd > 0 ? p.priceUsd.toString() : '0',
    );
    _imageCtrl = TextEditingController(text: p?.imageUrl ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _priceCtrl.dispose();
    _imageCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال اسم المنتج')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final app = context.read<AppState>();
      final isNew = widget.existing == null;
      final id = widget.existing?.id ??
          'remote_${DateTime.now().millisecondsSinceEpoch}';

      final product = Product(
        id: id,
        category: _category,
        brand: _brandCtrl.text.trim().isEmpty ? 'عام' : _brandCtrl.text.trim(),
        name: _nameCtrl.text.trim(),
        priceUsd: double.tryParse(_priceCtrl.text.trim()) ?? 0,
        description: _descCtrl.text.trim(),
        imageUrl: _imageCtrl.text.trim(),
        available: _available,
        tag: _tag,
        isRemoteOnly: isNew ? true : widget.existing!.isRemoteOnly,
      );

      await app.firestore.saveProductOverride(product);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ التعديلات ونشرها للجميع ✅')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في الحفظ: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isNew ? 'إضافة منتج جديد عن بُعد' : 'تعديل المنتج عن بُعد',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            if (isNew) ...[
              DropdownButtonFormField<ProductCategory>(
                value: _category,
                decoration: const InputDecoration(labelText: 'القسم'),
                items: ProductCategory.values
                    .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _brandCtrl,
              decoration: const InputDecoration(labelText: 'الماركة / التصنيف الفرعي'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'اسم المنتج أو الخدمة'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'السعر النهائي بالدولار (0 = عند الطلب)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _imageCtrl,
              decoration: const InputDecoration(
                labelText: 'رابط الصورة المباشر (اختياري .jpg / .png)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'الوصف والمواصفات'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<ProductTag>(
              value: _tag,
              decoration: const InputDecoration(labelText: 'الوسم التسويقي'),
              items: ProductTag.values
                  .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _tag = v);
              },
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('متوفر حالياً للزبائن'),
              value: _available,
              onChanged: (v) => setState(() => _available = v),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.cloud_upload_rounded),
                label: Text(_saving ? 'جاري الحفظ...' : 'حفظ ونشر فوري'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
