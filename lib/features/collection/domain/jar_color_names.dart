/// 도감 12색 hex → 한글 이름 매핑 (디자인 시스템 12색 기준)
const Map<String, String> jarColorNames = {
  '#FFA8A0': '빨강',
  '#FFC48A': '주황',
  '#FFE680': '노랑',
  '#CEDA9D': '연두',
  '#9FE3B4': '초록',
  '#9EDCF2': '하늘',
  '#A9B9FF': '파랑',
  '#B8A1E3': '남색',
  '#DCC2FA': '보라',
  '#FFB4D5': '분홍',
  '#8E8E96': '회색1',
  '#E4E4E7': '회색2',
};

/// hex(대소문자·# 유무 무관)로 도감 색 이름을 찾는다. 도감 12색이 아니면 null.
String? jarColorNameFromHex(String hex) {
  final normalized = '#${hex.replaceFirst('#', '').toUpperCase()}';
  return jarColorNames[normalized];
}
