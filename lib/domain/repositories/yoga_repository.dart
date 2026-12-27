import '../entities/yoga_class.dart';

abstract class YogaRepository {
  // Fetch yoga classes from remote source
  Future<List<YogaClass>> getYogaClasses();

  // Get previously saved yoga classes
  List<YogaClass> getCachedClasses();

  // Clear saved yoga classes
  Future<void> clearCache();
}
