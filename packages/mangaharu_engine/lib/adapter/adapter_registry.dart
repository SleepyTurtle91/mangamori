import 'site_adapter.dart';

/// Registry maintaining versioned site adapters and matching target URLs.
class AdapterRegistry {
  final List<SiteAdapter> _adapters = [];
  final SiteAdapter _fallbackAdapter = GenericSiteAdapter();

  AdapterRegistry({List<SiteAdapter>? initialAdapters}) {
    if (initialAdapters != null) {
      _adapters.addAll(initialAdapters);
    }
  }

  void register(SiteAdapter adapter) {
    _adapters.removeWhere((a) => a.id == adapter.id);
    _adapters.add(adapter);
  }

  SiteAdapter resolve(Uri url) {
    for (final adapter in _adapters) {
      if (adapter.supports(url)) {
        return adapter;
      }
    }
    return _fallbackAdapter;
  }

  List<SiteAdapter> get registeredAdapters => List.unmodifiable(_adapters);
}
