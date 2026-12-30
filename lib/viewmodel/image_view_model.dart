import 'package:flutter/material.dart';
import 'package:project_demo/repository/image_repo.dart';

class ImageViewModel extends ChangeNotifier {
  final ImageRepo _imageRepo;

  ImageViewModel({required this._imageRepo});

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  String? _imageUrl;
  String? get imageUrl => _imageUrl;

  void setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  void setError(String? value) {
    _error = value;
    notifyListeners();
  }

  void setImageUrl(String? value) {
    _imageUrl = value;
    notifyListeners();
  }

  Future<String?> uploadImage(
    String filePath, {
    String folder = 'products',
  }) async {
    setLoading(true);
    setError(null);
    _imageUrl = null;

    try {
      final url = await _imageRepo.uploadImage(filePath, folder: folder);
      _imageUrl = url;
      return url;
    } catch (e) {
      setError(e.toString());
      return null;
    } finally {
      setLoading(false);
    }
  }
}
