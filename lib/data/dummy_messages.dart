import 'package:flutter/material.dart';

import '../models/message_item.dart';

/// 테스트용 가상 문자 데이터 (실제 문자 아님)
/// 여기에는 "분석 전" 상태의 문자만 들어 있어요.
/// 위험도 분석과 스팸함 분류는 MessageRepository가 앱 시작 시 자동으로 합니다.
///
/// 나중에 실제 문자/서버 연동 시 이 파일만 교체하면 됩니다.
///
/// [테스트 유형 안내] 괄호 안은 "분석기가 어떤 등급을 내야 정상인지" 예상값입니다.
/// (예상값은 test/risk_analysis_test.dart 에서 자동으로 검사합니다.)
List<MessageItem> getDummyMessages() {
  final now = DateTime.now();

  return [
    // 1. 일상 대화 (낮음)
    MessageItem(
      id: 1,
      sender: '엄마',
      content: '오늘 저녁에 집에 몇 시쯤 와?',
      receivedAt: now.subtract(const Duration(minutes: 10)),
      unreadCount: 2,
      color: const Color(0xFFFFE5D0),
    ),
    // 2. 일상 대화 (낮음)
    MessageItem(
      id: 2,
      sender: '김민수',
      content: '과제 파일 보내줄게!',
      receivedAt: now.subtract(const Duration(minutes: 50)),
    ),
    // 3. 정상 택배 배송 안내: 공식 도메인 링크 (낮음)
    MessageItem(
      id: 3,
      sender: '택배 배송 안내',
      content:
          '[CJ대한통운] 고객님의 상품이 오늘 배송 출발했습니다. '
          '배송조회: https://www.cjlogistics.com/ko/tool/parcel/tracking',
      receivedAt: now.subtract(const Duration(hours: 2)),
      icon: Icons.local_shipping,
      color: const Color(0xFFE5E7EB),
    ),
    // 4. 정상 은행 거래 알림: 링크 없음 (낮음)
    MessageItem(
      id: 4,
      sender: '국민은행',
      content: '[KB국민은행] 11/09 14:22 입금 50,000원 잔액 1,230,000원',
      receivedAt: now.subtract(const Duration(hours: 3)),
      icon: Icons.account_balance,
      color: const Color(0xFFFFF4CC),
    ),
    // 5. 학교 공지: 학교 도메인 링크 (낮음)
    MessageItem(
      id: 5,
      sender: '학교 공지',
      content:
          '[한빛고등학교] 이번 주 프로젝트 발표 일정 안내입니다. '
          '자세한 내용은 https://www.hanbit.hs.kr/notice 에서 확인하세요.',
      receivedAt: now.subtract(const Duration(hours: 5)),
      icon: Icons.school,
      color: const Color(0xFFEDE9FE),
    ),
    // 6. 정상 인증번호 안내 (낮음)
    MessageItem(
      id: 6,
      sender: 'Naver',
      content: '[네이버] 인증번호 [482913]를 입력해 주세요. 타인에게 알려주지 마세요.',
      receivedAt: now.subtract(const Duration(hours: 6)),
      color: const Color(0xFFD1FAE5),
    ),
    // 7. 정상 주문 안내: 링크 1개만 있는 경우 (낮음, 오탐 확인용)
    MessageItem(
      id: 7,
      sender: '올리브영',
      content:
          '[올리브영] 주문하신 상품이 배송 준비 중입니다. '
          '주문내역: https://www.oliveyoung.co.kr/store/mypage',
      receivedAt: now.subtract(const Duration(hours: 8)),
      icon: Icons.shopping_bag,
      color: const Color(0xFFE0F2FE),
    ),
    // 8. 출처 불명의 링크 (주의)
    MessageItem(
      id: 8,
      sender: '010-3456-7890',
      content:
          '안녕하세요~ 지난번 모임 사진 올려놨어요 한번 보세요 '
          'http://photo-share-view.xyz/a8Kd2',
      receivedAt: now.subtract(const Duration(hours: 9)),
      unreadCount: 1,
    ),
    // 9. 택배사 사칭 스미싱 (높음)
    MessageItem(
      id: 9,
      sender: '010-1234-5678',
      content:
          '[CJ대한통운] 주소지 불명으로 배송이 보류되었습니다. '
          '주소를 다시 확인해 주세요. http://cj-delivery-check.com/x7Rq',
      receivedAt: now.subtract(const Duration(days: 1, hours: 1)),
    ),
    // 10. 금융기관 사칭 + 개인정보 요구 (높음)
    MessageItem(
      id: 10,
      sender: '신한은행 보안센터',
      content:
          '[신한은행] 고객님의 계좌가 보안 위반으로 이용 제한되었습니다. '
          '본인확인을 위해 계좌번호와 비밀번호를 입력해 주세요. '
          'http://shinhan-secure-bank.top/verify',
      receivedAt: now.subtract(const Duration(days: 1, hours: 4)),
    ),
    // 11. 당첨을 미끼로 한 링크 유도 (높음)
    MessageItem(
      id: 11,
      sender: '이벤트센터',
      content:
          '[이벤트] 축하합니다! 100만원 경품에 당첨되셨습니다. '
          '지금 바로 수령: http://me2.do/Fk39dQ',
      receivedAt: now.subtract(const Duration(days: 2)),
    ),
    // 12. 긴급 계정 정지 + 결제 정보 요구 (높음)
    MessageItem(
      id: 12,
      sender: 'Netflix',
      content:
          '[Netflix] 결제 실패로 계정이 정지될 예정입니다. '
          '24시간 이내에 결제 정보를 업데이트하지 않으면 이용이 제한됩니다. '
          'http://netflix-billing-update.xyz/login',
      receivedAt: now.subtract(const Duration(days: 3)),
    ),
  ];
}
