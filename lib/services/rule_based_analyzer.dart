import '../models/risk_analysis.dart';

/// 각 위험 요소가 더해지는 점수(가중치)입니다.
/// 점수를 조정하고 싶으면 이 숫자들만 바꾸면 됩니다.
class RiskWeights {
  // ① 링크
  static const int hasUrl = 10; // 링크가 있다 (이것만으로는 낮은 점수)
  static const int untrustedUrl = 10; // 출처가 확인되지 않은 주소
  static const int shortUrl = 25; // 단축 URL (목적지를 숨김)
  static const int oddUrlForm = 15; // IP 주소, 의심스러운 끝자리(.xyz 등)
  static const int clickCue = 5; // "클릭/접속/확인하세요" 같은 유도 문구
  static const int lookalikeDomain = 15; // 정상 도메인과 비슷한 가짜 주소

  // ④ 기관 사칭
  static const int brandLinkMismatch = 25; // 기관 이름을 쓰지만 링크는 공식 주소가 아님
  static const int brandClaimWithRequest = 15; // 기관을 내세워 정보/금전 요구
  static const int personalNumberBrand = 15; // 일반 휴대폰 번호로 기관 사칭

  // ② 개인정보
  static const int personalInfoRequest = 40; // 주민번호/계좌/비밀번호 등 입력 요구
  static const int authCodeRequest = 25; // 인증번호를 알려 달라는 요구

  // ③ 금전
  static const int moneyRequest = 25; // 송금/수수료 결제 요구
  static const int refundLure = 15; // 환급·지원금을 미끼로 함
  static const int loanLure = 15; // 대출 권유

  // ⑤ 긴급성
  static const int urgencyOne = 10; // 압박 표현 1개
  static const int urgencyMany = 20; // 압박 표현 2개 이상

  // ⑥ 보상
  static const int rewardLure = 20; // 당첨/경품 등
  static const int rewardWithLink = 10; // 보상 + 링크 클릭 유도

  // 복합 신호 (서로 다른 종류의 위험이 동시에 나타날 때)
  static const int combo3 = 10; // 3종류
  static const int combo4 = 20; // 4종류 이상
}

/// 사칭 대상(기관/서비스) 정보
class _Brand {
  final String name;
  final List<String> keywords; // 문자에서 찾을 이름 (소문자)
  final List<String> officialDomains; // 공식 도메인
  final List<String> hostTokens; // 가짜 주소에 자주 들어가는 이름 조각

  const _Brand(this.name, this.keywords, this.officialDomains, this.hostTokens);
}

/// 규칙 기반 분석기: 문자 내용을 보고 0~100점의 위험도를 계산합니다.
/// 단어가 하나 있다고 바로 스팸 처리하지 않고, "문맥(조합)"을 같이 봅니다.
/// 예) 공식 주소 링크 1개 → 낮음 / 링크 + 개인정보 요구 → 높음
class RuleBasedAnalyzer {
  const RuleBasedAnalyzer();

  // ---------- 규칙 데이터 ----------

