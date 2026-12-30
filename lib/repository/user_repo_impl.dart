
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:project_demo/model/user_model.dart';
import 'package:project_demo/repository/user_repo.dart';

class UserRepoImpl implements UserRepo {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  UserRepoImpl({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? db,
  })  : auth = firebaseAuth ?? FirebaseAuth.instance,
        firestore = db ?? FirebaseFirestore.instance;

  @override
  Future<void> addUser(String id, UserModel model) async {
    await firestore.collection("user").doc(id).set(model.toMap());
  }

  @override
  Future<void> deleteUser(String id) async {
    await firestore.collection("user").doc(id).delete();
  }

  @override
  Future<void> editProfile(String id, UserModel model) async {
    await firestore.collection("user").doc(id).update(model.toMap());
  }

  @override
  Future<void> forgetPassword(String email) async {
    await auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<List<UserModel>> getAllUser() async {
    final data = await firestore.collection("user").get();

    List<UserModel> allUsers = [];

    for (int i = 0; i < data.docs.length; i++) {
      allUsers.add(
        UserModel.fromMap(data.docs[i].data()),
      );
    }

    return allUsers;
  }

  @override
  Future<UserModel> getUserById(String id) async {
    final response = await firestore.collection("user").doc(id).get();

    if (!response.exists || response.data() == null) {
      throw Exception("User not found");
    }

    return UserModel.fromMap(response.data()!);
  }

  @override
  Future<String?> login(String email, String password) async {
    final credential = await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    return credential.user?.uid;
  }

  @override
  Future<void> logout() async {
    await auth.signOut();
  }

  @override
  Future<String?> register(String email, String password) async {
    final credential = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    return credential.user?.uid;
  }
}
