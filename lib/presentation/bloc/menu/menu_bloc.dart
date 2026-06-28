import 'package:aahar_hotel_partner/core/constants/app_constants.dart';
import 'package:aahar_hotel_partner/data/repositories/menu_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'menu_event.dart';
part 'menu_state.dart';

class MenuBloc extends Bloc<MenuEvent, MenuState> {
  final MenuRepository menuRepository;
  final SharedPreferences prefs;

  MenuBloc({required this.menuRepository, required this.prefs})
    : super(const MenuState.initial()) {
    on<MenuStarted>(_onMenuStarted);
    on<MenuRefreshed>(_onMenuRefreshed);
    on<MenuItemCreated>(_onMenuItemCreated);
    on<MenuItemAvailabilityChanged>(_onMenuItemAvailabilityChanged);
  }

  Future<void> _onMenuStarted(
    MenuStarted event,
    Emitter<MenuState> emit,
  ) async {
    await _loadMenu(emit, showLoading: true);
  }

  Future<void> _onMenuRefreshed(
    MenuRefreshed event,
    Emitter<MenuState> emit,
  ) async {
    await _loadMenu(emit, showLoading: false);
  }

  Future<void> _onMenuItemCreated(
    MenuItemCreated event,
    Emitter<MenuState> emit,
  ) async {
    final hotelId = state.hotelId ?? prefs.getString('hotel_id');
    if (hotelId == null || hotelId.isEmpty) {
      emit(
        state.copyWith(
          errorMessage: 'Login again to add menu items.',
          clearSuccessMessage: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSaving: true,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );

    try {
      var categoryId = event.categoryId;
      if (categoryId == null || categoryId.isEmpty) {
        final category = await menuRepository.createCategory(
          hotelId: hotelId,
          name: event.categoryName?.trim().isNotEmpty == true
              ? event.categoryName!.trim()
              : 'Menu',
          displayOrder: state.categories.length + 1,
        );
        categoryId = category['id']?.toString();
      }

      if (categoryId == null || categoryId.isEmpty) {
        throw Exception('Category could not be created.');
      }

      await menuRepository.createMenuItem(
        hotelId: hotelId,
        categoryId: categoryId,
        name: event.name,
        description: event.description,
        price: event.price,
        isVeg: event.isVeg,
        isAvailable: event.isAvailable,
        preparationTime: event.preparationTime,
        imageUrls: event.imageUrls,
        variants: event.variants,
        addOns: event.addOns,
        stockQuantity: event.stockQuantity,
      );

      await _loadMenu(
        emit,
        showLoading: false,
        successMessage: 'Menu item added. It is now available to customers.',
      );
    } catch (_) {
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: 'Unable to add menu item.',
          clearSuccessMessage: true,
        ),
      );
    }
  }

  Future<void> _onMenuItemAvailabilityChanged(
    MenuItemAvailabilityChanged event,
    Emitter<MenuState> emit,
  ) async {
    try {
      await menuRepository.updateMenuItemAvailability(
        item: event.item,
        isAvailable: event.isAvailable,
      );
      await _loadMenu(emit, showLoading: false);
    } catch (_) {
      emit(
        state.copyWith(
          errorMessage: 'Unable to update item availability.',
          clearSuccessMessage: true,
        ),
      );
    }
  }

  Future<void> _loadMenu(
    Emitter<MenuState> emit, {
    required bool showLoading,
    String? successMessage,
  }) async {
    final hotelId = prefs.getString('hotel_id');
    final token = prefs.getString(AppConstants.tokenKey);

    if (hotelId == null || hotelId.isEmpty || token == null || token.isEmpty) {
      emit(
        state.copyWith(
          isLoading: false,
          isSaving: false,
          hotelId: hotelId,
          errorMessage: 'Login again to load menu items.',
          clearSuccessMessage: true,
        ),
      );
      return;
    }

    if (showLoading) {
      emit(
        state.copyWith(
          isLoading: true,
          clearErrorMessage: true,
          clearSuccessMessage: true,
        ),
      );
    }

    try {
      final results = await Future.wait([
        menuRepository.getMenuItems(hotelId),
        menuRepository.getCategories(hotelId),
      ]);

      emit(
        state.copyWith(
          isLoading: false,
          isSaving: false,
          hotelId: hotelId,
          menuItems: results[0],
          categories: results[1],
          successMessage: successMessage,
          clearErrorMessage: true,
          clearSuccessMessage: successMessage == null,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          isSaving: false,
          errorMessage: 'Unable to load menu items.',
          clearSuccessMessage: true,
        ),
      );
    }
  }
}
