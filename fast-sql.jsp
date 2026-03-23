<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.example.apm.util.DatabaseUtil" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Fast SQL Test - APM</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        .sql-box {
            background: #f8f9fa;
            border: 1px solid #dee2e6;
            border-radius: 8px;
            padding: 20px;
            margin: 20px 0;
        }
        .sql-box h2 {
            margin-top: 0;
            color: #495057;
        }
        .sql-box .result {
            background: #d1e7dd;
            border: 1px solid #badbcc;
            border-left: 4px solid #2f9e44;
            padding: 15px;
            border-radius: 6px;
            margin-top: 15px;
        }
        .sql-box .result.fast {
            background: #d0ebff;
            border: 1px solid #a5d8ff;
            border-left: 4px solid #1c7ed6;
        }
        .sql-box .error {
            background: #f8d7da;
            border: 1px solid #f5c2c7;
            border-left: 4px solid #f03e3e;
            padding: 15px;
            border-radius: 6px;
            margin-top: 15px;
        }
        .buttons {
            display: flex;
            gap: 12px;
            margin: 20px 0;
            flex-wrap: wrap;
        }
        .buttons a {
            padding: 12px 24px;
            background: #1c7ed6;
            color: white;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
        }
        .buttons a:hover {
            background: #1864ab;
        }
        .speed-indicator {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 0.9em;
            font-weight: bold;
            margin-left: 10px;
        }
        .speed-ultra {
            background: #d0ebff;
            color: #1971c2;
        }
    </style>
</head>
<body>
<div class="container">
    <h1>Fast SQL Test Page <span class="speed-indicator speed-ultra">⚡ Ultra Fast</span></h1>
    <p>이 페이지는 <strong>slow-sql.jsp와 동일한 쿼리 구조</strong>를 사용하지만 <strong>pg_sleep(0)</strong>으로 최대한 빠르게 실행됩니다.</p>
    <p><strong>APM 솔루션에서 SQL이 정상 추적됩니다!</strong> (executeQuery + ResultSet fetch 사용)</p>

    <nav>
        <a href="index.jsp">Home</a> |
        <a href="users">Users</a> |
        <a href="orders">Orders</a> |
        <a href="slow-sql.jsp">Slow SQL</a> |
        <a href="fast-sql.jsp">Fast SQL</a> |
        <a href="sql-test-compare.jsp">Compare Test</a>
    </nav>

    <div class="buttons">
        <a href="fast-sql.jsp">빠른 SQL 실행 (pg_sleep 0초)</a>
        <a href="slow-sql.jsp?seconds=5">느린 SQL 실행 (pg_sleep 5초)</a>
        <a href="sql-test-compare.jsp">비교 테스트 페이지</a>
    </div>

<%
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        long startTime = System.currentTimeMillis();

        out.println("<div class='sql-box'>");
        out.println("<h2>SQL 실행 중...</h2>");
        out.println("<p>요청: <strong>최대한 빠르게 (pg_sleep 0초)</strong></p>");

        // DatabaseUtil을 통한 DriverManager 기반 연결 (모니터링 가능)
        conn = DatabaseUtil.getConnection();

        // slow-sql.jsp와 동일한 쿼리 구조, 단 pg_sleep(0) 사용
        String sql = "WITH sleep_once AS (SELECT pg_sleep(0) as slept) " +
                    "SELECT o.id, o.product_name, o.amount, o.order_date, " +
                    "u.username, u.email " +
                    "FROM orders o " +
                    "JOIN users u ON o.user_id = u.id, sleep_once " +
                    "ORDER BY o.order_date DESC LIMIT 10";
        ps = conn.prepareStatement(sql);

        out.println("<p>SQL: <code>" + sql.replace("<", "&lt;").replace(">", "&gt;") + "</code></p>");
        out.println("<p><strong>주요 차이점:</strong> pg_sleep(0) - 즉시 반환</p>");
        out.println("<p><strong>비교 대상:</strong> <a href='slow-sql.jsp?seconds=5'>slow-sql.jsp?seconds=5</a>와 동일한 쿼리 구조</p>");

        // executeQuery()를 사용하고 ResultSet을 실제로 읽음 (중요!)
        rs = ps.executeQuery();

        int rowCount = 0;
        while (rs.next()) {
            rowCount++;
            // 실제 데이터를 읽어야 APM이 추적함
            rs.getInt("id");
            rs.getString("product_name");
            rs.getDouble("amount");
            rs.getTimestamp("order_date");
            rs.getString("username");
            rs.getString("email");
        }

        long endTime = System.currentTimeMillis();
        long duration = endTime - startTime;

        out.println("<div class='result fast'>");
        out.println("<h3>⚡ 실행 완료 (매우 빠름!)</h3>");
        out.println("<p>실제 소요 시간: <strong>" + duration + " ms</strong> (" + String.format("%.3f", duration/1000.0) + " 초)</p>");
        out.println("<p>조회된 행 수: <strong>" + rowCount + "</strong></p>");
        out.println("<p>연결 타입: <strong>DriverManager (DatabaseUtil)</strong></p>");
        out.println("<p>JDBC URL: <strong>jdbc:postgresql://10.10.52.77:5433/test_apm</strong></p>");
        out.println("<p><strong>중요:</strong> slow-sql.jsp와 동일한 쿼리 구조로 순수 성능 비교 가능</p>");
        out.println("</div>");
        out.println("</div>");

    } catch (SQLException e) {
        out.println("<div class='sql-box'>");
        out.println("<div class='error'>");
        out.println("<h3>× SQL 오류</h3>");
        out.println("<p>" + e.getMessage() + "</p>");
        out.println("</div>");
        out.println("</div>");
        e.printStackTrace();
    } finally {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (conn != null) DatabaseUtil.closeConnection(conn);
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>

    <div class="sql-box">
        <h2>테크니컬 정보</h2>
        <ul>
            <li><strong>SQL 쿼리:</strong> orders와 users 테이블 JOIN + <code>pg_sleep(0)</code></li>
            <li><strong>실행 방식:</strong> <code>executeQuery()</code> + ResultSet 페치</li>
            <li><strong>연결 방식:</strong> DriverManager (DatabaseUtil.getConnection())</li>
            <li><strong>Database:</strong> PostgreSQL 5433/test_apm</li>
            <li><strong>User:</strong> apmuser</li>
        </ul>
        <p><strong>비교 목적:</strong> slow-sql.jsp와 정확히 동일한 쿼리 구조 (테이블, JOIN, LIMIT)를 사용하되,
        pg_sleep 파라미터만 0으로 설정하여 순수 SQL 실행 성능을 측정할 수 있습니다.</p>
        <p><strong>APM 모니터링:</strong> executeQuery + ResultSet fetch를 사용하므로 APM 솔루션이 SQL을 정상 추적합니다.</p>
    </div>

    <div class="sql-box">
        <h2>성능 비교 테스트</h2>
        <p>아래 링크를 사용하여 빠른 SQL과 느린 SQL을 비교해보세요:</p>
        <ul>
            <li><a href="fast-sql.jsp">빠른 SQL (pg_sleep 0초)</a> - 이 페이지</li>
            <li><a href="slow-sql.jsp?seconds=5">느린 SQL (pg_sleep 5초)</a></li>
            <li><a href="sql-test-compare.jsp">통합 비교 테스트 페이지</a></li>
        </ul>
    </div>
</div>
</body>
</html>
