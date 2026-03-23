<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JDBC Connection Error Test - APM</title>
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
            flex-wrap: wrap;
        }
        .buttons a {
            padding: 12px 24px;
            background: #dc3545;
            color: white;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
        }
        .buttons a:hover {
            background: #c82333;
        }
        .warning-box {
            background: #fff3cd;
            border: 1px solid #ffc107;
            border-left: 4px solid #ff9800;
            padding: 15px;
            border-radius: 6px;
            margin: 20px 0;
        }
        .warning-box h3 {
            margin-top: 0;
            color: #856404;
        }
    </style>
</head>
<body>
<div class="container">
    <h1>JDBC Connection Error Test</h1>
    <p>이 페이지는 의도적으로 JDBC 연결 실패를 발생시켜 APM 모니터링에서 감지되도록 합니다.</p>
    <p><strong>XM_JDBC_CONNECTION_FAIL 에러가 발생합니다!</strong></p>

    <nav>
        <a href="index.jsp">Home</a> |
        <a href="slow-tests.jsp">지연 테스트</a> |
        <a href="users">Users</a> |
        <a href="orders">Orders</a> |
        <a href="jdbc-error.jsp">JDBC Error</a>
    </nav>

    <div class="warning-box">
        <h3>⚠️ 주의사항</h3>
        <p>아래 버튼을 클릭하면 의도적으로 데이터베이스 연결 실패를 발생시킵니다.</p>
        <p>APM 모니터링 솔루션에서 <strong>XM_JDBC_CONNECTION_FAIL</strong> 또는 <strong>SQLException</strong>을 확인할 수 있습니다.</p>
    </div>

    <div class="sql-box">
        <h2>연결 실패 시나리오 선택</h2>
        <p>다양한 JDBC 연결 실패 시나리오를 테스트할 수 있습니다.</p>

        <h3>1. 잘못된 호스트</h3>
        <p>존재하지 않는 DB 호스트로 연결 시도</p>
        <div class="buttons">
            <a href="jdbc-error.jsp?type=wrong-host">Wrong Host 실행</a>
        </div>

        <h3>2. 잘못된 포트</h3>
        <p>잘못된 포트 번호로 연결 시도</p>
        <div class="buttons">
            <a href="jdbc-error.jsp?type=wrong-port">Wrong Port 실행</a>
        </div>

        <h3>3. 잘못된 데이터베이스</h3>
        <p>존재하지 않는 데이터베이스로 연결 시도</p>
        <div class="buttons">
            <a href="jdbc-error.jsp?type=wrong-database">Wrong Database 실행</a>
        </div>

        <h3>4. 잘못된 계정 정보</h3>
        <p>틀린 사용자명/비밀번호로 연결 시도</p>
        <div class="buttons">
            <a href="jdbc-error.jsp?type=wrong-credentials">Wrong Credentials 실행</a>
        </div>

        <h3>5. 모든 시나리오 순차 실행</h3>
        <p>모든 연결 실패 시나리오를 차례대로 실행</p>
        <div class="buttons">
            <a href="jdbc-error.jsp?type=all">All Scenarios 실행</a>
        </div>
    </div>

<%
    String errorType = request.getParameter("type");
    if (errorType != null && !errorType.isEmpty()) {
        out.println("<div class='sql-box'>");
        out.println("<h2>JDBC 연결 실패 테스트 실행 중...</h2>");

        if ("all".equals(errorType)) {
            // 모든 시나리오 실행
            String[] types = {"wrong-host", "wrong-port", "wrong-database", "wrong-credentials"};
            String[] typeNames = {"잘못된 호스트", "잘못된 포트", "잘못된 데이터베이스", "잘못된 계정"};

            for (int i = 0; i < types.length; i++) {
                out.println("<h3>" + (i+1) + ". " + typeNames[i] + "</h3>");
                executeConnectionError(types[i], out);
            }
        } else {
            // 단일 시나리오 실행
            executeConnectionError(errorType, out);
        }

        out.println("</div>");
    }
%>

