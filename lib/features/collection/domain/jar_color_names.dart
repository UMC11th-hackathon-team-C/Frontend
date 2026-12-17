/// 도감 12색 hex → 한글 이름 매핑 (AppColors primitives 기준)
const Map<String, String> jarColorNames = {
  '#FFA8A0': '레드',
  '#FFC48A': '살구',
  '#FFE680': '레몬',
  '#9FE3B4': '민트',
  '#9EDCF2': '하늘',
  '#A9B9FF': '블루',
  '#B8A1E3': '라벤더 퍼플',
  '#FFB4D5': '핑크',
  '#8E8E96': '먹색',
  '#FFB299': '코랄',
  '#CEDA9D': '올리브',
  '#DCC2FA': '라일락',
};

/// hex(대소문자·# 유무 무관)로 도감 색 이름을 찾는다. 도감 12색이 아니면 null.
String? jarColorNameFromHex(String hex) {
  final normalized = '#${hex.replaceFirst('#', '').toUpperCase()}';
  return jarColorNames[normalized];
}
