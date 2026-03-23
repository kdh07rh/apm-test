package com.example.apm.servlet;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.PrintWriter;
import java.net.HttpURLConnection;
import java.net.URL;

public class ExternalCallServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String target = request.getParameter("target");
        String action = request.getPathInfo();

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try {
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>External API Call Test - APM Test</title>");
            out.println("<link rel='stylesheet' href='../css/style.css'>");
            out.println("</head>");
            out.println("<body>");
            out.println("<div class='container'>");
            out.println("<h1>External API Call Test</h1>");
            out.println("<nav><a href='../index.jsp'>Home</a> | <a href='../users'>Users</a> | <a href='../orders'>Orders</a> | <a href='test'>External Call</a> | <a href='../error/test'>Error Test</a></nav>");

            if (action != null && action.equals("/call")) {
                // 외부 API 호출 실행
                performExternalCall(target, out);
            } else {
                // 외부 호출 테스트 폼 표시
                displayTestForm(out);
            }

            out.println("</div>");
            out.println("</body>");
            out.println("</html>");

        } finally {
            out.close();
        }
    }

    private void displayTestForm(PrintWriter out) {
        out.println("<div class='info-box'>");
        out.println("<h2>외부 API 호출 테스트</h2>");
        out.println("<p>다양한 외부 API를 호출하여 네트워크 성능 및 외부 연동을 테스트합니다.</p>");
        out.println("</div>");

        out.println("<div class='card-container'>");

        // 공개 API 테스트
        out.println("<div class='card'>");
        out.println("<h3>공개 API 호출</h3>");
        out.println("<p>JSONPlaceholder API 호출</p>");
        out.println("<a href='call?target=jsonplaceholder' class='button'>호출 테스트</a>");
        out.println("</div>");

        // HTTP 상태 코드 테스트
        out.println("<div class='card'>");
        out.println("<h3>HTTP 상태 코드</h3>");
        out.println("<p>HTTPBin API로 상태 코드 테스트</p>");
        out.println("<a href='call?target=httpbin' class='button'>호출 테스트</a>");
        out.println("</div>");

        // 지연 테스트
        out.println("<div class='card'>");
        out.println("<h3>지연 응답 테스트</h3>");
        out.println("<p>3초 지연된 응답 테스트</p>");
        out.println("<a href='call?target=delay' class='button'>호출 테스트</a>");
        out.println("</div>");

        // 내부 API 호출
        out.println("<div class='card'>");
        out.println("<h3>내부 API 호출</h3>");
        out.println("<p>자체 API 엔드포인트 호출</p>");
        out.println("<a href='call?target=internal' class='button'>호출 테스트</a>");
        out.println("</div>");

        out.println("</div>");

        // 사용 가능한 타겟 목록
        out.println("<div class='api-list'>");
        out.println("<h3>사용 가능한 외부 호출 타겟</h3>");
        out.println("<ul>");
        out.println("<li><code>jsonplaceholder</code> - JSONPlaceholder API (공개 REST API)</li>");
        out.println("<li><code>httpbin</code> - HTTPBin API (HTTP 테스트 서비스)</li>");
        out.println("<li><code>delay</code> - 지연 응답 테스트 (3초)</li>");
        out.println("<li><code>internal</code> - 내부 API 호출 테스트</li>");
        out.println("</ul>");
        out.println("</div>");
    }

    private void performExternalCall(String target, PrintWriter out) {
        long startTime = System.currentTimeMillis();
        String apiUrl = "";
        String result = "";
        int statusCode = 0;

        try {
            // 타겟에 따라 URL 설정
            if ("jsonplaceholder".equals(target)) {
                apiUrl = "https://jsonplaceholder.typicode.com/posts/1";
            } else if ("httpbin".equals(target)) {
                apiUrl = "https://httpbin.org/status/200";
            } else if ("delay".equals(target)) {
                apiUrl = "https://httpbin.org/delay/3";
            } else if ("internal".equals(target)) {
                apiUrl = "http://10.10.52.76:8090/apm-test/api/stats";
            } else {
                apiUrl = "https://jsonplaceholder.typicode.com/posts/1";
            }

            out.println("<div class='info-box'>");
            out.println("<h2>외부 API 호출 실행 중...</h2>");
            out.println("<p><strong>Target:</strong> " + (target != null ? target : "default") + "</p>");
            out.println("<p><strong>URL:</strong> " + apiUrl + "</p>");
            out.println("</div>");

            // HTTP 연결 및 호출
            URL url = new URL(apiUrl);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(10000); // 10초
            conn.setReadTimeout(10000);
            conn.setRequestProperty("User-Agent", "APM-Test-Application");

            statusCode = conn.getResponseCode();
            long responseTime = System.currentTimeMillis() - startTime;

            // 응답 읽기
            BufferedReader in;
            if (statusCode >= 200 && statusCode < 300) {
                in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
            } else {
                in = new BufferedReader(new InputStreamReader(conn.getErrorStream()));
            }

            StringBuilder response = new StringBuilder();
            String inputLine;
            int lineCount = 0;

            while ((inputLine = in.readLine()) != null && lineCount < 20) {
                response.append(inputLine).append("\n");
                lineCount++;
            }
            in.close();

            result = response.toString();

            // 성공 결과 표시
            out.println("<div class='info-box' style='background: #d4edda; border-left-color: #28a745;'>");
            out.println("<h2>✓ 호출 성공</h2>");
            out.println("<p><strong>HTTP Status:</strong> " + statusCode + "</p>");
            out.println("<p><strong>Response Time:</strong> " + responseTime + " ms</p>");
            out.println("<p><strong>URL:</strong> " + apiUrl + "</p>");
            out.println("</div>");

            out.println("<div class='info-box'>");
            out.println("<h3>응답 내용 (최대 20줄)</h3>");
            out.println("<pre style='background: #f4f4f4; padding: 15px; border-radius: 5px; overflow-x: auto;'>");
            out.println(escapeHtml(result));
            out.println("</pre>");
            out.println("</div>");

        } catch (Exception e) {
            long errorTime = System.currentTimeMillis() - startTime;

            out.println("<div class='error'>");
            out.println("<h2>✗ 호출 실패</h2>");
            out.println("<p><strong>Error:</strong> " + e.getClass().getSimpleName() + "</p>");
            out.println("<p><strong>Message:</strong> " + e.getMessage() + "</p>");
            out.println("<p><strong>Time:</strong> " + errorTime + " ms</p>");
            out.println("<p><strong>URL:</strong> " + apiUrl + "</p>");
            out.println("</div>");

            out.println("<div class='info-box'>");
            out.println("<h3>Stack Trace</h3>");
            out.println("<pre style='background: #f4f4f4; padding: 15px; border-radius: 5px; overflow-x: auto;'>");
            e.printStackTrace(out);
            out.println("</pre>");
            out.println("</div>");
        }

        out.println("<div style='margin-top: 20px;'>");
        out.println("<a href='test' class='button'>다시 테스트</a>");
        out.println("<a href='../index.jsp' class='button' style='background: #6c757d;'>홈으로</a>");
        out.println("</div>");
    }

    private String escapeHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#x27;");
    }
}
