import 'package:flutter/material.dart';

/// View state enum for tracking UI state
enum ViewState { initial, loading, loaded, error, empty }

/// Base provider class with common functionality
abstract class BaseProvider extends ChangeNotifier {
  ViewState _viewState = ViewState.initial;
  String? _errorMessage;
  bool _isDisposed = false;

  ViewState get viewState => _viewState;
  String? get errorMessage => _errorMessage;

  bool get isInitial => _viewState == ViewState.initial;
  bool get isLoading => _viewState == ViewState.loading;
  bool get isLoaded => _viewState == ViewState.loaded;
  bool get isError => _viewState == ViewState.error;
  bool get isEmpty => _viewState == ViewState.empty;

  /// Set view state
  void setViewState(ViewState state, {String? errorMessage}) {
    if (_isDisposed) return;
    
    _viewState = state;
    _errorMessage = errorMessage;
    notifyListeners();
  }

  /// Set loading state
  void setLoading() => setViewState(ViewState.loading);

  /// Set loaded state
  void setLoaded() => setViewState(ViewState.loaded);

  /// Set error state
  void setError(String message) => setViewState(ViewState.error, errorMessage: message);

  /// Set empty state
  void setEmpty() => setViewState(ViewState.empty);

  /// Reset to initial state
  void reset() {
    if (_isDisposed) return;
    
    _viewState = ViewState.initial;
    _errorMessage = null;
    notifyListeners();
  }

  /// Safe notify listeners
  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Execute async operation with state management
  Future<T?> executeAsync<T>({
    required Future<T> Function() operation,
    bool showLoading = true,
    void Function(T)? onSuccess,
    void Function(String)? onError,
  }) async {
    try {
      if (showLoading) setLoading();

      final result = await operation();

      if (!_isDisposed) {
        setLoaded();
        onSuccess?.call(result);
      }

      return result;
    } catch (e) {
      if (!_isDisposed) {
        final errorMsg = e.toString();
        setError(errorMsg);
        onError?.call(errorMsg);
      }
      return null;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

/// Provider state wrapper for better UI state management
class ProviderState<T> {
  final ViewState state;
  final T? data;
  final String? errorMessage;

  const ProviderState._({
    required this.state,
    this.data,
    this.errorMessage,
  });

  factory ProviderState.initial() => const ProviderState._(state: ViewState.initial);
  factory ProviderState.loading() => const ProviderState._(state: ViewState.loading);
  factory ProviderState.loaded(T data) => ProviderState._(state: ViewState.loaded, data: data);
  factory ProviderState.error(String message) => ProviderState._(state: ViewState.error, errorMessage: message);
  factory ProviderState.empty() => const ProviderState._(state: ViewState.empty);

  bool get isInitial => state == ViewState.initial;
  bool get isLoading => state == ViewState.loading;
  bool get isLoaded => state == ViewState.loaded;
  bool get isError => state == ViewState.error;
  bool get isEmpty => state == ViewState.empty;

  /// Map over the data
  ProviderState<R> map<R>(R Function(T) mapper) {
    if (data != null && isLoaded) {
      return ProviderState.loaded(mapper(data as T));
    }
    return ProviderState._(state: state, errorMessage: errorMessage);
  }

  /// Handle different states with callbacks
  R when<R>({
    required R Function() initial,
    required R Function() loading,
    required R Function(T data) loaded,
    required R Function(String message) error,
    required R Function() empty,
  }) {
    switch (state) {
      case ViewState.initial:
        return initial();
      case ViewState.loading:
        return loading();
      case ViewState.loaded:
        return loaded(data as T);
      case ViewState.error:
        return error(errorMessage ?? 'Unknown error');
      case ViewState.empty:
        return empty();
    }
  }

  /// Handle state with optional callbacks
  R maybeWhen<R>({
    R Function()? initial,
    R Function()? loading,
    R Function(T data)? loaded,
    R Function(String message)? error,
    R Function()? empty,
    required R Function() orElse,
  }) {
    switch (state) {
      case ViewState.initial:
        return initial?.call() ?? orElse();
      case ViewState.loading:
        return loading?.call() ?? orElse();
      case ViewState.loaded:
        return loaded?.call(data as T) ?? orElse();
      case ViewState.error:
        return error?.call(errorMessage ?? 'Unknown error') ?? orElse();
      case ViewState.empty:
        return empty?.call() ?? orElse();
    }
  }
}

/// Mixin for pagination support
mixin PaginationMixin on BaseProvider {
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  void resetPagination() {
    _currentPage = 1;
    _totalPages = 1;
    _hasMore = true;
    _isLoadingMore = false;
  }

  void setIsLoadingMore(bool value) {
    _isLoadingMore = value;
    notifyListeners();
  }

  void updatePagination({
    required int currentPage,
    required int totalPages,
    required bool hasMore,
  }) {
    _currentPage = currentPage;
    _totalPages = totalPages;
    _hasMore = hasMore;
    _isLoadingMore = false;
    notifyListeners();
  }
}

/// Mixin for search functionality
mixin SearchMixin on BaseProvider {
  String _searchQuery = '';
  bool _isSearching = false;

  String get searchQuery => _searchQuery;
  bool get isSearching => _isSearching;

  void setSearchQuery(String query) {
    _searchQuery = query;
    _isSearching = query.isNotEmpty;
    notifyListeners();
    onSearchQueryChanged(query);
  }

  void clearSearch() {
    _searchQuery = '';
    _isSearching = false;
    notifyListeners();
    onSearchCleared();
  }

  /// Override to handle search query changes
  void onSearchQueryChanged(String query);

  /// Override to handle search clear
  void onSearchCleared() {}
}

/// Mixin for filter functionality
mixin FilterMixin<T> on BaseProvider {
  final Map<String, dynamic> _filters = {};
  List<T> _filteredItems = [];
  List<T> _allItems = [];

  Map<String, dynamic> get filters => Map.unmodifiable(_filters);
  List<T> get filteredItems => _filteredItems;
  bool get hasActiveFilters => _filters.isNotEmpty;

  void setFilter(String key, dynamic value) {
    _filters[key] = value;
    _applyFilters();
  }

  void removeFilter(String key) {
    _filters.remove(key);
    _applyFilters();
  }

  void clearFilters() {
    _filters.clear();
    _filteredItems = List.from(_allItems);
    notifyListeners();
  }

  void setAllItems(List<T> items) {
    _allItems = items;
    _applyFilters();
  }

  void _applyFilters() {
    if (_filters.isEmpty) {
      _filteredItems = List.from(_allItems);
    } else {
      _filteredItems = _allItems.where((item) => filterItem(item, _filters)).toList();
    }
    notifyListeners();
  }

  /// Override to implement filter logic
  bool filterItem(T item, Map<String, dynamic> filters);
}
