<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SQL Performance Comparison - APM</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        .test-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin: 20px 0;
        }
        .test-card {
            background: #f8f9fa;
            border: 1px solid #dee2e6;
            border-radius: 8px;
            padding: 20px;
        }
        .test-card h2 {
            margin-top: 0;
            color: #495057;
            font-size: 1.5em;
        }
        .test-card.fast {
            border-left: 4px solid #2f9e44;
        }
        .test-card.slow {
            border-left: 4px solid #f03e3e;
        }
        .test-card p {
            margin: 10px 0;
        }
        .test-card .buttons {
            display: flex;
            flex-direction: column;
            gap: 10px;
            margin-top: 15px;
        }
        .test-card .buttons a {
            padding: 12px 20px;
            color: white;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
            text-align: center;
            transition: all 0.2s;
        }
        .test-card.fast .buttons a {
            background: #2f9e44;
        }
        .test-card.fast .buttons a:hover {
            background: #2b8a3e;
        }
        .test-card.slow .buttons a {
            background: #f03e3e;
        }
        .test-card.slow .buttons a:hover {
            background: #c92a2a;
        }
        .info-box {
            background: #e7f5ff;
            border: 1px solid #a5d8ff;
            border-left: 4px solid #1c7ed6;
            border-radius: 8px;
            padding: 20px;
            margin: 20px 0;
        }
        .info-box h2 {
            margin-top: 0;
            color: #1864ab;
        }
        .comparison-table {
            width: 100%;
            border-collapse: collapse;
            margin: 20px 0;
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .comparison-table th,
        .comparison-table td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #dee2e6;
        }
        .comparison-table th {
            background: #495057;
            color: white;
            font-weight: 600;
        }
        .comparison-table tr:last-child td {
            border-bottom: none;
        }
        .comparison-table tr:hover {
            background: #f8f9fa;
        }
        .tag {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 0.85em;
            font-weight: 600;
        }
        .tag.fast {
            background: #d3f9d8;
            color: #2b8a3e;
        }
        .tag.slow {
            background: #ffe3e3;
            color: #c92a2a;
        }
    </style>
