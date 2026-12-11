import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/data/models/category_model.dart';
import 'package:vendor_cartify/features/categories/repositories/category_repository.dart';

class CategoryController extends GetxController {
  CategoryController({
    required this._repository,
    this.autoLoad = true,
  });

  final CategoryRepository _repository;
  final bool autoLoad;

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    if (autoLoad) {
      loadCategories();
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadCategories() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      categories.assignAll(await _repository.fetchApprovedCategories());
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  List<CategoryModel> get filteredTopCategories {
    final q = searchQuery.value.trim().toLowerCase();
    final tops = categories.where((c) => c.isTopLevel).toList();
    if (q.isEmpty) return tops;

    return tops.where((top) {
      if (top.name.toLowerCase().contains(q)) return true;
      return subcategoriesFor(top.id)
          .any((sub) => sub.name.toLowerCase().contains(q));
    }).toList();
  }

  List<CategoryModel> subcategoriesFor(String parentId) =>
      categories.where((c) => c.parentId == parentId).toList();
}
