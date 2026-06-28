part of 'menu_bloc.dart';

class MenuState extends Equatable {
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final String? successMessage;
  final String? hotelId;
  final List<Map<String, dynamic>> menuItems;
  final List<Map<String, dynamic>> categories;

  const MenuState({
    required this.isLoading,
    required this.isSaving,
    required this.errorMessage,
    required this.successMessage,
    required this.hotelId,
    required this.menuItems,
    required this.categories,
  });

  const MenuState.initial()
    : isLoading = true,
      isSaving = false,
      errorMessage = null,
      successMessage = null,
      hotelId = null,
      menuItems = const [],
      categories = const [];

  MenuState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? successMessage,
    bool clearSuccessMessage = false,
    String? hotelId,
    List<Map<String, dynamic>>? menuItems,
    List<Map<String, dynamic>>? categories,
  }) {
    return MenuState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      successMessage: clearSuccessMessage
          ? null
          : successMessage ?? this.successMessage,
      hotelId: hotelId ?? this.hotelId,
      menuItems: menuItems ?? this.menuItems,
      categories: categories ?? this.categories,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSaving,
    errorMessage,
    successMessage,
    hotelId,
    menuItems,
    categories,
  ];
}