</head>
<body>
<div class="container">
    <h1>SQL Performance Comparison Test</h1>
    <p>동일한 쿼리 구조를 사용하여 빠른 SQL과 느린 SQL의 성능을 비교할 수 있는 테스트 페이지입니다.</p>

    <nav>
        <a href="index.jsp">Home</a> |
        <a href="users">Users</a> |
        <a href="orders">Orders</a> |
        <a href="slow-sql.jsp">Slow SQL</a> |
        <a href="fast-sql.jsp">Fast SQL</a> |
        <a href="sql-test-compare.jsp">Compare Test</a>
    </nav>

    <div class="info-box">
        <h2>테스트 개요</h2>
        <p><strong>목적:</strong> 동일한 쿼리 구조에서 pg_sleep 파라미터만 변경하여 SQL 성능 차이를 APM에서 모니터링</p>
        <p><strong>쿼리 구조:</strong> orders와 users 테이블 JOIN + pg_sleep(?)</p>
        <p><strong>차이점:</strong> 빠른 SQL은 pg_sleep(0), 느린 SQL은 pg_sleep(5~20)</p>
    </div>

    <div class="test-grid">
        <div class="test-card fast">
            <h2>🚀 빠른 SQL</h2>
            <p><span class="tag fast">FAST</span></p>
            <p><strong>pg_sleep(0)</strong> 사용</p>
            <p>예상 소요 시간: <strong>&lt; 100ms</strong></p>
            <p>동일한 쿼리 구조로 순수 SQL 성능 측정</p>
            <div class="buttons">
                <a href="fast-sql.jsp" target="_blank">빠른 SQL 실행 →</a>
            </div>
        </div>

        <div class="test-card slow">
            <h2>🐌 느린 SQL</h2>
            <p><span class="tag slow">SLOW</span></p>
            <p><strong>pg_sleep(5~20)</strong> 사용</p>
            <p>예상 소요 시간: <strong>5~20초</strong></p>
            <p>의도적으로 느린 쿼리 생성하여 APM 테스트</p>
            <div class="buttons">
                <a href="slow-sql.jsp?seconds=5" target="_blank">5초 SQL 실행 →</a>
                <a href="slow-sql.jsp?seconds=10" target="_blank">10초 SQL 실행 →</a>
                <a href="slow-sql.jsp?seconds=15" target="_blank">15초 SQL 실행 →</a>
                <a href="slow-sql.jsp?seconds=20" target="_blank">20초 SQL 실행 →</a>
            </div>
        </div>
    </div>

    <div class="info-box">
        <h2>비교 분석</h2>
        <table class="comparison-table">
            <thead>
                <tr>
                    <th>항목</th>
                    <th>빠른 SQL</th>
                    <th>느린 SQL</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td><strong>쿼리 구조</strong></td>
                    <td>orders + users JOIN</td>
                    <td>orders + users JOIN</td>
                </tr>
                <tr>
                    <td><strong>pg_sleep</strong></td>
                    <td><span class="tag fast">0초</span></td>
                    <td><span class="tag slow">5~20초</span></td>
                </tr>
                <tr>
                    <td><strong>예상 실행 시간</strong></td>
                    <td>&lt; 100ms</td>
                    <td>5,000 ~ 20,000ms</td>
                </tr>
                <tr>
                    <td><strong>ResultSet 페치</strong></td>
                    <td>✓ 10 rows</td>
                    <td>✓ 10 rows</td>
                </tr>
                <tr>
                    <td><strong>APM 추적</strong></td>
                    <td>✓ executeQuery 사용</td>
                    <td>✓ executeQuery 사용</td>
                </tr>
                <tr>
                    <td><strong>연결 방식</strong></td>
                    <td>DriverManager (DatabaseUtil)</td>
                    <td>DriverManager (DatabaseUtil)</td>
                </tr>
                <tr>
                    <td><strong>테스트 용도</strong></td>
                    <td>정상 SQL 성능 측정</td>
                    <td>느린 쿼리 모니터링</td>
                </tr>
            </tbody>
        </table>
    </div>

    <div class="info-box">
        <h2>사용 방법</h2>
        <ol>
            <li>위의 "빠른 SQL 실행" 버튼을 클릭하여 빠른 쿼리를 실행합니다.</li>
            <li>새 탭/창에서 "느린 SQL" 버튼 중 하나를 클릭하여 느린 쿼리를 실행합니다.</li>
            <li>APM 대시보드에서 두 SQL의 실행 시간 차이를 확인합니다.</li>
            <li>동일한 쿼리 구조이므로 pg_sleep의 영향을 명확히 측정할 수 있습니다.</li>
        </ol>
        <p><strong>참고:</strong> 두 요청을 동시에 여러 번 보내면 APM에서 트랜잭션 비교가 더 쉽습니다.</p>
    </div>

    <div class="info-box">
        <h2>테크니컬 정보</h2>
        <ul>
            <li><strong>Database:</strong> PostgreSQL 10.10.52.77:5433/test_apm</li>
            <li><strong>User:</strong> apmuser</li>
            <li><strong>SQL 구조:</strong> WITH sleep_once AS (SELECT pg_sleep(?) as slept) SELECT ... FROM orders JOIN users</li>
            <li><strong>JDBC Driver:</strong> org.postgresql.Driver</li>
            <li><strong>Connection Method:</strong> DriverManager (APM 모니터링 가능)</li>
        </ul>
    </div>
</div>

<script>
// 페이지 로드 시 간단한 안내 메시지
window.addEventListener('load', function() {
    console.log('SQL Performance Comparison Test Page Loaded');
    console.log('Fast SQL: pg_sleep(0) - Expected < 100ms');
    console.log('Slow SQL: pg_sleep(5~20) - Expected 5000~20000ms');
});
</script>
</body>
</html>
