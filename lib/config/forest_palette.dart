import 'package:material_ui/material_ui.dart';

/// Colours used by the hand-drawn forest scenery on the journey map.
///
/// Kept separate from [AppColors] because these are illustration colours,
/// not UI semantics.
class ForestPalette {
  ForestPalette._();

  // Trunks & logs
  static const trunkDark = Color(0xFF725640);
  static const trunkLight = Color(0xFF95744F);
  static const trunkMid = Color(0xFF7A5C3E);
  static const trunkShadow = Color(0xFF5E4630);
  static const trunk = Color(0xFF6E5236);
  static const log = Color(0xFF8B6A4A);
  static const logLight = Color(0xFF9C7B52);
  static const logEnd = Color(0xFFD8B992);

  // Canopy
  static const canopyDeepest = Color(0xFF2F5B2A);
  static const canopyDeep = Color(0xFF365E30);
  static const canopyDark = Color(0xFF3D6B36);
  static const canopyMidDark = Color(0xFF3F7238);
  static const canopyMid = Color(0xFF4B7F42);
  static const canopyMidLight = Color(0xFF54924A);
  static const canopyLight = Color(0xFF5C9650);
  static const canopyBright = Color(0xFF6FA85C);
  static const canopyGlow = Color(0xFF80B86A);
  static const canopyHighlight = Color(0xFF9BCB82);
  static const canopyShine = Color(0xFF8FCB78);
  static const canopyShadow = Color(0xFF24401F);
  static const foliageShadow = Color(0xFF2B3A1E);

  // Trail
  static const trailLight = Color(0xFFE8D5AE);
  static const trailEdge = Color(0xFFDCC49A);
  static const trailMid = Color(0xFFC9AF7C);
  static const trailShadow = Color(0xFFAFA089);
  static const rut = Color(0xFF9C8459);
  static const dashedPath = Color(0xFFE0E0E0);

  // Stones
  static const stone = Color(0xFF9C9284);
  static const stoneLight = Color(0xFFA8A296);
  static const stoneDark = Color(0xFF8A8175);
  static const stoneHighlight = Color(0xFFB0AA9C);
  static const stoneShadow = Color(0xFF5F594E);

  // Mushrooms
  static const mushroomCapRed = Color(0xFFC1453B);
  static const mushroomCapBrown = Color(0xFFB56A3C);
  static const mushroomCapTan = Color(0xFFDDCBA6);
  static const mushroomStem = Color(0xFFEFE6D2);

  // Leaf litter
  static const leafGold = Color(0xFFB5883D);
  static const leafOrange = Color(0xFFD99A3E);
  static const leafRust = Color(0xFFC96A3D);
  static const leafGreen = Color(0xFF8FAE5C);

  // Bushes, grass & moss
  static const bush = Color(0xFF7BB566);
  static const bushDark = Color(0xFF669C55);
  static const moss = Color(0xFF5C8A4A);
  static const grass = canopyBright;

  // Sky
  static const skyTop = Color(0xFFEBF7E4);
  static const skyBottom = Color(0xFFD5EEC2);

  // Creatures
  static const bird = Color(0xFF5B6B7A);
  static const butterflyPrimary = Color(0xFFFF9F00);
  static const butterflySecondary = Color(0xFFCC3300);
  static const insect = Color(0xFF1A1A1A);
  static const insectBody = Color(0xFF242424);
  static const insectLeg = Color(0xFF1F1F1F);
}
