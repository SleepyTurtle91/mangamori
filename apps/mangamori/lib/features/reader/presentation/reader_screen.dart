import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../domain/models/reading_item.dart';
import '../controllers/reader_engine_controller.dart';
import '../controllers/reading_progress_binder.dart';

class ReaderScreen extends StatefulWidget {
  final ReadingItem item;
  final ReaderEngineController engineController;
  final ReadingProgressBinder progressBinder;

  const ReaderScreen({
    super.key,
    required this.item,
    required this.engineController,
    required this.progressBinder,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  WebViewController? _webViewController;
  double _progress = 0.0;
  String _chapterTitle = '';
  String _currentUrl = '';
  bool _canGoBack = false;
  bool _canGoForward = false;

  bool _hasError = false;
  bool _isDesktopFallback = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.item.sourceUrl;
    _chapterTitle = widget.item.lastReadChapter ?? 'Chapter 1';
    widget.progressBinder.startBinding(widget.item);

    _initWebView();

    widget.engineController.eventStream.listen((event) {
      if (mounted) {
        setState(() {
          _progress = widget.engineController.currentPosition;
          _chapterTitle = widget.engineController.currentChapter;
        });
      }
    });
  }

  void _initWebView() {
    try {
      late final WebViewController controller;
      controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..addJavaScriptChannel(
          'MangaHaruBridge',
          onMessageReceived: (JavaScriptMessage message) {
            widget.engineController.handleRawMessage(message.message);
          },
        )
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (String url) async {
              final back = await controller.canGoBack();
              final forward = await controller.canGoForward();
              if (mounted) {
                setState(() {
                  _currentUrl = url;
                  _canGoBack = back;
                  _canGoForward = forward;
                  _hasError = false;
                });
              }
              final adapter = widget.engineController.onUrlLoaded(Uri.parse(url));
              await controller.runJavaScript(adapter.injectScript);
            },
            onWebResourceError: (WebResourceError error) {
              if (mounted) {
                setState(() {
                  _hasError = true;
                  _errorMessage = error.description.isNotEmpty
                      ? error.description
                      : 'Failed to load webpage (${error.errorCode})';
                });
              }
            },
          ),
        )
        ..loadRequest(Uri.parse(widget.item.sourceUrl));

      _webViewController = controller;
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDesktopFallback = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  Future<void> _reinjectActiveAdapter() async {
    if (_webViewController != null) {
      final adapter = widget.engineController.onUrlLoaded(Uri.parse(_currentUrl));
      await _webViewController!.runJavaScript(adapter.injectScript);
      setState(() {});
    }
  }

  void _showAddressBarDialog() {
    final textController = TextEditingController(text: _currentUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reader Navigation Bar (ADR 0008)'),
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(
            labelText: 'Webpage URL',
            hintText: 'https://mangakakalot.gg/...',
            prefixIcon: Icon(Icons.language),
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.url,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Navigate'),
            onPressed: () {
              final raw = textController.text.trim();
              if (raw.isNotEmpty) {
                Navigator.pop(ctx);
                final uri = Uri.tryParse(raw);
                if (uri != null && uri.hasScheme) {
                  setState(() {
                    _currentUrl = raw;
                    _hasError = false;
                  });
                  if (_webViewController != null) {
                    _webViewController!.loadRequest(uri);
                  } else {
                    widget.engineController.onUrlLoaded(uri);
                  }
                }
              }
            },
          ),
        ],
      ),
    );
  }

  void _emitSimulatedEvent(String type, Map<String, dynamic> data) {
    widget.engineController.handleRawMessage('''
    {
      "event": "$type",
      "version": 1,
      "timestamp": ${DateTime.now().millisecondsSinceEpoch},
      "data": ${data.toString().replaceAll("'", '"')}
    }
    ''');
  }

  @override
  void dispose() {
    widget.progressBinder.flushSave(widget.item);
    widget.progressBinder.stopBinding();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeAdapterName = widget.engineController.activeAdapter?.name ?? 'Tracking Disabled';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Go Back',
          onPressed: _canGoBack ? () => _webViewController?.goBack() : null,
        ),
        title: InkWell(
          onTap: _showAddressBarDialog,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.item.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$_chapterTitle • $_currentUrl',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.edit, size: 12, color: Colors.grey),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            tooltip: 'Go Forward',
            onPressed: _canGoForward ? () => _webViewController?.goForward() : null,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload Page',
            onPressed: () {
              setState(() {
                _hasError = false;
              });
              _webViewController?.reload();
            },
          ),
          PopupMenuButton<AdapterOverrideMode>(
            icon: const Icon(Icons.tune),
            tooltip: 'Engine Adapter Options (ADR 0008)',
            onSelected: (mode) {
              widget.engineController.setOverrideMode(mode);
              _reinjectActiveAdapter();
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(
                value: AdapterOverrideMode.auto,
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      color: widget.engineController.overrideMode == AdapterOverrideMode.auto
                          ? Colors.deepPurpleAccent
                          : null,
                    ),
                    const SizedBox(width: 8),
                    const Text('Auto-Detect Adapter (Default)'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: AdapterOverrideMode.mangakakalot,
                child: Row(
                  children: [
                    Icon(
                      Icons.extension,
                      color: widget.engineController.overrideMode == AdapterOverrideMode.mangakakalot
                          ? Colors.deepPurpleAccent
                          : null,
                    ),
                    const SizedBox(width: 8),
                    const Text('Force Mangakakalot V1'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: AdapterOverrideMode.generic,
                child: Row(
                  children: [
                    Icon(
                      Icons.language,
                      color: widget.engineController.overrideMode == AdapterOverrideMode.generic
                          ? Colors.deepPurpleAccent
                          : null,
                    ),
                    const SizedBox(width: 8),
                    const Text('Force Generic Web Companion'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: AdapterOverrideMode.disabled,
                child: Row(
                  children: [
                    Icon(
                      Icons.block,
                      color: widget.engineController.overrideMode == AdapterOverrideMode.disabled
                          ? Colors.redAccent
                          : null,
                    ),
                    const SizedBox(width: 8),
                    const Text('Disable Engine Tracking'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24.0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                color: Colors.black12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Observer: $activeAdapterName',
                      style: const TextStyle(fontSize: 10, color: Colors.deepPurpleAccent),
                    ),
                    Text(
                      '${(_progress * 100).toInt()}% Read',
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              LinearProgressIndicator(value: _progress),
            ],
          ),
        ),
      ),
      body: _isDesktopFallback
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.desktop_windows, size: 64, color: Colors.deepPurpleAccent),
                    const SizedBox(height: 16),
                    const Text(
                      'Desktop Web Companion Simulator',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Active Source: $_currentUrl',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.edit_location_alt),
                      label: const Text('Change Active URL'),
                      onPressed: _showAddressBarDialog,
                    ),
                    const SizedBox(height: 24),

                    // Test Observer Control Panel
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Simulate Engine Observer Events',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 12),
                            Text('Scroll Position: ${(_progress * 100).toInt()}%'),
                            Slider(
                              value: _progress,
                              onChanged: (val) {
                                setState(() {
                                  _progress = val;
                                });
                                _emitSimulatedEvent('POSITION_CHANGED', {'position': val});
                              },
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton(
                                  onPressed: () => _emitSimulatedEvent(
                                    'CHAPTER_DETECTED',
                                    {'chapter': 'Chapter 25'},
                                  ),
                                  child: const Text('Simulate Chapter 25'),
                                ),
                                OutlinedButton(
                                  onPressed: () => _emitSimulatedEvent(
                                    'TITLE_DETECTED',
                                    {'title': widget.item.title},
                                  ),
                                  child: const Text('Simulate Title Event'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : _hasError
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.amberAccent),
                        const SizedBox(height: 16),
                        const Text(
                          'Webpage Load Error',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _errorMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry Loading Page'),
                          onPressed: () {
                            setState(() {
                              _hasError = false;
                            });
                            _webViewController?.loadRequest(Uri.parse(_currentUrl));
                          },
                        ),
                      ],
                    ),
                  ),
                )
              : (_webViewController != null
                  ? WebViewWidget(controller: _webViewController!)
                  : const Center(child: CircularProgressIndicator())),
    );
  }
}