  static const List<_Brand> _brands = [
    _Brand('CJ대한통운', ['cj대한통운', '대한통운', 'cj택배'], ['cjlogistics.com'], ['cj']),
    _Brand('한진택배', ['한진택배', '한진'], ['hanjin.com', 'hanjin.co.kr'], ['hanjin']),
    _Brand('롯데택배', ['롯데택배', '롯데글로벌로지스'], ['lotteglogis.com'], ['lotte']),
    _Brand('우체국', ['우체국'], ['epost.go.kr', 'koreapost.go.kr'], [
      'epost',
      'koreapost',
    ]),
    _Brand('쿠팡', ['쿠팡'], ['coupang.com', 'coupa.ng'], ['coupang']),
    _Brand('KB국민', ['국민은행', 'kb국민', 'kb카드'], ['kbstar.com', 'kbcard.com'], [
      'kb',
      'kbstar',
    ]),
    _Brand('신한', ['신한은행', '신한카드', '신한'], ['shinhan.com', 'shinhancard.com'], [
      'shinhan',
    ]),
    _Brand('우리', ['우리은행', '우리카드'], ['wooribank.com', 'wooricard.com'], [
      'woori',
    ]),
    _Brand(
      '하나',
      ['하나은행', '하나카드'],
      ['hanabank.com', 'hanacard.co.kr', 'kebhana.com'],
      ['hana'],
    ),
    _Brand('농협', ['농협', 'nh농협', 'nh은행'], ['nonghyup.com', 'nhbank.com'], [
      'nonghyup',
      'nhbank',
    ]),
    _Brand(
      '카카오',
      ['카카오뱅크', '카카오페이', '카카오톡', '카카오'],
      ['kakao.com', 'kakaobank.com', 'kakaopay.com'],
      ['kakao'],
    ),
    _Brand('토스', ['토스'], ['toss.im', 'tosspayments.com'], ['toss']),
    _Brand('금융감독원', ['금융감독원', '금감원'], ['fss.or.kr'], ['fss']),
    _Brand(
      '공공기관',
      [
        '검찰',
        '경찰',
        '법원',
        '국세청',
        '건강보험',
        '국민연금',
        '질병관리청',
        '행정안전부',
        '정부24',
        '과태료',
        '범칙금',
        '민원',
      ],
      ['go.kr', 'nhis.or.kr', 'nps.or.kr'],
      ['police', 'nts', 'nhis', 'gov'],
    ),
    _Brand('네이버', ['네이버'], ['naver.com', 'naver.me'], ['naver']),
    _Brand('넷플릭스', ['넷플릭스', 'netflix'], ['netflix.com'], ['netflix']),
    _Brand('애플', ['애플', 'apple', 'icloud'], ['apple.com', 'icloud.com'], [
      'apple',
      'icloud',
    ]),
    _Brand('구글', ['구글', 'google'], ['google.com', 'google.co.kr'], ['google']),
    _Brand('삼성', ['삼성페이', '삼성카드', '삼성'], ['samsung.com', 'samsungcard.com'], [
      'samsung',
    ]),
  ];

  /// 학교·공공기관 등 주소 끝자리만 봐도 믿을 수 있는 경우
  static const List<String> _trustedSuffixes = [
    'go.kr',
    'ac.kr',
    'hs.kr',
    'ms.kr',
    'es.kr',
    'edu',
  ];

  /// 단축 URL 서비스
  static const Set<String> _shortHosts = {
    'bit.ly',
    'me2.do',
    'url.kr',
    'vo.la',
    't.ly',
    'tinyurl.com',
    'goo.gl',
    'han.gl',
    'zrr.kr',
    'is.gd',
    'cutt.ly',
    'rb.gy',
    'buly.kr',
  };

  /// 스팸에 자주 쓰이는 주소 끝자리
  static const List<String> _oddTlds = [
    '.xyz',
    '.top',
    '.click',
    '.site',
    '.icu',
    '.buzz',
    '.vip',
    '.work',
    '.link',
    '.cc',
    '.club',
    '.online',
  ];

  /// ② 개인·금융정보 단어
  static const List<String> _sensitiveWords = [
    '주민등록번호',
    '주민번호',
    '주민등록',
    '계좌번호',
    '비밀번호',
    '비번',
    '카드번호',
    'cvc',
    'cvv',
    '보안카드',
    'otp',
    '결제 정보',
    '결제정보',
    '카드 정보',
    '카드정보',
    '신분증',
  ];

  /// "입력하세요/알려주세요" 같은 요구 표현
  static final RegExp _askCue = RegExp(r'(입력|알려|보내|전송|제출|기재|회신|확인|인증|업데이트|갱신)');

  /// "~를 알려주지 마세요" 같은 경고 문구 (정상 안내에서 자주 쓰임)
  static const List<String> _protectPhrases = [
    '알려주지',
    '알려 주지',
    '공유하지',
    '타인에게',
    '누구에게도',
    '절대',
    '노출',
    '유출',
    '요구하지',
  ];

  /// ⑤ 긴급성·압박 표현
  static const List<String> _urgencyPhrases = [
    '계정 정지',
    '계정이 정지',
    '이용 정지',
    '계좌 정지',
    '카드 정지',
    '거래 정지',
    '정지될',
    '정지 예정',
    '사용 제한',
    '이용 제한',
    '접근 제한',
    '계정 제한',
    '계정 차단',
    '계좌 차단',
    '카드 차단',
    '이용 차단',
    '접속 차단',
    '동결',
    '압류',
    '법적 조치',
    '고소',
    '불이익',
    '지금 바로',
    '즉시',
    '긴급',
    '급하게',
    '반송 처리',
    '폐기 처리',
    '배송 보류',
    '배송이 보류',
    '배송 불가',
    '주소 불명',
    '주소지 불명',
    '미확인 시',
    '미납 시',
    '결제 실패',
    '결제가 실패',
    '해지될',
  ];
  static final RegExp _timeLimit = RegExp(r'\d+\s?(시간|분)\s?(이내|안에|내)');

