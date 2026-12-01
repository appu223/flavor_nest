class TnDish {
  const TnDish({
    required this.id,
    required this.englishName,
    required this.tamilName,
    required this.region,
    required this.category,
    required this.isVeg,
    required this.spiceLevel, // 1 to 3
    required this.timeMinutes,
    required this.servings,
    required this.ingredientsEnglish,
    required this.ingredientsTamil,
    required this.stepsEnglish,
    required this.stepsTamil,
    required this.photoUrl,
    this.videoUrl,
    this.festivalTag,
  });

  final String id;
  final String englishName;
  final String tamilName;
  final String region;
  final String category;
  final bool isVeg;
  final int spiceLevel;
  final int timeMinutes;
  final int servings;
  final List<String> ingredientsEnglish;
  final List<String> ingredientsTamil;
  final List<String> stepsEnglish;
  final List<String> stepsTamil;
  final String photoUrl;
  final String? videoUrl;
  final String? festivalTag;
}

class FestivalMenu {
  const FestivalMenu({
    required this.id,
    required this.englishTitle,
    required this.tamilTitle,
    required this.descriptionEnglish,
    required this.descriptionTamil,
    required this.monthTag,
    required this.dishes,
    required this.shoppingList,
  });

  final String id;
  final String englishTitle;
  final String tamilTitle;
  final String descriptionEnglish;
  final String descriptionTamil;
  final String monthTag;
  final List<String> dishes;
  final List<String> shoppingList;
}

class PaatiTip {
  const PaatiTip({
    required this.id,
    required this.titleEnglish,
    required this.titleTamil,
    required this.tipTamil,
    required this.tipEnglish,
  });

  final String id;
  final String titleEnglish;
  final String titleTamil;
  final String tipTamil;
  final String tipEnglish;
}
