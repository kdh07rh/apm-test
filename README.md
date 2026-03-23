# APM Test Application

MySQL과 연동되는 간단한 Java 웹 애플리케이션입니다. APM 도구 테스트 목적으로 제작되었습니다.

## 📋 개요

- **애플리케이션 이름**: apm-test
- **컨텍스트 경로**: `/apm-test`
- **배포 방식**: 폴더 형태 (Exploded WAR)
- **데이터베이스**: MySQL 8.0.43 (test_apm)
- **WAS**: Apache Tomcat 9.0.96

## 🚀 접속 URL

### 웹 페이지
- **메인 페이지**: http://localhost:8090/apm-test/
- **사용자 목록**: http://localhost:8090/apm-test/users
- **주문 목록**: http://localhost:8090/apm-test/orders

### API 엔드포인트 (JSON)
- **DB 연결 테스트**: http://localhost:8090/apm-test/api/test
- **사용자 목록**: http://localhost:8090/apm-test/api/users
- **주문 목록**: http://localhost:8090/apm-test/api/orders
- **통계 정보**: http://localhost:8090/apm-test/api/stats
- **API 목록**: http://localhost:8090/apm-test/api/

## 📁 디렉토리 구조

```
apm-test/
├── WEB-INF/
│   ├── web.xml                          # 웹 애플리케이션 설정
│   ├── classes/
│   │   └── com/example/apm/
│   │       ├── servlet/
│   │       │   ├── UserServlet.java     # 사용자 목록 서블릿
│   │       │   ├── OrderServlet.java    # 주문 목록 서블릿
│   │       │   └── ApiServlet.java      # REST API 서블릿
│   │       └── util/
│   │           └── DatabaseUtil.java    # DB 연결 유틸리티
│   └── lib/
│       └── mysql-connector-j-8.0.33.jar # MySQL JDBC 드라이버
├── css/
│   └── style.css                        # 스타일시트
├── js/                                  # JavaScript (확장 가능)
├── index.jsp                            # 메인 페이지
└── README.md                            # 이 파일
```

## 🔧 주요 기능

### 1. 사용자 관리
- 데이터베이스에서 사용자 목록 조회
- HTML 테이블 형태로 표시
- 실시간 데이터베이스 연결

### 2. 주문 관리
- 주문 내역 조회 (JOIN 쿼리 사용)
- 사용자 정보와 함께 표시
- 총 주문 금액 계산

### 3. REST API
- JSON 형식으로 데이터 제공
- 데이터베이스 연결 상태 확인
- 통계 정보 제공

## 🗄️ 데이터베이스 정보

### 연결 정보
- **URL**: jdbc:mysql://localhost:3306/test_apm
- **사용자**: root
- **비밀번호**: Apm1234!

### 테이블 구조

#### users 테이블
| 컬럼 | 타입 | 설명 |
|------|------|------|
| id | INT | 기본키 (AUTO_INCREMENT) |
| username | VARCHAR(100) | 사용자명 |
| email | VARCHAR(100) | 이메일 |
| created_at | TIMESTAMP | 생성일시 |

#### orders 테이블
| 컬럼 | 타입 | 설명 |
|------|------|------|
| id | INT | 기본키 (AUTO_INCREMENT) |
| user_id | INT | 외래키 (users.id) |
| product_name | VARCHAR(200) | 상품명 |
| amount | DECIMAL(10,2) | 금액 |
| order_date | TIMESTAMP | 주문일시 |

### 샘플 데이터
- 사용자: 3명 (admin, user1, user2)
- 주문: 3건 (총 $1,300.50)

## 🔨 빌드 및 배포

### 컴파일
```bash
cd /root/target/tomcat/webapps/apm-test/WEB-INF/classes

javac -cp "../../lib/mysql-connector-j-8.0.33.jar:/root/target/tomcat/lib/*" \
    com/example/apm/util/*.java \
    com/example/apm/servlet/*.java
```