<%!
    private void executeConnectionError(String errorType, javax.servlet.jsp.JspWriter out) throws java.io.IOException {
        String url = "";
        String username = "apmuser";
        String password = "Apm1234!";
        String errorDescription = "";

        long startTime = System.currentTimeMillis();

        switch (errorType) {
            case "wrong-host":
                url = "jdbc:postgresql://nonexistent-host-123456.com:5433/test_apm";
                errorDescription = "존재하지 않는 호스트로 연결 시도";
                break;
            case "wrong-port":
                url = "jdbc:postgresql://10.10.52.77:9999/test_apm";
                errorDescription = "잘못된 포트로 연결 시도";
                break;
            case "wrong-database":
                url = "jdbc:postgresql://10.10.52.77:5433/nonexistent_database_xyz";
                errorDescription = "존재하지 않는 데이터베이스로 연결 시도";
                break;
            case "wrong-credentials":
                url = "jdbc:postgresql://10.10.52.77:5433/test_apm";
                username = "wrong_user";
                password = "wrong_password";
                errorDescription = "잘못된 사용자명/비밀번호로 연결 시도";
                break;
            default:
                url = "jdbc:postgresql://10.10.52.77:5433/test_apm";
                errorDescription = "알 수 없는 시나리오";
        }

        out.println("<p><strong>시나리오:</strong> " + errorDescription + "</p>");
        out.println("<p><strong>JDBC URL:</strong> <code>" + url + "</code></p>");
        out.println("<p><strong>Username:</strong> <code>" + username + "</code></p>");

        Connection conn = null;
        try {
            // JDBC 드라이버 로드
            Class.forName("org.postgresql.Driver");

            out.println("<p>연결 시도 중...</p>");

            // 의도적으로 실패하는 연결 시도
            conn = DriverManager.getConnection(url, username, password);

            // 이 코드는 실행되지 않아야 함
            out.println("<div class='result'>");
            out.println("<h3>⚠️ 예상치 못한 성공</h3>");
            out.println("<p>연결이 성공했습니다. 이는 예상하지 못한 결과입니다.</p>");
            out.println("</div>");

        } catch (ClassNotFoundException e) {
            long duration = System.currentTimeMillis() - startTime;
            out.println("<div class='error'>");
            out.println("<h3>✗ JDBC 드라이버 오류</h3>");
            out.println("<p><strong>소요 시간:</strong> " + duration + " ms</p>");
            out.println("<p><strong>오류 타입:</strong> ClassNotFoundException</p>");
            out.println("<p><strong>메시지:</strong> " + e.getMessage() + "</p>");
            out.println("</div>");
            e.printStackTrace();

        } catch (SQLException e) {
            long duration = System.currentTimeMillis() - startTime;
            out.println("<div class='error'>");
            out.println("<h3>✗ JDBC 연결 실패 (XM_JDBC_CONNECTION_FAIL)</h3>");
            out.println("<p><strong>소요 시간:</strong> " + duration + " ms</p>");
            out.println("<p><strong>오류 타입:</strong> SQLException</p>");
            out.println("<p><strong>SQL State:</strong> " + e.getSQLState() + "</p>");
            out.println("<p><strong>Error Code:</strong> " + e.getErrorCode() + "</p>");
            out.println("<p><strong>메시지:</strong> " + e.getMessage() + "</p>");

            // APM 모니터링을 위한 추가 정보
            out.println("<p><strong>APM 추적 정보:</strong></p>");
            out.println("<ul>");
            out.println("<li>JDBC URL: <code>" + url + "</code></li>");
            out.println("<li>에러 시나리오: " + errorDescription + "</li>");
            out.println("<li>Exception Class: " + e.getClass().getName() + "</li>");
            out.println("</ul>");
            out.println("</div>");

            // 스택트레이스를 서버 로그에 출력 (APM에서 캡처됨)
            e.printStackTrace();

        } finally {
            if (conn != null) {
                try {
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
%>

    <div class="sql-box">
        <h2>테크니컬 정보</h2>
        <ul>
            <li><strong>에러 타입:</strong> XM_JDBC_CONNECTION_FAIL</li>
            <li><strong>Exception:</strong> java.sql.SQLException</li>
            <li><strong>JDBC 드라이버:</strong> org.postgresql.Driver</li>
            <li><strong>APM 추적:</strong> SQLException이 발생하여 모니터링 솔루션에서 감지됨</li>
        </ul>

        <h3>발생 가능한 에러 코드</h3>
        <ul>
            <li><strong>Wrong Host:</strong> Connection refused / UnknownHostException</li>
            <li><strong>Wrong Port:</strong> Connection refused</li>
            <li><strong>Wrong Database:</strong> FATAL: database does not exist</li>
            <li><strong>Wrong Credentials:</strong> FATAL: password authentication failed</li>
        </ul>

        <p>이 페이지는 실제 JDBC 연결 실패를 발생시켜 APM 모니터링에서 데이터베이스 연결 오류를 추적할 수 있도록 합니다.</p>
        <p><strong>모니터링 확인:</strong> APM 솔루션의 에러 대시보드에서 SQLException 및 XM_JDBC_CONNECTION_FAIL을 확인하세요.</p>
    </div>
</div>
</body>
</html>
