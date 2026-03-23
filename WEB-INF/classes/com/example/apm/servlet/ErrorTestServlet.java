package com.example.apm.servlet;

import com.example.apm.util.DatabaseUtil;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Statement;

public class ErrorTestServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String errorType = request.getParameter("type");
        String action = request.getPathInfo();

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<!DOCTYPE html>");
        out.println("<html>");
        out.println("<head>");
        out.println("<title>Error Test - APM Test</title>");
        out.println("<link rel='stylesheet' href='../css/style.css'>");
        out.println("</head>");
        out.println("<body>");
        out.println("<div class='container'>");
        out.println("<h1>Error Generation Test</h1>");
        out.println("<nav><a href='../index.jsp'>Home</a> | <a href='../users'>Users</a> | <a href='../orders'>Orders</a> | <a href='../external/test'>External Call</a> | <a href='test'>Error Test</a></nav>");

        if (action != null && action.equals("/generate")) {
            // 에러 발생 - APM이 잡을 수 있도록 에러를 throw
            generateError(errorType, out, response);
        } else {
            // 에러 테스트 폼 표시
            displayErrorTestForm(out);
            out.println("</div>");
            out.println("</body>");
            out.println("</html>");
        }
    }

    private void displayErrorTestForm(PrintWriter out) {
        out.println("<div class='info-box' style='background: #fff3cd; border-left-color: #ffc107;'>");
        out.println("<h2>⚠️ APM 에러 발생 테스트</h2>");
        out.println("<p>APM 에러 추적 기능을 테스트하기 위한 6가지 특정 예외 타입을 발생시킵니다.</p>");
        out.println("<p><strong>주의:</strong> 이 기능은 테스트 목적으로만 사용하세요.</p>");
        out.println("</div>");

        out.println("<div class='card-container'>");

        // XM_OUTOFMEMORYERROR
        out.println("<div class='card'>");
        out.println("<h3>XM_OUTOFMEMORYERROR</h3>");
        out.println("<p>메모리 부족 오류 (대량 데이터 생성)</p>");
        out.println("<a href='generate?type=outofmemory' class='button' style='background: #dc3545;'>발생시키기</a>");
        out.println("</div>");

        // XM_SOCKETTIMEOUTEXCEPTION
        out.println("<div class='card'>");
        out.println("<h3>XM_SOCKETTIMEOUTEXCEPTION</h3>");
        out.println("<p>네트워크 타임아웃 오류</p>");
        out.println("<a href='generate?type=sockettimeout' class='button' style='background: #dc3545;'>발생시키기</a>");
        out.println("</div>");

        // XM_SOCKETEXCEPTION
        out.println("<div class='card'>");
        out.println("<h3>XM_SOCKETEXCEPTION</h3>");
        out.println("<p>소켓 연결 오류</p>");
        out.println("<a href='generate?type=socket' class='button' style='background: #dc3545;'>발생시키기</a>");
        out.println("</div>");

        // XM_TXN_PLC
        out.println("<div class='card'>");
        out.println("<h3>XM_TXN_PLC</h3>");
        out.println("<p>트랜잭션 성능 저하/대기</p>");
        out.println("<a href='generate?type=txnplc' class='button' style='background: #dc3545;'>발생시키기</a>");
        out.println("</div>");

        // XM_JDBC_CONNECTION_FAIL
        out.println("<div class='card'>");
        out.println("<h3>XM_JDBC_CONNECTION_FAIL</h3>");
        out.println("<p>DB 연결 실패 오류</p>");
        out.println("<a href='generate?type=jdbcfail' class='button' style='background: #dc3545;'>발생시키기</a>");
        out.println("</div>");

        // XM_JDBC_TOOMANYFETCH
        out.println("<div class='card'>");
        out.println("<h3>XM_JDBC_TOOMANYFETCH</h3>");
        out.println("<p>과도한 데이터 조회</p>");
        out.println("<a href='generate?type=toomanyfetch' class='button' style='background: #dc3545;'>발생시키기</a>");
        out.println("</div>");

        out.println("</div>");

        // 에러 타입 목록
        out.println("<div class='api-list'>");
        out.println("<h3>사용 가능한 에러 타입</h3>");
        out.println("<ul>");
        out.println("<li><code>outofmemory</code> - XM_OUTOFMEMORYERROR: 메모리 소진 오류</li>");
        out.println("<li><code>sockettimeout</code> - XM_SOCKETTIMEOUTEXCEPTION: 소켓 타임아웃</li>");
        out.println("<li><code>socket</code> - XM_SOCKETEXCEPTION: 소켓 연결 오류</li>");
        out.println("<li><code>txnplc</code> - XM_TXN_PLC: 트랜잭션 성능 저하</li>");
        out.println("<li><code>jdbcfail</code> - XM_JDBC_CONNECTION_FAIL: DB 연결 실패</li>");
        out.println("<li><code>toomanyfetch</code> - XM_JDBC_TOOMANYFETCH: 과도한 데이터 조회</li>");
        out.println("</ul>");
        out.println("</div>");
    }

    private void generateError(String errorType, PrintWriter out, HttpServletResponse response)
            throws ServletException, IOException {

        long startTime = System.currentTimeMillis();

        out.println("<div class='error'>");
        out.println("<h2>에러 발생 테스트 실행</h2>");
        out.println("<p><strong>Error Type:</strong> " + errorType + "</p>");
        out.println("<p><strong>Time:</strong> " + new java.util.Date() + "</p>");
        out.println("</div>");

        try {
            if ("outofmemory".equals(errorType)) {
                // XM_OUTOFMEMORYERROR - 메모리 소진
                out.println("<div class='info-box'>");
                out.println("<p>대량의 메모리를 할당하여 OutOfMemoryError를 발생시킵니다...</p>");
                out.println("</div>");
                out.flush();

                java.util.List<byte[]> memoryHog = new java.util.ArrayList<>();
                while (true) {
                    memoryHog.add(new byte[10 * 1024 * 1024]); // 10MB씩 할당
                }

            } else if ("sockettimeout".equals(errorType)) {
                // XM_SOCKETTIMEOUTEXCEPTION - 소켓 타임아웃
                out.println("<div class='info-box'>");
                out.println("<p>네트워크 타임아웃을 발생시킵니다...</p>");
                out.println("</div>");
                out.flush();

                java.net.Socket socket = new java.net.Socket();
                socket.setSoTimeout(1000); // 1초 타임아웃
                socket.connect(new java.net.InetSocketAddress("10.255.255.1", 9999), 1000); // 존재하지 않는 주소

            } else if ("socket".equals(errorType)) {
                // XM_SOCKETEXCEPTION - 소켓 연결 오류
                out.println("<div class='info-box'>");
                out.println("<p>잘못된 소켓 연결로 SocketException을 발생시킵니다...</p>");
                out.println("</div>");
                out.flush();

                java.net.Socket socket = new java.net.Socket("invalid.host.does.not.exist", 80);

            } else if ("txnplc".equals(errorType)) {
                // XM_TXN_PLC - 트랜잭션 성능 저하
                out.println("<div class='info-box'>");
                out.println("<p>트랜잭션 지연을 시뮬레이션합니다 (10초 대기)...</p>");
                out.println("</div>");
                out.flush();

                Connection conn = DatabaseUtil.getConnection();
                conn.setAutoCommit(false);
                Statement stmt = conn.createStatement();

                // 긴 처리 시뮬레이션
                Thread.sleep(10000);

                stmt.executeQuery("SELECT * FROM users");
                conn.commit();

                long endTime = System.currentTimeMillis();
                out.println("<div class='info-box' style='background: #fff3cd;'>");
                out.println("<h3>⚠ 트랜잭션 성능 저하 시뮬레이션 완료</h3>");
                out.println("<p><strong>처리 시간:</strong> " + (endTime - startTime) + " ms</p>");
                out.println("</div>");
                out.println("</div>");
                out.println("</body>");
                out.println("</html>");

            } else if ("jdbcfail".equals(errorType)) {
                // XM_JDBC_CONNECTION_FAIL - DB 연결 실패
                out.println("<div class='info-box'>");
                out.println("<p>잘못된 DB 정보로 연결 실패를 발생시킵니다...</p>");
                out.println("</div>");
                out.flush();

                java.sql.DriverManager.getConnection(
                    "jdbc:postgresql://invalid-host:5432/invalid_db",
                    "invalid_user",
                    "invalid_password"
                );

            } else if ("toomanyfetch".equals(errorType)) {
                // XM_JDBC_TOOMANYFETCH - 과도한 데이터 조회
                out.println("<div class='info-box'>");
                out.println("<p>대량의 데이터를 반복 조회합니다...</p>");
                out.println("</div>");
                out.flush();

                Connection conn = DatabaseUtil.getConnection();
                Statement stmt = conn.createStatement();

                // 과도한 쿼리 실행
                for (int i = 0; i < 100; i++) {
                    stmt.executeQuery("SELECT * FROM users");
                    stmt.executeQuery("SELECT * FROM orders");
                }

                long endTime = System.currentTimeMillis();
                out.println("<div class='info-box' style='background: #fff3cd;'>");
                out.println("<h3>⚠ 과도한 데이터 조회 완료</h3>");
                out.println("<p><strong>실행된 쿼리 수:</strong> 200개</p>");
                out.println("<p><strong>소요 시간:</strong> " + (endTime - startTime) + " ms</p>");
                out.println("</div>");
                out.println("</div>");
                out.println("</body>");
                out.println("</html>");

            } else {
                out.println("<div class='error'>");
                out.println("<h3>알 수 없는 에러 타입</h3>");
                out.println("<p>지원하지 않는 에러 타입입니다: " + errorType + "</p>");
                out.println("</div>");
                out.println("</div>");
                out.println("</body>");
                out.println("</html>");
            }
        } catch (Exception e) {
            // 에러를 ServletException으로 래핑해서 APM이 감지할 수 있도록 throw
            throw new ServletException("Error during test: " + e.getClass().getSimpleName() + " - " + e.getMessage(), e);
        }
    }
}
