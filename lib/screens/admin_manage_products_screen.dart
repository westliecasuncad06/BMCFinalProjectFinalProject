import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/peso_text.dart';
import '../utils/image_url.dart';

class AdminManageProductsScreen extends StatefulWidget {
  const AdminManageProductsScreen({super.key});

  @override
  State<AdminManageProductsScreen> createState() =>
      _AdminManageProductsScreenState();
}

class _AdminManageProductsScreenState extends State<AdminManageProductsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Archived'),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('products')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final allDocs = snapshot.data?.docs ?? [];
          if (allDocs.isEmpty) {
            return const Center(child: Text('No products yet'));
          }

          // Split into active and archived lists. Treat missing 'archived' as false (active)
          final activeDocs = allDocs.where((d) {
            final data = d.data() as Map<String, dynamic>;
            return data['archived'] != true;
          }).toList();
          final archivedDocs = allDocs.where((d) {
            final data = d.data() as Map<String, dynamic>;
            return data['archived'] == true;
          }).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _ProductList(docs: activeDocs, archived: false),
              _ProductList(docs: archivedDocs, archived: true),
            ],
          );
        },
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  final List<QueryDocumentSnapshot> docs;
  final bool archived;
  const _ProductList({required this.docs, required this.archived});

  @override
  Widget build(BuildContext context) {
    if (docs.isEmpty) {
      return Center(
        child: Text(archived ? 'No archived products' : 'No active products'),
      );
    }
    return ListView.separated(
      itemCount: docs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final doc = docs[index];
        final data = doc.data() as Map<String, dynamic>;
        final name = data['name']?.toString() ?? 'Unnamed';
        final price = (data['price'] is num)
            ? (data['price'] as num).toDouble()
            : double.tryParse('${data['price']}') ?? 0.0;
        final available = (data['available'] is bool)
            ? data['available'] as bool
            : true;
        final imageUrl = data['imageUrl']?.toString();

        return ListTile(
          // Only show the toggle in trailing to avoid overflow
          leading: imageUrl != null && imageUrl.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    prepareNetworkImageUrl(imageUrl),
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      print(
                        'Admin product image load error for URL: $imageUrl',
                      );
                      print('Error: $error');
                      return const Icon(Icons.image_not_supported);
                    },
                  ),
                )
              : const Icon(Icons.local_cafe),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (archived)
                Padding(
                  padding: const EdgeInsets.only(left: 6.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.brown.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Archived',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.brown.shade700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          subtitle: PesoText(
            amount: price,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.brown.shade700,
            ),
          ),
          trailing: SizedBox(
            width: 140,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Edit button
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Edit',
                  icon: Icon(Icons.edit, color: Colors.blue.shade600, size: 20),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => _EditProductScreen(
                          productId: doc.id,
                          initialData: data,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 4),
                // Archive / Unarchive button
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: archived ? 'Unarchive' : 'Archive',
                  icon: Icon(
                    archived ? Icons.unarchive : Icons.archive,
                    color: archived
                        ? Colors.green.shade600
                        : Colors.brown.shade600,
                    size: 20,
                  ),
                  onPressed: () async {
                    try {
                      await doc.reference.update({'archived': !archived});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            archived ? 'Product restored' : 'Product archived',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('Failed: $e')));
                    }
                  },
                ),
                const SizedBox(width: 4),
                // Availability toggle (disabled if archived)
                Transform.scale(
                  scale: 0.8,
                  child: Switch(
                    value: available,
                    onChanged: archived
                        ? null
                        : (val) async {
                            try {
                              await doc.reference.update({'available': val});
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Failed to update availability: $e',
                                  ),
                                ),
                              );
                            }
                          },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EditProductScreen extends StatefulWidget {
  final String productId;
  final Map<String, dynamic> initialData;
  const _EditProductScreen({
    required this.productId,
    required this.initialData,
  });

  @override
  State<_EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<_EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _price;
  late final TextEditingController _imageUrl;
  bool _available = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: widget.initialData['name']?.toString() ?? '',
    );
    _description = TextEditingController(
      text: widget.initialData['description']?.toString() ?? '',
    );
    final priceVal = (widget.initialData['price'] is num)
        ? (widget.initialData['price'] as num).toDouble()
        : double.tryParse('${widget.initialData['price']}') ?? 0.0;
    _price = TextEditingController(text: priceVal.toStringAsFixed(2));
    _imageUrl = TextEditingController(
      text: widget.initialData['imageUrl']?.toString() ?? '',
    );
    _available = (widget.initialData['available'] is bool)
        ? widget.initialData['available'] as bool
        : true;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(widget.productId)
          .update({
            'name': _name.text.trim(),
            'description': _description.text.trim(),
            'price': double.tryParse(_price.text.trim()) ?? 0.0,
            'imageUrl': _imageUrl.text.trim(),
            'available': _available,
            'updatedAt': FieldValue.serverTimestamp(),
          });
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _imageUrl,
                decoration: const InputDecoration(labelText: 'Image URL'),
                keyboardType: TextInputType.url,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter image URL';
                  if (!v.startsWith('http')) return 'Enter valid URL';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Product Name'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter description' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _price,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter price';
                  if (double.tryParse(v) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Available'),
                value: _available,
                onChanged: (val) => setState(() => _available = val),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
