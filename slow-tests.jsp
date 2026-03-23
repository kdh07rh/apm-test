<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>지연 테스트 모음 - APM</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 40px 20px;
        }
        .main-container {
            max-width: 1200px;
            margin: 0 auto;
        }
        .header {
            text-align: center;
            color: white;
            margin-bottom: 50px;
        }
        .header h1 {
            font-size: 48px;
            margin-bottom: 10px;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }
        .header p {
            font-size: 18px;
            opacity: 0.95;
        }
        .cards-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
            gap: 30px;
            margin-bottom: 40px;
        }
        .card {
            background: white;
            border-radius: 16px;
            padding: 30px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        .card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 40px rgba(0,0,0,0.3);
        }
        .card-header {
            display: flex;
            align-items: center;
            margin-bottom: 20px;
        }
        .card-icon {
            width: 60px;
            height: 60px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 30px;
            margin-right: 20px;
        }
        .card-icon.sql {
            background: linear-gradient(135deg, #1c7ed6, #4dabf7);
        }
        .card-icon.http {
            background: linear-gradient(135deg, #f59f00, #fd7e14);
        }
        .card-icon.method {
            background: linear-gradient(135deg, #ae3ec9, #be4bdb);
        }
        .card-icon.error {
            background: linear-gradient(135deg, #dc3545, #e74c3c);
        }
        .card-icon.fetch {
            background: linear-gradient(135deg, #fd7e14, #f59f00);
        }
        .card-title {
            flex: 1;
        }
        .card-title h2 {
            margin: 0 0 5px 0;
            font-size: 24px;
            color: #212529;
        }
        .card-title .badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 600;
            color: white;
        }
        .badge.sql { background: #1c7ed6; }
        .badge.http { background: #f59f00; }
        .badge.method { background: #ae3ec9; }
        .badge.error { background: #dc3545; }
        .badge.fetch { background: #fd7e14; }
        .card-description {
            color: #495057;
            margin-bottom: 20px;
            line-height: 1.6;
        }
        .card-links {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }
        .link-button {
            padding: 10px 20px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 14px;
            transition: all 0.2s ease;
            display: inline-block;
        }
        .link-button.primary {
            background: #1c7ed6;
            color: white;
        }
        .link-button.primary:hover {
            background: #1864ab;
        }
        .link-button.warning {
            background: #f59f00;
            color: white;
        }
        .link-button.warning:hover {
            background: #e67700;
        }
        .link-button.purple {
            background: #ae3ec9;
            color: white;
        }
        .link-button.purple:hover {
            background: #9c36b5;
        }
        .link-button.danger {
            background: #dc3545;
            color: white;
        }
        .link-button.danger:hover {
            background: #c82333;
        }
        .link-button.secondary {
            background: #e9ecef;
            color: #495057;
        }
        .link-button.secondary:hover {
            background: #dee2e6;
        }
        .features {
            display: flex;
            gap: 10px;
            margin-top: 15px;
            flex-wrap: wrap;
        }
        .feature-tag {
            padding: 6px 12px;
            background: #f1f3f5;
            border-radius: 6px;
            font-size: 12px;
            color: #495057;
        }
        .quick-links {
            background: white;
            border-radius: 16px;
            padding: 30px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
        }
        .quick-links h3 {
            margin-top: 0;
            margin-bottom: 20px;
            color: #212529;
        }
        .quick-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
        }
        @media (max-width: 768px) {
            .cards-grid {
                grid-template-columns: 1fr;
            }
            .header h1 {
                font-size: 32px;
            }
        }
    </style>
</head>
<body>
<div class="main-container">
    <div class="header">
        <h1>🚀 지연 테스트 모음</h1>
        <p>다양한 지연 시나리오를 테스트하여 APM 모니터링을 확인하세요</p>
    </div>

    <div class="cards-grid">
        <!-- SQL 지연 카드 -->
        <div class="card">
            <div class="card-header">
                <div class="card-icon sql">🗄️</div>
                <div class="card-title">
                    <h2>Slow SQL</h2>
                    <span class="badge sql">DATABASE</span>
                </div>
            </div>
            <div class="card-description">
                실제 테이블 조회와 pg_sleep()을 사용하여 느린 SQL 쿼리를 시뮬레이션합니다.
                executeQuery() + ResultSet fetch 방식으로 APM에서 SQL이 정상 추적됩니다.
            </div>
            <div class="card-links">
                <a href="slow-sql.jsp" class="link-button primary">페이지 열기</a>
                <a href="slow-sql.jsp?seconds=5" class="link-button secondary">5초 실행</a>
                <a href="slow-sql.jsp?seconds=10" class="link-button secondary">10초 실행</a>
            </div>
            <div class="features">
                <span class="feature-tag">✅ SQL 추적</span>
                <span class="feature-tag">📊 테이블 조회</span>
                <span class="feature-tag">⏱️ pg_sleep()</span>
            </div>
        </div>

        <!-- HTTP 지연 카드 -->
        <div class="card">
            <div class="card-header">
                <div class="card-icon http">🌐</div>
                <div class="card-title">
                    <h2>Slow HTTP</h2>
                    <span class="badge http">EXTERNAL API</span>
                </div>
            </div>
            <div class="card-description">
                HttpURLConnection을 사용하여 외부 API 호출 지연을 시뮬레이션합니다.
                내부 URL 또는 외부 API를 선택할 수 있으며, APM에서 Target URL을 명확히 확인할 수 있습니다.
            </div>
            <div class="card-links">
                <a href="slow-http.jsp" class="link-button warning">페이지 열기</a>
                <a href="slow-http.jsp?seconds=5&type=internal" class="link-button secondary">내부 5초</a>
                <a href="slow-http.jsp?seconds=5&type=external" class="link-button secondary">외부 5초</a>
            </div>
            <div class="features">
                <span class="feature-tag">✅ HTTP 추적</span>
                <span class="feature-tag">🔗 Target URL</span>
                <span class="feature-tag">🌍 내부/외부</span>
            </div>
        </div>

        <!-- Method 지연 카드 -->
        <div class="card">
            <div class="card-header">
                <div class="card-icon method">⚙️</div>
                <div class="card-title">
                    <h2>Slow Method</h2>
                    <span class="badge method">APPLICATION</span>
                </div>
            </div>
            <div class="card-description">
                Thread.sleep()을 사용하여 느린 비즈니스 로직 실행을 시뮬레이션합니다.
                복잡한 계산, 파일 I/O, 데이터 변환 등의 작업에서 발생하는 지연을 재현합니다.
            </div>
            <div class="card-links">
                <a href="slow-method.jsp" class="link-button purple">페이지 열기</a>
                <a href="slow-method.jsp?seconds=5" class="link-button secondary">5초 실행</a>
                <a href="slow-method.jsp?seconds=10" class="link-button secondary">10초 실행</a>
            </div>
            <div class="features">
                <span class="feature-tag">✅ 메서드 추적</span>
                <span class="feature-tag">🔄 Thread.sleep()</span>
                <span class="feature-tag">📈 복잡한 계산</span>
            </div>
        </div>

        <!-- JDBC Error 카드 -->
        <div class="card">
            <div class="card-header">
                <div class="card-icon error">❌</div>
                <div class="card-title">
                    <h2>JDBC Error</h2>
                    <span class="badge error">CONNECTION FAIL</span>
                </div>
            </div>
            <div class="card-description">
                의도적으로 JDBC 연결 실패를 발생시켜 XM_JDBC_CONNECTION_FAIL 에러를 시뮬레이션합니다.
                잘못된 호스트, 포트, 데이터베이스, 계정 정보로 연결을 시도하여 SQLException을 발생시킵니다.
            </div>
            <div class="card-links">
                <a href="jdbc-error.jsp" class="link-button danger">페이지 열기</a>
                <a href="jdbc-error.jsp?type=wrong-credentials" class="link-button secondary">잘못된 계정</a>
                <a href="jdbc-error.jsp?type=wrong-database" class="link-button secondary">잘못된 DB</a>
            </div>
            <div class="features">
                <span class="feature-tag">✅ SQLException 추적</span>
                <span class="feature-tag">❌ 연결 실패</span>
                <span class="feature-tag">🔐 인증 오류</span>
            </div>
        </div>

        <!-- JDBC TooManyFetch 카드 -->
        <div class="card">
            <div class="card-header">
                <div class="card-icon fetch">📊</div>
                <div class="card-title">
                    <h2>JDBC TooManyFetch</h2>
                    <span class="badge fetch">TOO MANY FETCH</span>
                </div>
            </div>
            <div class="card-description">
                의도적으로 대량의 데이터를 fetch하여 XM_JDBC_TOOMANYFETCH 알람을 시뮬레이션합니다.
                information_schema.columns 테이블에서 1,000~100,000 rows를 조회하여 과도한 fetch를 발생시킵니다.
            </div>
            <div class="card-links">
                <a href="jdbc-toomanyfetch.jsp" class="link-button warning">페이지 열기</a>
                <a href="jdbc-toomanyfetch.jsp?rows=10000" class="link-button secondary">10,000 rows</a>
                <a href="jdbc-toomanyfetch.jsp?rows=50000" class="link-button secondary">50,000 rows</a>
            </div>
            <div class="features">
                <span class="feature-tag">✅ ResultSet 추적</span>
                <span class="feature-tag">📊 대량 Fetch</span>
                <span class="feature-tag">⚠️ 성능 저하</span>
            </div>
        </div>
    </div>

    <!-- 빠른 링크 섹션 -->
    <div class="quick-links">
        <h3>⚡ 빠른 실행 링크</h3>

        <h4 style="margin: 20px 0 10px 0; color: #1c7ed6;">SQL 지연 (5~20초)</h4>
        <div class="quick-grid">
            <a href="slow-sql.jsp?seconds=5" class="link-button primary">SQL 5초</a>
            <a href="slow-sql.jsp?seconds=10" class="link-button primary">SQL 10초</a>
            <a href="slow-sql.jsp?seconds=15" class="link-button primary">SQL 15초</a>
            <a href="slow-sql.jsp?seconds=20" class="link-button primary">SQL 20초</a>
        </div>

        <h4 style="margin: 20px 0 10px 0; color: #f59f00;">HTTP 지연 - 내부 (5~20초)</h4>
        <div class="quick-grid">
            <a href="slow-http.jsp?seconds=5&type=internal" class="link-button warning">HTTP 내부 5초</a>
            <a href="slow-http.jsp?seconds=10&type=internal" class="link-button warning">HTTP 내부 10초</a>
            <a href="slow-http.jsp?seconds=15&type=internal" class="link-button warning">HTTP 내부 15초</a>
            <a href="slow-http.jsp?seconds=20&type=internal" class="link-button warning">HTTP 내부 20초</a>
        </div>

        <h4 style="margin: 20px 0 10px 0; color: #f59f00;">HTTP 지연 - 외부 (5~20초)</h4>
        <div class="quick-grid">
            <a href="slow-http.jsp?seconds=5&type=external" class="link-button warning">HTTP 외부 5초</a>
            <a href="slow-http.jsp?seconds=10&type=external" class="link-button warning">HTTP 외부 10초</a>
            <a href="slow-http.jsp?seconds=15&type=external" class="link-button warning">HTTP 외부 15초</a>
            <a href="slow-http.jsp?seconds=20&type=external" class="link-button warning">HTTP 외부 20초</a>
        </div>

        <h4 style="margin: 20px 0 10px 0; color: #ae3ec9;">Method 지연 (5~20초)</h4>
        <div class="quick-grid">
            <a href="slow-method.jsp?seconds=5" class="link-button purple">Method 5초</a>
            <a href="slow-method.jsp?seconds=10" class="link-button purple">Method 10초</a>
            <a href="slow-method.jsp?seconds=15" class="link-button purple">Method 15초</a>
            <a href="slow-method.jsp?seconds=20" class="link-button purple">Method 20초</a>
        </div>

        <h4 style="margin: 20px 0 10px 0; color: #dc3545;">JDBC 연결 실패 에러</h4>
        <div class="quick-grid">
            <a href="jdbc-error.jsp?type=wrong-host" class="link-button danger">잘못된 호스트</a>
            <a href="jdbc-error.jsp?type=wrong-port" class="link-button danger">잘못된 포트</a>
            <a href="jdbc-error.jsp?type=wrong-database" class="link-button danger">잘못된 DB</a>
            <a href="jdbc-error.jsp?type=wrong-credentials" class="link-button danger">잘못된 계정</a>
            <a href="jdbc-error.jsp?type=all" class="link-button danger">모든 시나리오</a>
        </div>

        <h4 style="margin: 20px 0 10px 0; color: #fd7e14;">JDBC TooManyFetch (대량 Fetch)</h4>
        <div class="quick-grid">
            <a href="jdbc-toomanyfetch.jsp?rows=1000" class="link-button warning">1,000 rows</a>
            <a href="jdbc-toomanyfetch.jsp?rows=5000" class="link-button warning">5,000 rows</a>
            <a href="jdbc-toomanyfetch.jsp?rows=10000" class="link-button warning">10,000 rows</a>
            <a href="jdbc-toomanyfetch.jsp?rows=50000" class="link-button warning">50,000 rows</a>
            <a href="jdbc-toomanyfetch.jsp?rows=100000" class="link-button warning">100,000 rows</a>
        </div>
    </div>

    <div style="text-align: center; margin-top: 40px;">
        <a href="index.jsp" style="color: white; text-decoration: none; opacity: 0.8; font-size: 14px;">← 메인 페이지로 돌아가기</a>
    </div>
</div>
</body>
</html>
