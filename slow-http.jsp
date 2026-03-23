<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.net.*" %>
<%@ page import="java.io.*" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Slow HTTP Test - APM</title>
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
            background: #f59f00;
            color: white;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
        }
        .buttons a:hover {
            background: #e67700;
        }
    </style>
</head>
<body>
<div class="container">
    <h1>Slow HTTP Test Page</h1>
    <p>이 페이지는 외부 HTTP 호출을 통해 의도적으로 느린 응답을 발생시킵니다.</p>
    <p><strong>외부 API 호출로 지연이 발생합니다!</strong></p>

    <nav>
        <a href="index.jsp">Home</a> |
        <a href="users">Users</a> |
        <a href="orders">Orders</a> |
        <a href="slow-sql.jsp">Slow SQL</a> |
        <a href="slow-http.jsp">Slow HTTP</a> |
        <a href="slow-method.jsp">Slow Method</a>
    </nav>

    <div class="sql-box" style="margin-top: 20px;">
        <h2>내부 URL 호출 (Internal)</h2>
        <p>내부 SlowExternalServlet을 호출합니다.</p>
        <p><strong>Target:</strong> <code>http://10.10.52.77:8090/apm-test/ext/slow?ms=...</code></p>
        <div class="buttons">
            <a href="slow-http.jsp?seconds=5&type=internal">5초</a>
            <a href="slow-http.jsp?seconds=10&type=internal">10초</a>
            <a href="slow-http.jsp?seconds=15&type=internal">15초</a>
            <a href="slow-http.jsp?seconds=20&type=internal">20초</a>
        </div>
    </div>

    <div class="sql-box" style="margin-top: 20px; background: #fff4e6; border-color: #ffd43b;">
        <h2>외부 API 호출 (External)</h2>
        <p>실제 외부 API (httpbin.org)를 호출합니다.</p>
        <p><strong>Target:</strong> <code>https://httpbin.org/delay/{seconds}</code></p>
        <div class="buttons">
            <a href="slow-http.jsp?seconds=5&type=external">5초</a>
            <a href="slow-http.jsp?seconds=10&type=external">10초</a>
            <a href="slow-http.jsp?seconds=15&type=external">15초</a>
            <a href="slow-http.jsp?seconds=20&type=external">20초</a>
        </div>
    </div>

