/// GET 월별 컬렉션 캘린더 응답 목데이터 (스웨거 응답 형태 그대로, 한 달 = 응답 하나)
///
/// 2026년 10월 ~ 12월. 12월은 오늘(12/20) 기준으로
/// 놓친 날(7·8·17일), 조합 색(12·15일), 내일 예약(21일)이 섞여 있다.
final List<Map<String, dynamic>> collectionCalendarMocks = [
  _response(2026, 10, [
    _day(1, 3, _sky),
    _day(2, 4, _lemon),
    _day(3, 5, _mint, verified: false),
    _day(5, 6, _apricot),
    _day(6, 7, _pink),
    _day(8, 8, _blue),
    _day(9, 9, _red, photo: false),
    _day(12, 10, _olive),
    _day(13, 11, _lavender, verified: false),
    _day(15, 12, _lilac, mixed: true),
    _day(17, 13, _sky),
    _day(20, 14, _ink),
    _day(21, 15, _lemon),
    _day(24, 16, _mint),
    _day(25, 17, _pink, verified: false),
    _day(28, 18, _red),
    _day(30, 19, _apricot, photo: false),
    _day(31, 20, _blue, mixed: true),
  ]),
  _response(2026, 11, [
    _day(1, 40, _red),
    _day(2, 41, _apricot),
    _day(3, 42, _lemon),
    _day(4, 43, _olive, verified: false),
    _day(5, 44, _mint),
    _day(6, 45, _sky),
    _day(7, 46, _blue, mixed: true),
    _day(9, 47, _lavender),
    _day(10, 48, _lilac),
    _day(11, 49, _pink, verified: false),
    _day(12, 50, _ink, photo: false),
    _day(14, 51, _red),
    _day(16, 52, _lemon),
    _day(18, 53, _mint),
    _day(19, 54, _sky, verified: false),
    _day(20, 55, _apricot),
    _day(22, 56, _pink, mixed: true),
    _day(23, 57, _olive),
    _day(25, 58, _blue),
    _day(26, 59, _lavender, photo: false),
    _day(28, 60, _lilac),
    _day(29, 61, _red, verified: false),
    _day(30, 62, _lemon),
  ]),
  _response(2026, 12, [
    _day(1, 85, _red),
    _day(2, 86, _apricot),
    _day(3, 87, _sky),
    _day(4, 88, _lavender),
    _day(5, 89, _pink),
    _day(6, 90, _mint),
    _day(7, 91, _lemon, verified: false),
    _day(8, 92, _olive, verified: false),
    _day(9, 93, _sky),
    _day(10, 94, _lemon),
    _day(11, 95, _red),
    _day(12, 96, _red, mixed: true),
    _day(13, 97, _lemon),
    _day(14, 98, _olive),
    _day(15, 99, ('남색', '#B8A1E3'), mixed: true, photo: false),
    _day(16, 100, _blue),
    _day(17, 101, _ink, verified: false),
    _day(18, 102, _mint),
    _day(19, 103, _pink),
    _day(21, 105, _mint, verified: false),
  ]),
];

const _red = ('빨강', '#FFA8A0');
const _apricot = ('살구', '#FFC48A');
const _lemon = ('레몬', '#FFE680');
const _olive = ('올리브', '#CEDA9D');
const _mint = ('민트', '#9FE3B4');
const _sky = ('하늘', '#9EDCF2');
const _blue = ('블루', '#A9B9FF');
const _lavender = ('라벤더 퍼플', '#B8A1E3');
const _lilac = ('라일락', '#DCC2FA');
const _pink = ('핑크', '#FFB4D5');
const _ink = ('먹색', '#8E8E96');

Map<String, dynamic> _response(
  int year,
  int month,
  List<Map<String, dynamic> Function(int, int)> days,
) => {
  'isSuccess': true,
  'code': 'COMMON200',
  'message': '요청에 성공했습니다.',
  'result': {
    'year': year,
    'month': month,
    'days': [for (final day in days) day(year, month)],
  },
};

/// 하루치 기록. 인증 안 한 날은 사진도 없음
Map<String, dynamic> Function(int, int) _day(
  int day,
  int missionId,
  (String, String) color, {
  bool verified = true,
  bool mixed = false,
  bool photo = true,
}) =>
    (year, month) => {
      'missionId': missionId,
      'date':
          '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}',
      'colorName': color.$1,
      'hexCode': color.$2,
      'hasPhoto': verified && photo,
      'isToday': false,
      'isVerified': verified,
      'sourceType': mixed ? 'MIXED' : 'RANDOM',
    };