  /// ⑥ 보상·유혹 표현
  static final RegExp _rewardWords = RegExp(
    r'(당첨|경품|상금|무료 혜택|무료혜택|무료 지급|이벤트 보상|수익 보장|고수익|로또)',
  );

  /// ③ 금전 관련
  static final RegExp _transferRequest = RegExp(
    r'(송금|입금|이체|납입)\s?(해|하시|하여|하세요|바랍|부탁|요청|요구)',
  );
  static final RegExp _feeRequest = RegExp(
    r'(수수료|관세|통관|배송비|보증금|선납|추가 요금|추가요금|미납)[\s\S]{0,12}(결제|납부|입금|송금|지불)',
  );
  static final RegExp _refundWords = RegExp(r'(환급|환불|지원금|보상금|정산금)');
  static final RegExp _loanWords = RegExp(r'(대출|저금리|무담보)');

  /// 링크 클릭을 유도하는 표현
  static final RegExp _clickCue = RegExp(
    r'(클릭|접속|바로가기|링크|확인하세요|확인해 ?주세요|확인 바랍니다|수령|신청|입력|터치|누르|보세요)',
  );

  /// 인증번호 관련
  static final RegExp _otpWithDigits = RegExp(r'인증번호\D{0,8}\d{4,8}');
  static final RegExp _authCodeRequest = RegExp(
    r'인증번호[\s\S]{0,10}(알려|전달|말씀|보내|회신|입력|제출)',
  );

  /// URL 찾기 (http/https, www, 주요 단축 URL)
  static final RegExp _urlPattern = RegExp(
    r'(?:https?://|www\.)[^\s]+|\b(?:bit\.ly|me2\.do|url\.kr|vo\.la|t\.ly|tinyurl\.com|goo\.gl|han\.gl|zrr\.kr|is\.gd|cutt\.ly|rb\.gy|buly\.kr)/[^\s]*',
    caseSensitive: false,
  );

  // ---------- 분석 ----------

