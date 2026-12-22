/// Asset paths, built from ids so no screen spells out a file name.
abstract final class Art {
  static const _r = 'assets/art';
  static String icon(String n) => '$_r/icons/icon_$n.webp';
  static String prop(String n) => '$_r/props/prop_$n.webp';
  static String equipment(String n) => '$_r/equipment/equipment_$n.webp';
  static String furniture(String n) => '$_r/furniture/furniture_$n.webp';
  static String decor(String n) => '$_r/furniture/decor_$n.webp';
  static String character(String id, String pose) => '$_r/characters/character_${id}_$pose.webp';
  static String ui(String n) => '$_r/ui/ui_$n.webp';
  static String illustration(String n) => '$_r/illustrations/illustration_$n.webp';
  static String background(String folder, String n) => '$_r/backgrounds/$folder/background_$n.webp';
  static String floor(String pattern) => background('shared', 'shared_floor_$pattern');
  static const wall = '$_r/backgrounds/shared/background_shared_wall.webp';
}
