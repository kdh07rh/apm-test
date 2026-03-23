<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Slow Method Test - APM</title>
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
            background: #ae3ec9;
            color: white;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
        }
        .buttons a:hover {
            background: #9c36b5;
        }
    </style>
</head>
<body>
<div class="container">
    <h1>Slow Method Test Page</h1>
    <p>이 페이지는 Thread.sleep()을 사용하여 의도적으로 느린 메서드를 실행합니다.</p>
    <p><strong>애플리케이션 메서드 실행 지연이 발생합니다!</strong></p>

    <nav>
        <a href="index.jsp">Home</a> |
        <a href="users">Users</a> |
        <a href="orders">Orders</a> |
        <a href="slow-sql.jsp">Slow SQL</a> |
        <a href="slow-http.jsp">Slow HTTP</a> |
        <a href="slow-method.jsp">Slow Method</a>
    </nav>

    <div class="buttons">
        <a href="slow-method.jsp?seconds=5">5초 Method 실행</a>
        <a href="slow-method.jsp?seconds=10">10초 Method 실행</a>
        <a href="slow-method.jsp?seconds=15">15초 Method 실행</a>
        <a href="slow-method.jsp?seconds=20">20초 Method 실행</a>
    </div>

<%!
    // 느린 비즈니스 로직을 시뮬레이션하는 메서드
    private long slowBusinessLogic(int seconds) throws InterruptedException {
        long startTime = System.currentTimeMillis();

        // 실제 비즈니스 로직을 시뮬레이션
        // 예: 복잡한 계산, 파일 처리, 데이터 변환 등
        Thread.sleep(seconds * 1000L);

        long endTime = System.currentTimeMillis();
        return endTime - startTime;
    }

    // 복잡한 계산을 시뮬레이션하는 메서드
    private String performComplexCalculation(int iterations) {
        StringBuilder result = new StringBuilder();
        result.append("복잡한 계산 수행 중: ");

        double sum = 0;
        for (int i = 0; i < iterations; i++) {
            sum += Math.sqrt(i) * Math.log(i + 1);
        }

        result.append("결과=").append(String.format("%.2f", sum));
        return result.toString();
    }
%>

<%
    String secondsParam = request.getParameter("seconds");
    if (secondsParam != null && !secondsParam.isEmpty()) {
        try {
            int seconds = Integer.parseInt(secondsParam);
            if (seconds < 1) seconds = 5;
            if (seconds > 60) seconds = 60;

            long overallStart = System.currentTimeMillis();

            out.println("<div class='sql-box'>");
            out.println("<h2>Method 실행 중...</h2>");
            out.println("<p>요청: <strong>" + seconds + "초</strong> 대기</p>");
            out.println("<p>메서드: <code>slowBusinessLogic(" + seconds + ")</code></p>");

            // 느린 비즈니스 로직 실행
            long methodDuration = slowBusinessLogic(seconds);

            // 추가 계산 수행
            String calculationResult = performComplexCalculation(10000);

            long overallEnd = System.currentTimeMillis();
            long totalDuration = overallEnd - overallStart;

            out.println("<div class='result'>");
            out.println("<h3>✓ 실행 완료</h3>");
            out.println("<p>메서드 실행 시간: <strong>" + methodDuration + " ms</strong> (" + String.format("%.2f", methodDuration/1000.0) + " 초)</p>");
            out.println("<p>전체 소요 시간: <strong>" + totalDuration + " ms</strong> (" + String.format("%.2f", totalDuration/1000.0) + " 초)</p>");
            out.println("<p>실행 타입: <strong>Thread.sleep()</strong></p>");
            out.println("<p>추가 작업: <strong>" + calculationResult + "</strong></p>");
            out.println("</div>");
            out.println("</div>");

        } catch (NumberFormatException e) {
            out.println("<div class='sql-box'>");
            out.println("<div class='error'>");
            out.println("<h3>× 파라미터 오류</h3>");
            out.println("<p>seconds 파라미터는 숫자여야 합니다.</p>");
            out.println("</div>");
            out.println("</div>");
        } catch (InterruptedException e) {
            out.println("<div class='sql-box'>");
            out.println("<div class='error'>");
            out.println("<h3>× 실행 오류</h3>");
            out.println("<p>" + e.getMessage() + "</p>");
            out.println("</div>");
            out.println("</div>");
            Thread.currentThread().interrupt();
        }
    } else {
        out.println("<div class='sql-box'>");
        out.println("<h2>사용 방법</h2>");
        out.println("<p>위의 버튼을 클릭하거나, URL에 <code>?seconds=숫자</code>를 추가하여 Method 실행 시간을 지정하세요.</p>");
        out.println("<p>예시:</p>");
        out.println("<ul>");
        out.println("<li><code>slow-method.jsp?seconds=5</code> - 5초 대기</li>");
        out.println("<li><code>slow-method.jsp?seconds=10</code> - 10초 대기</li>");
        out.println("<li><code>slow-method.jsp?seconds=15</code> - 15초 대기</li>");
        out.println("</ul>");
        out.println("<p><strong>주의:</strong> 최소 1초, 최대 60초까지 설정 가능합니다.</p>");
        out.println("</div>");
    }
%>

    <div class="sql-box">
        <h2>테크니컬 정보</h2>
        <ul>
            <li><strong>실행 방식:</strong> Thread.sleep()</li>
            <li><strong>메서드:</strong> slowBusinessLogic(int seconds)</li>
            <li><strong>목적:</strong> 느린 비즈니스 로직 실행 시뮬레이션</li>
            <li><strong>APM 추적:</strong> 메서드 실행 시간이 모니터링됩니다</li>
        </ul>
        <p>이 페이지는 애플리케이션 내부의 느린 메서드 실행을 시뮬레이션합니다.</p>
        <p>실제 환경에서는 복잡한 계산, 파일 I/O, 데이터 변환 등의 작업에서 이런 지연이 발생할 수 있습니다.</p>
    </div>
</div>
</body>
</html>
