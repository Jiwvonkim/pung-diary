# 펑 다이어리 (Pung Diary)

미래의 나에게 쓴 편지를 병에 담아 봉인해 두었다가, 정해 둔 시각이 되면 "펑!" 하고 여는 타임캡슐 일기 서비스입니다. 캡슐 없이 바로 쓰는 일기, 친구와 함께 봉인하는 공동 캡슐, 링크로 보내는 공유 캡슐도 지원합니다.

지능웹설계 최종 프로젝트 / 김지원

소스 저장소: https://github.com/Jiwvonkim/pung-diary

## 주요 기능

- 회원가입, 로그인(아이디 저장), 로그아웃, 닉네임 수정
- 한국어/영어 전환 (선택한 언어는 쿠키로 기억)
- 홈 화면 월별 달력: 봉인 중 / 개봉 가능 / 개봉됨 / 일기를 아이콘으로 구분
- 캡슐 작성 (개봉 일시는 24시간제로 선택, 파일 3개까지 첨부), 일기 작성
- 내 글 목록 (전체 / 캡슐 / 일기 / 공동 / 받은 글 필터), 수정, 삭제
- 개봉 시각이 지난 캡슐을 "펑! 열기"로 개봉, 개봉 전에는 내용 잠금
- 공동 봉인 (참여자별 메모), 공유 링크 (받는 사람 지정)
- 개봉된 캡슐의 댓글과 반응(heart, laugh, cry, thumb)
- 첨부파일 다운로드, 방문자 수 표시, 오류 화면

## 개발 환경

| 항목 | 내용 |
|---|---|
| 서버 | Apache Tomcat 10.0 (jakarta.* 네임스페이스, 서블릿 5.0) |
| 언어 | Java 21, JSP, JSTL 2.0.0 |
| DB | MySQL 8 (문자셋 utf8mb4) |
| IDE | Eclipse IDE for Enterprise Java (Dynamic Web Project) |
| 라이브러리 | mysql-connector-j 8.0.33, jakarta.servlet.jsp.jstl 2.0.0 (api 포함), cos-jakarta (파일 업로드) |

라이브러리 jar는 모두 `src/main/webapp/WEB-INF/lib`에 들어 있습니다.

## 폴더 구조

```
Final_Project
├─ sql/schema.sql            DB와 테이블 생성 스크립트
└─ src/main
   ├─ java
   │  ├─ dao/                DB 접근 클래스
   │  ├─ dto/                데이터 전달 객체
   │  ├─ filter/             인코딩 필터 (UTF-8)
   │  ├─ servlet/            파일 다운로드 서블릿 (/download)
   │  ├─ util/               DB 연결, 업로드, HTML 이스케이프 등
   │  └─ messages*.properties  다국어 메시지 (기본, ko, en)
   └─ webapp
      ├─ *.jsp              화면과 처리 페이지
      ├─ css/ js/ img/ fonts/  스타일, 스크립트, 픽셀 이미지, 글꼴
      └─ WEB-INF/lib        라이브러리
```

## 실행 방법

### 1. DB 준비

MySQL에 root 계정으로 접속해 아래 순서로 실행합니다.

```sql
SOURCE sql/schema.sql;

CREATE USER IF NOT EXISTS 'webuser'@'localhost' IDENTIFIED BY 'web1234';
GRANT ALL PRIVILEGES ON webdb.* TO 'webuser'@'localhost';
FLUSH PRIVILEGES;
```

- `schema.sql`은 `webdb` 데이터베이스(utf8mb4)와 테이블을 만듭니다. 계정 생성 문장은 들어 있지 않아 위처럼 따로 실행해야 합니다.
- 접속 정보는 `src/main/java/util/DBUtil.java`에 있습니다. 접속 주소는 `jdbc:mysql://localhost:3306/webdb`, 계정은 `webuser` / `web1234`입니다. 다른 계정을 쓰려면 이 파일을 수정하세요.

### 2. 프로젝트 실행 (Eclipse)

1. `File > Import > Existing Projects into Workspace`로 `Final_Project` 폴더를 가져옵니다.
2. 프로젝트의 Java 버전은 21, 서버 런타임은 Tomcat v10.0으로 설정합니다.
3. `Servers` 탭에서 Tomcat v10.0 서버에 프로젝트를 추가하고 시작합니다.
4. 브라우저에서 `http://localhost:8080/Final_Project/`에 접속합니다.

### 3. 처음 사용하기

회원가입 화면에서 새 계정을 만든 뒤 로그인하면 홈 화면(달력)으로 이동합니다. 공동 봉인과 공유를 확인하려면 계정이 두 개 필요합니다.

