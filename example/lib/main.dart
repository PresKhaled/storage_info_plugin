import 'package:flutter/material.dart';
import 'package:storage_info_plugin/storage_info_plugin.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  List<StorageInfo> _storages = [];
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _getStorageInfo();
  }

  Future<void> _getStorageInfo() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      final storages = await StorageInfoPlugin.getStorageInfo();
      setState(() {
        _storages = storages;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  IconData _getStorageIcon(String type) {
    switch (type) {
      case 'internal':
        return Icons.phone_android;
      case 'sd_card':
        return Icons.sd_card;
      case 'usb':
        return Icons.usb;
      default:
        return Icons.storage;
    }
  }

  String _getStorageLabel(String type) {
    switch (type) {
      case 'internal':
        return 'التخزين الداخلي';
      case 'sd_card':
        return 'بطاقة SD';
      case 'usb':
        return 'USB';
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('معلومات التخزين'),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _getStorageInfo,
              ),
            ],
          ),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error.isNotEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(_error, textAlign: TextAlign.center),
              ],
            ),
          )
              : _storages.isEmpty
              ? const Center(child: Text('لم يتم العثور على أي وحدة تخزين'))
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _storages.length,
            itemBuilder: (context, index) {
              final storage = _storages[index];
              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getStorageIcon(storage.type),
                            size: 32,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _getStorageLabel(storage.type),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  storage.path,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: storage.usedPercentage / 100,
                        backgroundColor: Colors.grey[200],
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          _buildInfoColumn(
                            'المساحة الكلية',
                            _formatBytes(storage.totalSpace),
                            Colors.blue,
                          ),
                          _buildInfoColumn(
                            'المستخدمة',
                            _formatBytes(storage.usedSpace),
                            Colors.orange,
                          ),
                          _buildInfoColumn(
                            'المتبقية',
                            _formatBytes(storage.freeSpace),
                            Colors.green,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          'المستخدم: ${storage.usedPercentage.toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
