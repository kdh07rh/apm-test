<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.example.apm.util.DatabaseUtil" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Slow SQL Test - APM</title>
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
    </style>
</head>
<body>
<div class="container">
    <h1>Slow SQL Test Page</h1>
    <p>이 페이지는 실제 테이블 조회 + PostgreSQL의 pg_sleep()을 사용하여 의도적으로 느린 SQL을 실행합니다.</p>
    <p><strong>APM 솔루션에서 SQL이 정상 추적됩니다!</strong> (executeQuery + ResultSet fetch 사용)</p>

    <nav>
        <a href="index.jsp">Home</a> |
        <a href="users">Users</a> |
        <a href="orders">Orders</a> |
        <a href="slow-sql.jsp">Slow SQL</a>
    </nav>

    <div class="buttons">
        <a href="slow-sql.jsp?seconds=5">5초 SQL 실행</a>
        <a href="slow-sql.jsp?seconds=10">10초 SQL 실행</a>
        <a href="slow-sql.jsp?seconds=15">15초 SQL 실행</a>
        <a href="slow-sql.jsp?seconds=20">20초 SQL 실행</a>
    </div>

<%
    String secondsParam = request.getParameter("seconds");
    if (secondsParam != null && !secondsParam.isEmpty()) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            int seconds = Integer.parseInt(secondsParam);
            if (seconds < 1) seconds = 5;
            if (seconds > 60) seconds = 60;

            long startTime = System.currentTimeMillis();

            out.println("<div class='sql-box'>");
            out.println("<h2>SQL 실행 중...</h2>");
            out.println("<p>요청: <strong>" + seconds + "초</strong> 대기</p>");

            // DatabaseUtil을 통한 DriverManager 기반 연결 (모니터링 가능)
            conn = DatabaseUtil.getConnection();

            // 실제 테이블을 조회하면서 pg_sleep을 포함 (APM 모니터링을 위해)
            // WITH 절을 사용하여 pg_sleep을 한 번만 실행
            String sql = "WITH sleep_once AS (SELECT pg_sleep(?) as slept) " +
                        "SELECT o.id, o.product_name, o.amount, o.order_date, " +
                        "u.username, u.email " +
                        "FROM orders o " +
                        "JOIN users u ON o.user_id = u.id, sleep_once " +
                        "ORDER BY o.order_date DESC LIMIT 10";
            ps = conn.prepareStatement(sql);
            ps.setDouble(1, seconds);

            out.println("<p>SQL: <code>" + sql.replace("<", "&lt;").replace(">", "&gt;") + "</code></p>");
            out.println("<p>Parameter: <code>" + seconds + "</code></p>");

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

            out.println("<div class='result'>");
            out.println("<h3>✓ 실행 완료</h3>");
            out.println("<p>실제 소요 시간: <strong>" + duration + " ms</strong> (" + String.format("%.2f", duration/1000.0) + " 초)</p>");
            out.println("<p>조회된 행 수: <strong>" + rowCount + "</strong></p>");
            out.println("<p>연결 타입: <strong>DriverManager (DatabaseUtil)</strong></p>");
            out.println("<p>JDBC URL: <strong>jdbc:postgresql://10.10.52.77:5433/test_apm</strong></p>");
            out.println("<p><strong>중요:</strong> executeQuery() + ResultSet fetch 사용으로 APM 모니터링 가능</p>");
            out.println("</div>");
            out.println("</div>");

        } catch (NumberFormatException e) {
            out.println("<div class='sql-box'>");
            out.println("<div class='error'>");
            out.println("<h3>× 파라미터 오류</h3>");
            out.println("<p>seconds 파라미터는 숫자여야 합니다.</p>");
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
    } else {
        out.println("<div class='sql-box'>");
        out.println("<h2>사용 방법</h2>");
        out.println("<p>위의 버튼을 클릭하거나, URL에 <code>?seconds=숫자</code>를 추가하여 SQL 실행 시간을 지정하세요.</p>");
        out.println("<p>예시:</p>");
        out.println("<ul>");
        out.println("<li><code>slow-sql.jsp?seconds=5</code> - 5초 대기</li>");
        out.println("<li><code>slow-sql.jsp?seconds=10</code> - 10초 대기</li>");
        out.println("<li><code>slow-sql.jsp?seconds=15</code> - 15초 대기</li>");
        out.println("</ul>");
        out.println("<p><strong>주의:</strong> 최소 1초, 최대 60초까지 설정 가능합니다.</p>");
        out.println("</div>");
    }
%>

    <div class="sql-box">
        <h2>테크니컬 정보</h2>
        <ul>
            <li><strong>SQL 쿼리:</strong> orders와 users 테이블 JOIN + <code>pg_sleep(?)</code></li>
            <li><strong>실행 방식:</strong> <code>executeQuery()</code> + ResultSet 페치</li>
            <li><strong>연결 방식:</strong> DriverManager (DatabaseUtil.getConnection())</li>
            <li><strong>Database:</strong> PostgreSQL 5433/test_apm</li>
            <li><strong>User:</strong> apmuser</li>
        </ul>
        <p><strong>APM 모니터링 원리:</strong> 단순히 <code>SELECT pg_sleep(?)</code>만 실행하면 ResultSet 페치가 없어서 APM에서 SQL이 추적되지 않습니다.
        실제 테이블을 조회하고 ResultSet을 읽어야 APM 솔루션이 SQL을 정상적으로 추적합니다.</p>
        <p>이 페이지는 OrderServlet과 동일한 방식 (executeQuery + ResultSet fetch)을 사용하므로 SQL이 정상 추적됩니다.</p>
    </div>
</div>
</body>
</html>