### 배포
- Tomcat의 `webapps` 디렉토리에 폴더 형태로 배포됨
- Hot deployment 지원 (자동 감지)
- 수정 후 `web.xml` 파일을 touch하면 재로드

```bash
touch /root/target/tomcat/webapps/apm-test/WEB-INF/web.xml
```

### Tomcat 재시작
```bash
cd /root/target
./tomcat/bin/shutdown.sh
./tomcat/bin/startup.sh
```

## 🧪 테스트 명령어

### cURL을 사용한 API 테스트
```bash
# 데이터베이스 연결 테스트
curl http://localhost:8090/apm-test/api/test

# 사용자 목록 조회 (JSON)
curl http://localhost:8090/apm-test/api/users

# 주문 목록 조회 (JSON)
curl http://localhost:8090/apm-test/api/orders

# 통계 정보 조회 (JSON)
curl http://localhost:8090/apm-test/api/stats
```

### 예상 응답 (API /test)
```json
{
  "status": "success",
  "message": "Database connection successful",
  "database": "test_apm",
  "timestamp": "Thu Oct 09 23:42:27 KST 2025"
}
```

### 예상 응답 (API /stats)
```json
{
  "statistics": {
    "total_users": 3,
    "total_orders": 3,
    "total_revenue": 1300.5,
    "average_order": 433.5
  },
  "timestamp": "Thu Oct 09 23:42:49 KST 2025"
}
```

## 📊 APM 모니터링 포인트

이 애플리케이션은 다음 항목을 모니터링할 수 있습니다:

1. **서블릿 성능**
   - UserServlet, OrderServlet, ApiServlet 응답 시간
   - 요청 처리량 (TPS)

2. **데이터베이스 쿼리**
   - SELECT 쿼리 실행 시간
   - JOIN 쿼리 성능
   - 커넥션 풀 사용률

3. **메모리 사용**
   - Heap 메모리 사용량
   - GC 발생 빈도

4. **트랜잭션**
   - HTTP 요청별 트랜잭션 추적
   - End-to-End 응답 시간

## 🛠️ 확장 가능한 기능

### 새로운 서블릿 추가
1. `/WEB-INF/classes/com/example/apm/servlet/` 에 `.java` 파일 생성
2. `HttpServlet`을 상속
3. `/WEB-INF/web.xml`에 서블릿 매핑 추가
4. 컴파일 후 배포

### 새로운 API 엔드포인트 추가
- `ApiServlet.java`의 `doGet()` 메소드에 새로운 pathInfo 처리 추가

## 📝 로그 확인

```bash
# Tomcat 로그
tail -f /root/target/tomcat/logs/catalina.out

# 애플리케이션 로그 (System.out)
tail -f /root/target/tomcat/logs/catalina.out | grep "Database connection"
```

## ⚠️ 주의사항

1. **보안**: 프로덕션 환경에서는 데이터베이스 비밀번호를 환경 변수나 외부 설정으로 관리하세요.
2. **커넥션 풀**: 현재는 매 요청마다 새로운 커넥션을 생성합니다. 실제 환경에서는 DBCP나 HikariCP 같은 커넥션 풀을 사용하세요.
3. **예외 처리**: 에러 페이지를 커스터마이징하려면 `web.xml`에 `<error-page>` 설정을 추가하세요.

## 📚 참고 자료

- [Apache Tomcat Documentation](https://tomcat.apache.org/tomcat-9.0-doc/)
- [MySQL Connector/J Documentation](https://dev.mysql.com/doc/connector-j/8.0/en/)
- [Java Servlet API](https://docs.oracle.com/javaee/7/api/javax/servlet/package-summary.html)

## 📄 라이선스

이 애플리케이션은 APM 테스트 목적으로 제작되었습니다.

---

**작성일**: 2025-10-09
**버전**: 1.0
**작성자**: Claude Code
