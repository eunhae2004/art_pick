# ART PICK — Art is everywhere.

일상 속 예술을 발견하다.
나만의 문화생활 큐레이션 웹 서비스

## 1. 프로젝트 주제 및 기획 의도

ART PICK은 전국의 문화시설과 축제 정보를 탐색하고, 관심 있는 장소를 개인 컬렉션에 저장할 수 있는 웹 서비스이다.

한국관광공사의 국문 관광정보 서비스 OpenAPI를 활용하여 미술관, 박물관, 문화예술시설 및 축제 정보를 제공한다.

기존 공공데이터 서비스의 단순한 정보 전달 방식에서 벗어나, 사용자가 자신의 문화적 취향에 맞는 장소를 발견하고 수집할 수 있도록 기획하였다. 독립 예술잡지와 갤러리를 모티브로 디자인하여 서비스의 주제와 시각적 일관성을 확보하고자 하였다.

### 활용 OpenAPI

- 제공 기관: 한국관광공사
- API명: 국문 관광정보 서비스_GW
- 데이터 형식: JSON
- 활용 데이터: 시설명, 주소, 대표 이미지, 전화번호, 콘텐츠 유형, 콘텐츠 ID

## 2. 주요 기능 및 서비스 구조

### 기본 기능

- 이메일, 비밀번호, 이름을 이용한 회원가입
- Firebase Authentication 기반 로그인 및 로그아웃
- Cloud Firestore를 활용한 사용자 정보 저장
- 마이페이지에서 사용자 정보 확인

### 선택 구현 기능

- 문화시설 및 축제 정보 조회
- 시설명과 주소를 활용한 키워드 검색
- 문화시설과 축제 및 행사 카테고리 필터링
- 시설별 상세정보 확인
- 관심 시설을 개인 컬렉션에 추가 및 삭제
- Cloud Firestore를 활용한 사용자별 컬렉션 관리

### UI 및 디자인

예술잡지의 에디토리얼 디자인을 참고하여 아이보리, 딥그린, 오렌지 색상을 중심으로 화면을 구성하였다.

시설 이미지를 중심으로 갤러리형 레이아웃을 적용하였으며, 이미지가 없거나 불러올 수 없는 시설에는 콘텐츠 ID를 기반으로 생성한 기하학적 대체 아트워크를 표시하도록 구현하였다.

화면 크기에 따라 카드의 열 개수와 내비게이션 구성이 달라지는 반응형 디자인을 적용하였다.

### 기술 스택

| 구분 | 사용 기술 |
|---|---|
| Frontend | Flutter Web, Dart |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| OpenAPI | 한국관광공사 TourAPI |
| Data Format | JSON |
| Development | Visual Studio Code |
| Version Control | Git, GitHub |
| Deployment | GitHub Pages |

### 프로젝트 구조

- lib/main.dart: 화면 구성, 회원가입, 로그인, 검색, 컬렉션 및 마이페이지
- lib/culture_api.dart: 공공데이터 API 호출 및 JSON 데이터 처리
- lib/firebase_options.dart: Firebase 프로젝트 연결 설정
- docs/: GitHub Pages 배포용 웹 빌드 파일
- pubspec.yaml: 프로젝트 의존성 관리

### 서비스 동작 구조

사용자 → Flutter Web → 한국관광공사 OpenAPI → JSON 데이터 처리 → 문화시설 및 축제 정보 출력

사용자 → Firebase Authentication → 사용자 인증 → Cloud Firestore → 개인 정보 및 컬렉션 관리

## 3. 트러블슈팅

### 3-1. OpenAPI 인증키 오류

API를 호출하는 과정에서 SERVICE_KEY_IS_NOT_REGISTERED_ERROR 오류가 발생하였다.

인증키의 인코딩 여부를 확인한 결과, 이미 인코딩된 인증키를 다시 인코딩하면서 문제가 발생할 수 있음을 확인하였다. 인증키를 디코딩한 후 URI 생성 과정에서 적절하게 인코딩하도록 수정하여 정상적인 API 응답을 받을 수 있었다.

### 3-2. 문화시설 이미지 출력 오류

API 응답에 이미지 주소가 포함되어 있음에도 웹 화면에서 이미지가 정상적으로 출력되지 않는 문제가 발생하였다.

HTTP 이미지 주소를 HTTPS로 변환하고, Flutter Web의 HTML 이미지 요소를 활용한 대체 로딩 방식을 적용하였다. 또한 대표 이미지 로딩에 실패하면 보조 이미지를 시도하도록 수정하였다.

이미지를 불러올 수 없는 경우에는 시설별 기하학적 대체 아트워크를 생성하여 시각적 완성도를 유지하도록 구현하였다.

### 3-3. Git 사용자 정보 설정 오류

GitHub에 프로젝트를 업로드하는 과정에서 Author identity unknown 오류가 발생하였다.

Git 사용자 이름과 이메일이 설정되지 않아 커밋이 생성되지 않은 것이 원인이었다. Git 사용자 정보를 설정하고 다시 커밋 및 Push를 진행하여 문제를 해결하였다.

### 3-4. GitHub Pages 배포

Flutter Web 프로젝트를 GitHub Pages에서 실행할 수 있도록 저장소 이름에 맞는 base-href를 설정하였다.

빌드 결과물을 docs 폴더에 저장하고 GitHub Pages의 배포 브랜치와 경로를 설정하였다.

## 4. 프로젝트를 진행하며 느낀 점

이번 프로젝트를 통해 Flutter Web과 Firebase, 공공데이터 OpenAPI를 하나의 웹 서비스에 연결하는 과정을 경험할 수 있었다.

개발 과정에서 API 인증키 오류, 이미지 출력 문제, Git 설정 오류 등 여러 문제가 발생하였지만, 오류 메시지를 확인하고 원인을 하나씩 찾아 해결하면서 웹 서비스 개발에 대한 이해도를 높일 수 있었다.

특히 단순히 데이터를 불러오는 것에 그치지 않고 서비스의 주제에 맞는 디자인과 사용자 편의성을 고려하여 화면을 구성했다는 점에서 의미가 있었다.

현재는 API에서 불러온 카테고리별 최대 100개의 데이터를 대상으로 검색을 제공하고 있다. 추후에는 전체 데이터 검색, 지역별 필터링, 지도 연동 및 개인 취향 기반 추천 기능을 추가하여 서비스를 발전시키고 싶다.

## 5. 서비스 링크

- 배포 주소: https://eunhae2004.github.io/art_pick/
- GitHub 저장소: https://github.com/eunhae2004/art_pick

---

ART PICK © 2026

Discover. Collect. Experience.