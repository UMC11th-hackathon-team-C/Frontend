/// GET 색 상세 응답 목데이터 (스웨거 응답 형태 그대로)
const Map<String, dynamic> colorDetailMock = {
  'isSuccess': true,
  'code': 'COMMON200',
  'message': '요청에 성공했습니다.',
  'result': {
    'userColorId': 6,
    'colorId': 7,
    'colorName': '라벤더 퍼플',
    'hexCode': '#B8A1E3',
    'acquireType': 'VERIFIED',
    'acquiredDate': '2026-12-15',
    'verifyCount': 3,
    'representativePhotoUrl': 'https://muldeum-bucket.s3.ap-southeast-2.amazonaws.com/missions/1/99.jpg',
    'parentColor1': {'colorId': 1, 'name': '레드', 'hexCode': '#FFA8A0'},
    'parentColor2': {'colorId': 6, 'name': '블루', 'hexCode': '#A9B9FF'},
  },
};
