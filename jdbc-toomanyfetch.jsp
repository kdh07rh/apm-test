<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.example.apm.util.DatabaseUtil" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JDBC Too Many Fetch Test - APM</title>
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
            background: #fd7e14;
            color: white;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
        }
        .buttons a:hover {
            background: #e8590c;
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
    <h1>JDBC Too Many Fetch Test</h1>
    <p>이 페이지는 의도적으로 대량의 데이터를 fetch하여 APM 모니터링에서 감지되도록 합니다.</p>
    <p><strong>XM_JDBC_TOOMANYFETCH 알람이 발생합니다!</strong></p>

    <nav>
        <a href="index.jsp">Home</a> |
        <a href="slow-tests.jsp">지연 테스트</a> |
        <a href="users">Users</a> |
        <a href="orders">Orders</a> |
        <a href="jdbc-toomanyfetch.jsp">JDBC TooManyFetch</a>
    </nav>

    <div class="warning-box">
        <h3>⚠️ 주의사항</h3>
        <p>아래 버튼을 클릭하면 대량의 데이터를 fetch하여 성능 저하를 시뮬레이션합니다.</p>
        <p>APM 모니터링 솔루션에서 <strong>XM_JDBC_TOOMANYFETCH</strong>를 확인할 수 있습니다.</p>
        <p><strong style="color: #dc3545;">현재 APM 설정에서 fetch 제한이 활성화되어 있어, 일정 행 수 이상 fetch 시 XmFetchWarning 예외가 발생합니다.</strong></p>
        <p>예외가 발생하면 페이지에서 정상적으로 처리되어 결과가 표시됩니다.</p>
    </div>

    <div class="sql-box">
        <h2>Fetch 크기 선택</h2>
        <p>다양한 크기의 데이터를 fetch하여 성능 영향을 측정할 수 있습니다.</p>

        <h3>1. 소량 Fetch (1,000 rows)</h3>
        <p>기준선 - 정상적인 fetch 크기</p>
        <div class="buttons">
            <a href="jdbc-toomanyfetch.jsp?rows=1000">1,000 rows Fetch</a>
        </div>

        <h3>2. 중간 Fetch (5,000 rows)</h3>
        <p>약간 많은 데이터 - 성능 저하 시작</p>
        <div class="buttons">
            <a href="jdbc-toomanyfetch.jsp?rows=5000">5,000 rows Fetch</a>
        </div>

        <h3>3. 대량 Fetch (10,000 rows)</h3>
        <p>많은 데이터 - 명확한 성능 저하</p>
        <div class="buttons">
            <a href="jdbc-toomanyfetch.jsp?rows=10000">10,000 rows Fetch</a>
        </div>

        <h3>4. 초대량 Fetch (50,000 rows)</h3>
        <p>과도한 데이터 - 심각한 성능 저하</p>
        <div class="buttons">
            <a href="jdbc-toomanyfetch.jsp?rows=50000">50,000 rows Fetch</a>
        </div>

        <h3>5. 극대량 Fetch (100,000 rows)</h3>
        <p>매우 과도한 데이터 - XM_JDBC_TOOMANYFETCH 확실히 발생</p>
        <div class="buttons">
            <a href="jdbc-toomanyfetch.jsp?rows=100000">100,000 rows Fetch</a>
        </div>
    </div>

<%
    String rowsParam = request.getParameter("rows");
    if (rowsParam != null && !rowsParam.isEmpty()) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            int targetRows = Integer.parseInt(rowsParam);
            if (targetRows < 1) targetRows = 1000;
            if (targetRows > 200000) targetRows = 200000;

            long startTime = System.currentTimeMillis();

            out.println("<div class='sql-box'>");
            out.println("<h2>대량 Fetch 실행 중...</h2>");
            out.println("<p><strong>Target Rows:</strong> " + String.format("%,d", targetRows) + "</p>");

            // DatabaseUtil을 통한 DriverManager 기반 연결 (APM 모니터링 가능)
            conn = DatabaseUtil.getConnection();

            // information_schema.columns는 충분히 많은 행을 가진 시스템 테이블
            // LIMIT을 사용하되, 실제로 모든 데이터를 fetch
            String sql = "SELECT * FROM information_schema.columns LIMIT ?";

            out.println("<p><strong>SQL:</strong> <code>" + sql + "</code></p>");
            out.println("<p><strong>Parameter:</strong> " + String.format("%,d", targetRows) + "</p>");

            ps = conn.prepareStatement(sql);
            ps.setInt(1, targetRows);

            // Fetch 시작
            long queryStartTime = System.currentTimeMillis();
            rs = ps.executeQuery();
            long queryEndTime = System.currentTimeMillis();

            out.println("<p>쿼리 실행 시간: <strong>" + (queryEndTime - queryStartTime) + " ms</strong></p>");
            out.println("<p>데이터 Fetch 중...</p>");

            // ResultSet metadata 가져오기
            ResultSetMetaData metaData = rs.getMetaData();
            int columnCount = metaData.getColumnCount();

            out.println("<p>컬럼 수: <strong>" + columnCount + "</strong></p>");

            // 모든 행을 fetch하고 실제로 데이터를 읽음 (APM이 추적하도록)
            int rowsFetched = 0;
            long totalDataSize = 0;
            boolean xmFetchWarningOccurred = false;
            String warningMessage = "";

            long fetchStartTime = System.currentTimeMillis();

            try {
                while (rs.next()) {
                    rowsFetched++;

                    // 모든 컬럼의 데이터를 실제로 읽어야 APM이 정확히 추적함
                    for (int i = 1; i <= columnCount; i++) {
                        String value = rs.getString(i);
                        if (value != null) {
                            totalDataSize += value.length();
                        }
                    }

                    // 진행 상황 표시 (매 10,000 행마다)
                    if (rowsFetched % 10000 == 0) {
                        out.println("<p style='color: #6c757d;'>Fetched " + String.format("%,d", rowsFetched) + " rows...</p>");
                        out.flush();
                    }
                }
            } catch (Throwable e) {
                // APM이 XmFetchWarning 예외를 던지는 경우 (ServletException으로 감싸질 수 있음)
                String exceptionName = e.getClass().getName();
                String message = e.getMessage();

                if (exceptionName.contains("XmFetchWarning") ||
                    (message != null && message.contains("XmFetchWarning")) ||
                    (message != null && message.contains("Too many fetch"))) {
                    xmFetchWarningOccurred = true;
                    warningMessage = message;
                    out.println("<p style='color: #fd7e14; font-weight: bold;'>⚠️ APM이 대량 Fetch를 감지했습니다!</p>");
                    out.println("<p style='color: #6c757d;'>현재까지 Fetched " + String.format("%,d", rowsFetched) + " rows (APM 경고 발생으로 중단됨)</p>");
                } else {
                    // 다른 예외는 SQLException으로 다시 던짐
                    if (e instanceof SQLException) {
                        throw (SQLException) e;
                    } else {
                        throw new SQLException(e);
                    }
                }
            }

            long fetchEndTime = System.currentTimeMillis();
            long totalDuration = System.currentTimeMillis() - startTime;
            long fetchDuration = fetchEndTime - fetchStartTime;

            if (xmFetchWarningOccurred) {
                out.println("<div class='error'>");
                out.println("<h3>✓ XM_JDBC_TOOMANYFETCH 알람 발생 (성공!)</h3>");
            } else {
                out.println("<div class='result'>");
                out.println("<h3>✓ Fetch 완료</h3>");
            }

            out.println("<p><strong>총 Fetch 행 수:</strong> " + String.format("%,d", rowsFetched) + " rows</p>");
            out.println("<p><strong>총 데이터 크기:</strong> " + String.format("%,d", totalDataSize) + " bytes (~" + String.format("%.2f", totalDataSize / 1024.0 / 1024.0) + " MB)</p>");
            out.println("<p><strong>Fetch 소요 시간:</strong> " + fetchDuration + " ms</p>");
            out.println("<p><strong>전체 소요 시간:</strong> " + totalDuration + " ms</p>");
            out.println("<p><strong>평균 속도:</strong> " + String.format("%,d", rowsFetched * 1000 / Math.max(fetchDuration, 1)) + " rows/sec</p>");

            // APM 모니터링을 위한 추가 정보
            out.println("<p><strong>APM 추적 정보:</strong></p>");
            out.println("<ul>");
            out.println("<li>연결 방식: DriverManager (DatabaseUtil)</li>");
            out.println("<li>총 Fetch 횟수: " + String.format("%,d", rowsFetched) + "</li>");
            out.println("<li>데이터 크기: " + String.format("%.2f", totalDataSize / 1024.0 / 1024.0) + " MB</li>");
            out.println("<li>컬럼 수: " + columnCount + "</li>");

            // 성능 경고
            if (xmFetchWarningOccurred) {
                out.println("<li style='color: #dc3545; font-weight: bold;'>🎯 XM_JDBC_TOOMANYFETCH - APM이 과도한 fetch를 감지하고 예외를 발생시켰습니다!</li>");
                out.println("<li style='color: #2f9e44; font-weight: bold;'>✓ 모니터링 솔루션이 정상 작동 중입니다.</li>");
            } else if (rowsFetched >= 50000) {
                out.println("<li style='color: #dc3545; font-weight: bold;'>⚠️ XM_JDBC_TOOMANYFETCH - 과도한 fetch 발생!</li>");
            } else if (rowsFetched >= 10000) {
                out.println("<li style='color: #fd7e14; font-weight: bold;'>⚠️ 많은 데이터 fetch - 성능 저하 가능성</li>");
            }

            out.println("</ul>");
            out.println("</div>");

        } catch (NumberFormatException e) {
            out.println("<div class='error'>");
            out.println("<h3>× 파라미터 오류</h3>");
            out.println("<p>rows 파라미터는 숫자여야 합니다.</p>");
            out.println("</div>");

        } catch (SQLException e) {
            out.println("<div class='error'>");
            out.println("<h3>× SQL 오류</h3>");
            out.println("<p><strong>SQL State:</strong> " + e.getSQLState() + "</p>");
            out.println("<p><strong>Error Code:</strong> " + e.getErrorCode() + "</p>");
            out.println("<p><strong>메시지:</strong> " + e.getMessage() + "</p>");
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

        out.println("</div>");
    }
