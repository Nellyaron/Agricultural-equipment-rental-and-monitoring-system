import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../models/equipment_model.dart';
import '../services/equipment_service.dart';

class EquipmentProvider with ChangeNotifier {
  final EquipmentService _equipmentService = EquipmentService();
  List<Equipment> _equipment = [];
  bool _isLoading = false;

  List<Equipment> get equipment => _equipment;
  bool get isLoading => _isLoading;

  Future<void> loadEquipment({
    String? type,
    String? location,
    double? minPrice,
    double? maxPrice,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _equipment = await _equipmentService.getAllEquipment(
        type: type,
        location: location,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMyEquipment() async {
    _isLoading = true;
    notifyListeners();

    try {
      _equipment = await _equipmentService.getMyEquipment();
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addEquipment({
    required String name,
    required String type,
    required String description,
    required double pricePerAcre,
    String? imageUrl,
    Uint8List? imageBytes,
    required String location,
  }) async {
    try {
      var newEquipment = await _equipmentService.addEquipment(
        name: name,
        type: type,
        description: description,
        pricePerAcre: pricePerAcre,
        imageUrl: imageUrl,
        location: location,
      );

      if (imageBytes != null && newEquipment.id != null) {
        final uploadedImageUrl = await _equipmentService.uploadEquipmentImage(
          newEquipment.id!,
          imageBytes,
        );
        newEquipment = newEquipment.copyWith(imageUrl: uploadedImageUrl);
      }

      _equipment.add(newEquipment);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateEquipment(int id, {
    required String name,
    required String type,
    required String description,
    required double pricePerAcre,
    String? imageUrl,
    required String location,
    required bool isAvailable,
  }) async {
    try {
      final updatedEquipment = await _equipmentService.updateEquipment(id,
        name: name,
        type: type,
        description: description,
        pricePerAcre: pricePerAcre,
        imageUrl: imageUrl,
        location: location,
        isAvailable: isAvailable,
      );
      final index = _equipment.indexWhere((e) => e.id == id);
      if (index != -1) {
        _equipment[index] = updatedEquipment;
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteEquipment(int id) async {
    try {
      await _equipmentService.deleteEquipment(id);
      _equipment.removeWhere((e) => e.id == id);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}