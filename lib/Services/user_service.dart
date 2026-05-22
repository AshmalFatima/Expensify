import 'package:firebase_database/firebase_database.dart';
import '../models/user.dart';

class UserService {

  static final DatabaseReference db =
  FirebaseDatabase.instance.ref("users");

  static Future<AppUser?> getUser(String uid) async {

    final snapshot =
    await db.child(uid).get();

    if (snapshot.exists) {

      final data =
      snapshot.value as Map;

      return AppUser(

        uid: uid,

        name: data["name"],

        email: data["email"],

        contact: data["contact"],

      );
    }

    return null;
  }
}