%>

    <div class="sql-box">
        <h2>테크니컬 정보</h2>
        <ul>
            <li><strong>알람 타입:</strong> XM_JDBC_TOOMANYFETCH</li>
            <li><strong>원인:</strong> 한 번에 너무 많은 데이터를 fetch</li>
            <li><strong>데이터 소스:</strong> information_schema.columns (시스템 테이블)</li>
            <li><strong>연결 방식:</strong> DriverManager (DatabaseUtil.getConnection())</li>
            <li><strong>APM 추적:</strong> ResultSet fetch 횟수 및 데이터 크기 추적</li>
        </ul>

        <h3>성능 영향</h3>
        <ul>
            <li><strong>1,000 rows:</strong> 정상 - 문제 없음</li>
            <li><strong>5,000 rows:</strong> 주의 - 약간의 성능 저하 가능</li>
            <li><strong>10,000 rows:</strong> 경고 - 성능 저하 발생</li>
            <li><strong>50,000 rows:</strong> 위험 - 명확한 XM_JDBC_TOOMANYFETCH</li>
            <li><strong>100,000+ rows:</strong> 심각 - 과도한 fetch, 즉시 최적화 필요</li>
        </ul>

        <h3>해결 방법</h3>
        <ul>
            <li>페이징(Pagination) 구현 - LIMIT/OFFSET 사용</li>
            <li>필요한 컬럼만 SELECT (SELECT * 지양)</li>
            <li>적절한 WHERE 조건으로 데이터 필터링</li>
            <li>Lazy Loading 패턴 적용</li>
            <li>Cursor/Stream 기반 처리 고려</li>
        </ul>

        <p>이 페이지는 실제로 대량의 데이터를 fetch하여 APM 모니터링에서 XM_JDBC_TOOMANYFETCH를 감지할 수 있도록 합니다.</p>
        <p><strong>모니터링 확인:</strong> APM 솔루션의 성능 대시보드에서 fetch 횟수, 데이터 크기, 소요 시간을 확인하세요.</p>
    </div>
</div>
</body>
</html>