  RiskAnalysis analyze({required String sender, required String content}) {
    final text = content.toLowerCase();
    final factors = <RiskFactor>[];
    final safeSignals = <String>[];

    void add(RiskCategory category, String title, String detail, int points) {
      factors.add(
        RiskFactor(
          category: category,
          title: title,
          detail: detail,
          points: points,
        ),
      );
    }

    // ----- ① 링크 분석 -----
    final urls = _urlPattern
        .allMatches(content)
        .map((m) => m.group(0)!)
        .toList();
    final hosts = urls.map(_extractHost).whereType<String>().toList();
    final hasUrl = urls.isNotEmpty;

    final untrustedHosts = hosts.where((h) => !_isTrustedHost(h)).toList();
    final shortHosts = hosts.where(_shortHosts.contains).toList();
    final oddHosts = hosts.where(_hasOddForm).toList();

    if (hasUrl) {
      add(RiskCategory.url, '링크 포함', '문자에 인터넷 주소가 들어 있어요.', RiskWeights.hasUrl);
    }
    if (untrustedHosts.isNotEmpty) {
      add(
        RiskCategory.url,
        '출처가 확인되지 않은 주소',
        '확인되지 않은 주소: ${untrustedHosts.join(', ')}',
        RiskWeights.untrustedUrl,
      );
    }
    if (shortHosts.isNotEmpty) {
      add(
        RiskCategory.url,
        '단축 주소(URL) 사용',
        '실제 목적지를 알 수 없는 단축 주소예요: ${shortHosts.join(', ')}',
        RiskWeights.shortUrl,
      );
    }
    if (oddHosts.isNotEmpty) {
      add(
        RiskCategory.url,
        '의심스러운 주소 형태',
        'IP 주소이거나 스팸에 자주 쓰이는 주소 끝자리예요: ${oddHosts.join(', ')}',
        RiskWeights.oddUrlForm,
      );
    }
    if (untrustedHosts.isNotEmpty && _clickCue.hasMatch(text)) {
      add(
        RiskCategory.url,
        '링크 접속을 유도하는 문구',
        '링크를 눌러 확인/입력하도록 유도하고 있어요.',
        RiskWeights.clickCue,
      );
    }

    // ----- ④ 기관 사칭 (이름과 링크가 맞는지) -----
    final mentioned = _brands
        .where((b) => b.keywords.any(text.contains))
        .toList();
    final mentionedNames = mentioned.map((b) => b.name).join(', ');
    var brandMismatch = false;

    if (mentioned.isNotEmpty && hosts.isNotEmpty) {
      final notOfficial = hosts
          .where((h) => !mentioned.any((b) => _isOfficial(h, b)))
          .toList();
      if (notOfficial.isEmpty) {
        safeSignals.add('$mentionedNames 공식 주소로 연결되는 링크예요.');
      } else {
        brandMismatch = true;
        add(
          RiskCategory.impersonation,
          '기관·서비스 사칭 의심',
          '"$mentionedNames" 이름을 쓰지만 링크는 공식 주소가 아니에요: ${notOfficial.join(', ')}',
          RiskWeights.brandLinkMismatch,
        );
      }
    }

    // 공식 주소가 아닌데 기관 이름이 들어간 비슷한 주소 찾기
    String? lookalike;
    for (final host in hosts) {
      if (_isOfficialForAnyBrand(host)) continue;
      for (final brand in _brands) {
        if (brand.hostTokens.any((t) => _hostHasToken(host, t))) {
          lookalike = '$host (${brand.name} 공식 주소와 비슷)';
          break;
        }
      }
      if (lookalike != null) break;
    }
    if (lookalike != null) {
      add(
        RiskCategory.url,
        '정상 주소를 흉내 낸 유사 도메인 의심',
        lookalike,
        RiskWeights.lookalikeDomain,
      );
    }

    // 일반 휴대폰 번호로 기관을 사칭
    final senderDigits = sender.replaceAll(RegExp(r'[^0-9]'), '');
    final senderIsPersonalNumber =
        RegExp(r'^[0-9+\-\s]+$').hasMatch(sender.trim()) &&
        RegExp(r'^01[016789]\d{7,8}$').hasMatch(senderDigits);
    final personalNumberBrand =
        senderIsPersonalNumber && mentioned.isNotEmpty && hasUrl;
    if (personalNumberBrand) {
      add(
        RiskCategory.impersonation,
        '일반 휴대폰 번호로 기관 사칭 의심',
        '기관·서비스 이름을 쓰지만 보낸 번호($sender)는 개인 휴대폰 번호예요.',
        RiskWeights.personalNumberBrand,
      );
    }

    // ----- ② 개인정보 요구 -----
    final hasProtectPhrase = _protectPhrases.any(text.contains);
    final foundSensitive = _sensitiveWords.where(text.contains).toList();
    final personalInfoRequested =
        foundSensitive.isNotEmpty &&
        _askCue.hasMatch(text) &&
        !hasProtectPhrase;
    if (personalInfoRequested) {
      add(
        RiskCategory.personalInfo,
        '개인·금융정보 입력 요구',
        '다음 정보를 입력/제공하도록 요구해요: ${foundSensitive.join(', ')}',
        RiskWeights.personalInfoRequest,
      );
    }

    final authMentioned = text.contains('인증번호');
    var authRequested = false;
    if (authMentioned && _otpWithDigits.hasMatch(text)) {
      safeSignals.add(
        hasProtectPhrase
            ? '인증번호를 알려주는 안내 문자이고, 타인에게 알리지 말라는 문구가 있어요.'
            : '인증번호가 함께 도착한 일반 인증 안내로 보여요.',
      );
    } else if (authMentioned &&
        _authCodeRequest.hasMatch(text) &&
        !hasProtectPhrase) {
      authRequested = true;
      add(
        RiskCategory.personalInfo,
        '인증번호 요구',
        '인증번호를 알려 달라/입력하라고 요구해요.',
        RiskWeights.authCodeRequest,
      );
    }

    // ----- ③ 금전 유도 -----
    final moneyRequested =
        _transferRequest.hasMatch(text) || _feeRequest.hasMatch(text);
    if (moneyRequested) {
      add(
        RiskCategory.money,
        '송금·수수료 결제 요구',
        '송금, 입금, 수수료 또는 추가 결제를 요구하는 표현이 있어요.',
        RiskWeights.moneyRequest,
      );
    }
    final refundLure =
        _refundWords.hasMatch(text) && (hasUrl || personalInfoRequested);
    if (refundLure) {
      add(
        RiskCategory.money,
        '환급·지원금을 미끼로 한 유도',
        '환급/지원금을 내세우면서 링크나 정보 입력을 유도해요.',
        RiskWeights.refundLure,
      );
    }
    if (_loanWords.hasMatch(text)) {
      add(RiskCategory.money, '대출 권유', '대출 관련 문구가 있어요.', RiskWeights.loanLure);
    }

    // 기관을 내세워 정보/금전을 요구 (링크 불일치로 이미 잡힌 경우는 제외)
    final brandClaimWithRequest =
        mentioned.isNotEmpty &&
        !brandMismatch &&
        (personalInfoRequested || authRequested || moneyRequested);
    if (brandClaimWithRequest) {
      add(
        RiskCategory.impersonation,
        '기관을 내세운 정보·금전 요구',
        '"$mentionedNames" 이름으로 정보나 금전을 요구해요. 공식 번호로 직접 확인해야 해요.',
        RiskWeights.brandClaimWithRequest,
      );
    }

    // ----- ⑤ 긴급성·심리적 압박 -----
    final urgencyHits = <String>{
      ..._urgencyPhrases.where(text.contains),
      if (_timeLimit.hasMatch(text)) '제한 시간',
    };
    if (urgencyHits.isNotEmpty) {
      add(
        RiskCategory.urgency,
        '긴급성·압박 표현',
        '재촉하거나 불이익을 암시하는 표현: ${urgencyHits.join(', ')}',
        urgencyHits.length >= 2
            ? RiskWeights.urgencyMany
            : RiskWeights.urgencyOne,
      );
    }

    // ----- ⑥ 보상·유혹 -----
    final rewardFound = _rewardWords.hasMatch(text);
    if (rewardFound) {
      add(
        RiskCategory.reward,
        '당첨·보상으로 유혹',
        '당첨/경품/무료 혜택 같은 보상을 내세워요.',
        RiskWeights.rewardLure,
      );
      if (hasUrl) {
        add(
          RiskCategory.reward,
          '보상을 미끼로 한 링크 유도',
          '보상을 내세우며 링크를 누르게 유도해요.',
          RiskWeights.rewardWithLink,
        );
      }
    }

    // ----- 복합 신호: 서로 다른 종류의 위험이 몇 가지나 동시에 있는지 -----
    final catLink =
        lookalike != null ||
        brandMismatch ||
        shortHosts.isNotEmpty ||
        oddHosts.isNotEmpty;
    final catInfo = personalInfoRequested || authRequested;
    final catMoney = moneyRequested || refundLure;
    final catBrand =
        brandMismatch || personalNumberBrand || brandClaimWithRequest;
    final catUrgency = urgencyHits.isNotEmpty;
    final catReward = rewardFound;
    final kinds = [
      catLink,
      catInfo,
      catMoney,
      catBrand,
      catUrgency,
      catReward,
    ].where((x) => x).length;

    if (kinds >= 4) {
      add(
        RiskCategory.combination,
        '여러 종류의 위험 신호가 동시에 나타남',
        '서로 다른 위험 신호 $kinds가지가 함께 발견됐어요.',
        RiskWeights.combo4,
      );
    } else if (kinds == 3) {
      add(
        RiskCategory.combination,
        '여러 종류의 위험 신호가 동시에 나타남',
        '서로 다른 위험 신호 3가지가 함께 발견됐어요.',
        RiskWeights.combo3,
      );
    }

    // ----- 점수·등급 계산 -----
    factors.sort((a, b) => b.points.compareTo(a.points));
    final rawScore = factors.fold<int>(0, (sum, f) => sum + f.points);
    final int score = rawScore.clamp(0, 100).toInt();
    final level = RiskLevel.fromScore(score);

    // ----- 의심 유형 -----
    SuspectedType type;
    if (level == RiskLevel.low) {
      type = SuspectedType.none;
    } else if (hasUrl && (catLink || catInfo || catBrand)) {
      type = SuspectedType.smishing;
    } else if (catReward || catMoney || _loanWords.hasMatch(text)) {
      type = SuspectedType.spam;
    } else {
      type = SuspectedType.unclear;
    }

    // ----- 요약·주의사항 (발견된 요소로만 만듭니다) -----
    final realFactorCount = factors
        .where((f) => f.category != RiskCategory.combination)
        .length;
    String summary;
    switch (level) {
      case RiskLevel.high:
        summary = '위험 요소 $realFactorCount개가 함께 발견되어 스미싱·스팸일 가능성이 높아요.';
        break;
      case RiskLevel.caution:
        summary = '의심스러운 요소가 $realFactorCount개 발견됐어요. 링크나 요청 내용을 확인한 뒤에 행동하세요.';
        break;
      case RiskLevel.low:
        summary = realFactorCount == 0
            ? '뚜렷한 위험 요소가 발견되지 않았어요.'
            : '일부 요소가 있지만 위험 수준은 낮아요. 모르는 링크는 열기 전에 한 번 더 확인하세요.';
        break;
    }

    final categories = factors.map((f) => f.category).toSet();
    final advice = <String>[];
    if (categories.contains(RiskCategory.url)) {
      advice.add('링크를 누르지 마세요. 필요하면 공식 앱이나 공식 사이트에서 직접 확인하세요.');
    }
    if (categories.contains(RiskCategory.personalInfo)) {
      advice.add('주민등록번호·계좌번호·비밀번호·인증번호는 문자나 링크로 절대 입력하거나 알려주지 마세요.');
    }
    if (categories.contains(RiskCategory.money)) {
      advice.add('문자로 요구하는 송금이나 수수료는 보내지 말고, 해당 기관 공식 번호로 직접 확인하세요.');
    }
    if (categories.contains(RiskCategory.impersonation)) {
      advice.add('기관·택배사라고 해도 문자 속 번호나 링크로 연락하지 말고 공식 앱/대표번호로 확인하세요.');
    }
    if (categories.contains(RiskCategory.urgency)) {
      advice.add('재촉하는 문구에 서둘러 행동하지 마세요. 급할수록 한 번 더 확인하세요.');
    }
    if (categories.contains(RiskCategory.reward)) {
      advice.add('확인되지 않은 당첨·무료 혜택 문자는 의심하세요.');
    }
    if (advice.isEmpty) {
      advice.add('특별히 주의할 점은 발견되지 않았어요. 모르는 링크는 열기 전에 확인하세요.');
    }

    return RiskAnalysis(
      score: score,
      level: level,
      type: type,
      factors: factors,
      safeSignals: safeSignals,
      summary: summary,
      advice: advice,
    );
  }

