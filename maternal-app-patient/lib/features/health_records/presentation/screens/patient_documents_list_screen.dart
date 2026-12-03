import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class PatientDocumentsListScreen extends StatefulWidget {
  const PatientDocumentsListScreen({super.key});

  @override
  State<PatientDocumentsListScreen> createState() =>
      _PatientDocumentsListScreenState();
}

class _PatientDocumentsListScreenState
    extends State<PatientDocumentsListScreen> {
  SupabaseClient? get _supabase => SupabaseService.clientOrNull;
  bool _isLoading = true;
  List<FileObject> _documents = [];

  @override
  void initState() {
    super.initState();
    _fetchDocuments();
  }

  Future<void> _fetchDocuments() async {
    setState(() => _isLoading = true);
    try {
      final userId = LocalAuthService.effectivePatientId;
      final client = _supabase;
      if (userId == null || client == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final List<FileObject> objects = await client.storage
          .from(ChiguruSchema.patientDocumentsBucket)
          .list(path: userId);

      _documents =
          objects.where((obj) => obj.name != '.emptyFolderPlaceholder').toList();

      _documents.sort((a, b) {
        if (a.createdAt == null || b.createdAt == null) return 0;
        return b.createdAt!.compareTo(a.createdAt!);
      });
    } catch (e) {
      debugPrint("Error fetching docs: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _viewDocument(String fileName) async {
    try {
      final userId = LocalAuthService.effectivePatientId;
      final client = _supabase;
      if (userId == null || client == null) return;

      final path = '$userId/$fileName';
      final url = client.storage
          .from(ChiguruSchema.patientDocumentsBucket)
          .getPublicUrl(path);
      
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch URL';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open document: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Documents',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: theme.colorScheme.primary,
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _documents.isEmpty
              ? _buildEmptyState(theme)
              : RefreshIndicator(
                  onRefresh: _fetchDocuments,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: _documents.length,
                    itemBuilder: (context, index) {
                      final doc = _documents[index];
                      return _buildDocCard(theme, doc);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open_rounded, size: 80, color: theme.colorScheme.secondary.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            'No documents found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your doctor has not uploaded any documents yet.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildDocCard(ThemeData theme, FileObject doc) {
    bool isImage = doc.name.toLowerCase().endsWith('.jpg') || 
                   doc.name.toLowerCase().endsWith('.jpeg') || 
                   doc.name.toLowerCase().endsWith('.png');

    IconData icon = isImage ? Icons.image_rounded : Icons.picture_as_pdf_rounded;

    final parsedDate = doc.createdAt != null ? DateTime.tryParse(doc.createdAt!) : null;
    final date = parsedDate != null 
        ? '${parsedDate.year}-${parsedDate.month.toString().padLeft(2,'0')}-${parsedDate.day.toString().padLeft(2,'0')} ${parsedDate.hour}:${parsedDate.minute.toString().padLeft(2,'0')}'
        : 'Unknown date';

    final userId = LocalAuthService.effectivePatientId;
    final String path = userId != null ? '$userId/${doc.name}' : doc.name;
    final client = _supabase;
    final String url = client != null
        ? client.storage
            .from(ChiguruSchema.patientDocumentsBucket)
            .getPublicUrl(path)
        : '';

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: theme.colorScheme.primary),
        ),
        title: Text(
          doc.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(date, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
        children: [
          if (isImage)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Text('Could not load image preview'),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Open Full Document'),
              onPressed: () => _viewDocument(doc.name),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