### 업로드 파일 저장 위치

첨부파일은 실행하는 사용자의 홈 폴더 아래 `capsule_uploads`에 저장됩니다. (예: `C:\Users\<사용자>\capsule_uploads`) 폴더가 없으면 자동으로 만들어집니다. 파일당 10MB, 요청당 30MB까지 올릴 수 있습니다. 위치를 바꾸려면 `src/main/java/util/UploadUtil.java`를 수정하세요.

## 데이터베이스 테이블

| 테이블 | 설명 |
|---|---|
| users | 회원 (아이디, 해시된 비밀번호, 닉네임, 언어) |
| capsules | 캡슐과 일기 (종류 구분), 개봉 예정·개봉 시각, 공유 토큰 |
| capsule_files | 첨부파일의 원본 이름, 저장 이름, 크기 |
| comments | 개봉된 캡슐의 댓글 (500자 이내) |
| capsule_recipients | 공유 링크로 받는 사람 목록 |
| capsule_reactions | 캡슐별 사용자 반응 |
| capsule_members | 공동 봉인 참여자와 각자의 메모 |

## 페이지 구성

| 구분 | 파일 | 설명 |
|---|---|---|
| 공통 | header.jsp, footer.jsp, navmenu.jsp | 헤더(언어 선택, 방문자 수 증가), 푸터, 로그인 후 메뉴 |
| 공통 | hero.jsp, visitor.jsp, error.jsp | 픽셀 바다 장면, 방문자 수 표시, 오류 화면 |
| 계정 | index.jsp | 첫 화면 (로그인 상태이면 홈으로 이동) |
| 계정 | join.jsp, joinProc.jsp | 회원가입 |
| 계정 | login.jsp, loginProc.jsp, logout.jsp | 로그인, 로그아웃 |
| 계정 | settings.jsp, settingsProc.jsp | 닉네임 수정 |
| 계정 | lang.jsp | 언어 쿠키 저장 |
| 보기 | home.jsp | 월별 달력과 날짜별 글 목록 |
| 보기 | list.jsp, view.jsp | 내 글 목록, 상세 보기 |
| 쓰기 | write.jsp, writeProc.jsp | 캡슐과 일기 작성 (파일 업로드) |
| 쓰기 | edit.jsp, editProc.jsp, deleteProc.jsp | 수정, 삭제 |
| 캡슐 | openProc.jsp, noteProc.jsp | 개봉 처리, 참여자 메모 저장 |
| 공유 | share.jsp, shareProc.jsp, shared.jsp | 공유 설정, 링크 만들기, 링크 접속 |
| 교류 | comments.jsp, commentProc.jsp, reactProc.jsp | 댓글과 반응 |

## 수업 요소별 구현 위치

모든 경로는 `src/main/webapp` 기준입니다.

| 요소 | 위치 |
|---|---|
| 스크립틀릿 | index.jsp, header.jsp, home.jsp 등 |
| 표현식 | header.jsp (컨텍스트 경로 출력) 등 |
| 선언부 | header.jsp (방문자 수 증가 메서드), home.jsp (달력 보조 메서드) |
| page 지시자 | 모든 JSP |
| include 지시자 | index.jsp, header.jsp |
| taglib 지시자 | header.jsp (JSTL core, fmt) |
| jsp:include, jsp:param | index.jsp, footer.jsp, list.jsp, view.jsp |
| jsp:useBean, setProperty, getProperty | joinProc.jsp, index.jsp |
| jsp:forward | joinProc.jsp, loginProc.jsp |
| request / response | loginProc.jsp (파라미터 수신, sendRedirect) |
| session | loginProc.jsp, logout.jsp |
| application | header.jsp, footer.jsp (방문자 수) |
| out | index.jsp |
| pageContext | header.jsp, home.jsp |
| config / page / exception | error.jsp |
| form 태그 | join.jsp, write.jsp 등 |
| 파일 업로드 | writeProc.jsp, editProc.jsp (MultipartRequest) |
| 유효성 검사 | join.jsp, write.jsp (클라이언트 JavaScript), joinProc.jsp 등 (서버) |
| 다국어 (i18n) | header.jsp, messages*.properties |
| 쿠키 | lang.jsp (언어), loginProc.jsp (아이디 저장) |
| DB 연동 | dao/*.java, util/DBUtil.java |

## 참고

- 인코딩은 `filter/EncodingFilter.java`가 모든 요청과 응답을 UTF-8로 처리합니다.
- 비밀번호는 해시한 값만 저장합니다.
- 로그인한 사용자 정보는 세션(`loginUser`)에 저장되며 유지 시간은 30분입니다.