  // ---------- 도우미 함수 ----------

  /// 주소에서 도메인만 꺼냅니다. (예: http://www.a.com/x → a.com)
  String? _extractHost(String url) {
    final rest = url.toLowerCase().replaceFirst(RegExp(r'^https?://'), '');
    final end = rest.indexOf(RegExp(r'[/?#]'));
    var authority = end == -1 ? rest : rest.substring(0, end);
    if (authority.contains('@')) {
      authority = authority.substring(authority.lastIndexOf('@') + 1);
    }
    final match = RegExp(r'^[a-z0-9.\-]+').firstMatch(authority);
    if (match == null) return null;
    var host = match.group(0)!;
    while (host.endsWith('.')) {
      host = host.substring(0, host.length - 1);
    }
    if (host.startsWith('www.')) host = host.substring(4);
    return host.isEmpty ? null : host;
  }

  bool _isOfficial(String host, _Brand brand) {
    return brand.officialDomains.any((d) => host == d || host.endsWith('.$d'));
  }

  bool _isOfficialForAnyBrand(String host) {
    return _brands.any((b) => _isOfficial(host, b));
  }

  bool _isTrustedHost(String host) {
    if (_isOfficialForAnyBrand(host)) return true;
    return _trustedSuffixes.any((s) => host == s || host.endsWith('.$s'));
  }

  bool _hasOddForm(String host) {
    final isIp = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(host);
    return isIp || host.contains('xn--') || _oddTlds.any(host.endsWith);
  }

  /// 주소의 각 조각(점, 하이픈으로 나눔)에 기관 이름 조각이 들어 있는지
  bool _hostHasToken(String host, String token) {
    final parts = host.split(RegExp(r'[.\-]'));
    if (token.length <= 3) {
      return parts.any((p) => p == token);
    }
    return parts.any((p) => p.contains(token));
  }
}