<%
    String secondsParam = request.getParameter("seconds");
    String typeParam = request.getParameter("type");
    if (secondsParam != null && !secondsParam.isEmpty()) {
        try {
            int seconds = Integer.parseInt(secondsParam);
            if (seconds < 1) seconds = 5;
            if (seconds > 60) seconds = 60;

            String callType = (typeParam != null && typeParam.equals("external")) ? "external" : "internal";

            long startTime = System.currentTimeMillis();

            out.println("<div class='sql-box'>");
            out.println("<h2>HTTP 호출 실행 중...</h2>");
            out.println("<p>요청: <strong>" + seconds + "초</strong> 대기</p>");
            out.println("<p>호출 타입: <strong>" + callType.toUpperCase() + "</strong></p>");

            // URL 결정: internal 또는 external
            String targetUrl;
            if (callType.equals("external")) {
                // 외부 실제 API 호출
                targetUrl = "https://httpbin.org/delay/" + seconds;
            } else {
                // 내부 SlowExternalServlet 호출
                targetUrl = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() +
                           request.getContextPath() + "/ext/slow?ms=" + (seconds * 1000);
            }

            out.println("<p><strong>Target URL:</strong> <code>" + targetUrl + "</code></p>");

            HttpURLConnection connection = null;
            try {
                URL url = new URL(targetUrl);
                connection = (HttpURLConnection) url.openConnection();
                connection.setRequestMethod("GET");
                connection.setConnectTimeout((seconds + 5) * 1000);
                connection.setReadTimeout((seconds + 5) * 1000);
                connection.setRequestProperty("User-Agent", "slow-http.jsp");

                int responseCode = connection.getResponseCode();

                BufferedReader in = new BufferedReader(new InputStreamReader(connection.getInputStream()));
                StringBuilder responseBody = new StringBuilder();
                String inputLine;
                while ((inputLine = in.readLine()) != null) {
                    responseBody.append(inputLine);
                }
                in.close();

                long endTime = System.currentTimeMillis();
                long duration = endTime - startTime;

                out.println("<div class='result'>");
                out.println("<h3>✓ 실행 완료</h3>");
                out.println("<p>HTTP 상태 코드: <strong>" + responseCode + "</strong></p>");
                out.println("<p>실제 소요 시간: <strong>" + duration + " ms</strong> (" + String.format("%.2f", duration/1000.0) + " 초)</p>");
                out.println("<p>호출 방식: <strong>HttpURLConnection</strong></p>");
                out.println("<p>호출 대상: <strong>" + callType.toUpperCase() + "</strong></p>");
                out.println("<p>Target URL: <code>" + targetUrl + "</code></p>");
                String responsePreview = responseBody.toString();
                if (responsePreview.length() > 200) {
                    responsePreview = responsePreview.substring(0, 200) + "...";
                }
                out.println("<p>응답 내용 (일부): <code>" + responsePreview + "</code></p>");
                out.println("</div>");

            } catch (IOException e) {
                long endTime = System.currentTimeMillis();
                long duration = endTime - startTime;

                out.println("<div class='error'>");
                out.println("<h3>× HTTP 호출 오류</h3>");
                out.println("<p>소요 시간: <strong>" + duration + " ms</strong></p>");
                out.println("<p>" + e.getMessage() + "</p>");
                out.println("</div>");
                e.printStackTrace();
            } finally {
                if (connection != null) {
                    connection.disconnect();
                }
            }
            out.println("</div>");

        } catch (NumberFormatException e) {
            out.println("<div class='sql-box'>");
            out.println("<div class='error'>");
            out.println("<h3>× 파라미터 오류</h3>");
            out.println("<p>seconds 파라미터는 숫자여야 합니다.</p>");
            out.println("</div>");
            out.println("</div>");
        }
    } else {
        out.println("<div class='sql-box'>");
        out.println("<h2>사용 방법</h2>");
        out.println("<p>위의 버튼을 클릭하여 HTTP 호출을 실행하세요.</p>");
        out.println("<p>또는 URL 파라미터를 사용하세요:</p>");
        out.println("<ul>");
        out.println("<li><code>slow-http.jsp?seconds=5&type=internal</code> - 내부 URL 5초</li>");
        out.println("<li><code>slow-http.jsp?seconds=10&type=external</code> - 외부 API 10초</li>");
        out.println("</ul>");
        out.println("<p><strong>주의:</strong> 최소 1초, 최대 60초까지 설정 가능합니다.</p>");
        out.println("<p><strong>type 파라미터:</strong> internal (내부 URL) 또는 external (외부 API)</p>");
        out.println("</div>");
    }
%>

    <div class="sql-box">
        <h2>테크니컬 정보</h2>

        <h3>내부 URL (Internal)</h3>
        <ul>
            <li><strong>호출 방식:</strong> HttpURLConnection</li>
            <li><strong>Target:</strong> http://10.10.52.77:8090/apm-test/ext/slow?ms=...</li>
            <li><strong>Servlet:</strong> SlowExternalServlet</li>
            <li><strong>APM 추적:</strong> 내부 HTTP 호출 추적</li>
        </ul>

        <h3>외부 API (External)</h3>
        <ul>
            <li><strong>호출 방식:</strong> HttpURLConnection</li>
            <li><strong>Target:</strong> https://httpbin.org/delay/{seconds}</li>
            <li><strong>API:</strong> httpbin.org (실제 외부 API)</li>
            <li><strong>APM 추적:</strong> 외부 API 호출 추적, Target URL 명확히 표시</li>
        </ul>

        <p>이 페이지는 실제 HTTP 요청을 통해 API 호출 시 발생하는 지연을 시뮬레이션합니다.</p>
        <p><strong>APM 솔루션에서 Target URL 확인:</strong> 외부 API 모드를 사용하면 <code>https://httpbin.org/delay/5</code> 같은 명확한 URL을 볼 수 있습니다.</p>
    </div>
</div>
</body>
</html>
