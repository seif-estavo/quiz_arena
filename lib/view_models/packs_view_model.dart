import 'package:flutter/foundation.dart';

import '../data/repositories/pack_repository.dart';
import '../models/cloud_failure.dart';
import '../models/question_pack.dart';

class PacksViewModel extends ChangeNotifier {
  PacksViewModel(this._packs, this._playerId);

  final PackRepository _packs;
  final String _playerId;

  List<QuestionPack> _list = const [];
  bool _showMine = true;
  bool _isLoading = false;
  String? _errorMessage;
  int _request = 0;
  bool _isDisposed = false;

  List<QuestionPack> get packs => _list;
  bool get showMine => _showMine;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> show({required bool mine}) async {
    final request = ++_request;
    _showMine = mine;
    _isLoading = true;
    _errorMessage = null;
    _list = const [];
    notifyListeners();
    try {
      final packs = await (mine
          ? _packs.myPacks(_playerId)
          : _packs.community());
      if (request != _request) return;
      _list = packs;
    } on CloudFailure catch (failure) {
      if (request != _request) return;
      _errorMessage = failure.message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> reload() => show(mine: _showMine);

  Future<void> download(QuestionPack pack) => _packs.download(pack);

  @override
  void notifyListeners() {
    if (!_isDisposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
