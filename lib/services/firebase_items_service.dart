import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import '../models/item_model.dart';

class FirebaseItemsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Add item
  Future<void> addItem(Item item, File? imageFile) async {
    try {
      String? imageUrl;

      if (imageFile != null) {
        final ref = _storage.ref().child('items/${item.id}.jpg');
        await ref.putFile(imageFile);
        imageUrl = await ref.getDownloadURL();
      }

      await _firestore.collection('items').doc(item.id).set({
        'id': item.id,
        'name': item.name,
        'description': item.description,
        'category': item.category,
        'condition': item.condition,
        'wantedItem': item.wantedItem,
        'ownerName': item.ownerName,
        'ownerPhone': item.ownerPhone,
        'ownerCampus': item.ownerCampus,
        'ownerId': _auth.currentUser?.uid,
        'imageUrl': imageUrl,
        'status': item.status,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding item: $e');
      throw Exception('Failed to add item');
    }
  }

  // Get ALL items (real-time stream) - no campus filter
  Stream<List<Item>> getAllItems() {
    return _firestore
        .collection('items')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return Item(
              id: data['id'],
              name: data['name'],
              description: data['description'],
              category: data['category'],
              condition: data['condition'],
              wantedItem: data['wantedItem'],
              ownerName: data['ownerName'],
              ownerPhone: data['ownerPhone'],
              ownerCampus: data['ownerCampus'],
              imagePath: data['imageUrl'],
              status: data['status'] ?? 'Available',
              createdAt:
                  (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            );
          }).toList();
        });
  }

  // Get items by campus (real-time stream)
  Stream<List<Item>> getItemsByCampus(String campus) {
    return _firestore
        .collection('items')
        .where('ownerCampus', isEqualTo: campus)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return Item(
              id: data['id'],
              name: data['name'],
              description: data['description'],
              category: data['category'],
              condition: data['condition'],
              wantedItem: data['wantedItem'],
              ownerName: data['ownerName'],
              ownerPhone: data['ownerPhone'],
              ownerCampus: data['ownerCampus'],
              imagePath: data['imageUrl'],
              status: data['status'] ?? 'Available',
              createdAt:
                  (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            );
          }).toList();
        });
  }

  // Get user's items (real-time stream)
  Stream<List<Item>> getUserItems(String userId) {
    return _firestore
        .collection('items')
        .where('ownerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return Item(
              id: data['id'],
              name: data['name'],
              description: data['description'],
              category: data['category'],
              condition: data['condition'],
              wantedItem: data['wantedItem'],
              ownerName: data['ownerName'],
              ownerPhone: data['ownerPhone'],
              ownerCampus: data['ownerCampus'],
              imagePath: data['imageUrl'],
              status: data['status'] ?? 'Available',
              createdAt:
                  (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            );
          }).toList();
        });
  }

  // Update item status
  Future<void> updateItemStatus(String itemId, String status) async {
    try {
      await _firestore.collection('items').doc(itemId).update({
        'status': status,
      });
    } catch (e) {
      print('Error updating item status: $e');
      throw Exception('Failed to update item status');
    }
  }

  // Delete item
  Future<void> deleteItem(String itemId, String? imageUrl) async {
    try {
      if (imageUrl != null && imageUrl.isNotEmpty) {
        try {
          final ref = _storage.refFromURL(imageUrl);
          await ref.delete();
        } catch (e) {
          print('Error deleting image: $e');
        }
      }

      await _firestore.collection('items').doc(itemId).delete();
    } catch (e) {
      print('Error deleting item: $e');
      throw Exception('Failed to delete item');
    }
  }
}
