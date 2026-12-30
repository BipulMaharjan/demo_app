
import 'package:flutter/material.dart';
import 'package:project_demo/repository/user_repo.dart';
import 'package:project_demo/model/user_model.dart';

class UserViewModel extends ChangeNotifier {

  final UserRepo _userRepo;

  UserViewModel({required this._userRepo});

  bool _visibility = false;
  bool get visibility => _visibility;

  void updateVisibility(bool value) {
    _visibility = value;
    notifyListeners();
  }

  bool _loading = false;
  bool get loading => _loading;

  void setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String? _userId;
  String? get userId => _userId;

  void setUserId(String? value) {
    _userId = value;
    notifyListeners();
  }

  String? _error;
  String? get error => _error;

  void setError(String? value) {
    _error = value;
    notifyListeners();
  }

  UserModel? _users;
  UserModel? get users => _users;

  List<UserModel>? _allUser;
  List<UserModel>? get allUser => _allUser;

  Future<void> getUserById(String id) async {
    setLoading(true);
    setError(null);
    try {
      final data = await _userRepo.getUserById(id);
      _users = data;
    } on Exception catch (e) {
      setError(e.toString());
      _users = null;
    } finally {
      setLoading(false);
    }
  }

  Future<void> getAllUser() async {
    setLoading(true);
    setError(null);
    try {
      final data = await _userRepo.getAllUser();
      _allUser = data;
    } on Exception catch (e) {
      setError(e.toString());
      _allUser = null;
    } finally {
      setLoading(false);
    }
  }



  // LOGIN
  Future<bool> login(String email, String password) async {
    setLoading(true);
    setError(null);

    try {
      final uid = await _userRepo.login(email, password);
      setUserId(uid);
      return true;
    } catch (e) {
      setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  // REGISTER
  Future<bool> register(String email, String password) async {
    setLoading(true);
    setError(null);

    try {
      final uid = await _userRepo.register(email, password);
      setUserId(uid);
      return true;
    } catch (e) {
      setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  // LOGOUT
  Future<bool> logout() async {
    setLoading(true);
    setError(null);

    try {
      await _userRepo.logout();
      setUserId(null);
      return true;
    } catch (e) {
      setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  // ADD USER
  Future<bool> addUser(String id, UserModel model) async {
    setLoading(true);
    setError(null);

    try {
      await _userRepo.addUser(id, model);
      return true;
    } catch (e) {
      setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }
  // DELETE USER
  Future<bool> deleteUser(String id) async {
    setLoading(true);
    setError(null);

    try {
      await _userRepo.deleteUser(id);
      return true;
    } catch (e) {
      setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }
  // EDIT PROFILE
  Future<bool> editProfile(String id, UserModel model) async {
    setLoading(true);
    setError(null);

    try {
      await _userRepo.editProfile(id, model);
      return true;
    } catch (e) {
      setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }
}
