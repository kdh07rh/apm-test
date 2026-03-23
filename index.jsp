<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>APM Test Application</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <h1>APM Test Application3</h1>
        <p class="subtitle">Simple Java Web Application for Testing APM with MySQL</p>

        <nav>
            <a href="index.jsp" class="active">Home</a> |
            <a href="slow-tests.jsp">지연 테스트</a> |
            <a href="demo-control.jsp">Latency Controller</a> |
            <a href="tps-test.jsp">TPS 부하 테스트</a> |
            <a href="users">Users</a> |
            <a href="orders">Orders</a> |
            <a href="external/test">External Call</a> |
            <a href="error/test">Error Test</a>
        </nav>

        <div class="card-container">
            <div class="card">
                <h2>User Management</h2>
                <p>View all registered users in the system</p>
                <a href="users" class="button">View Users</a>
            </div>

            <div class="card">
                <h2>Order Management</h2>
                <p>View all orders with customer information</p>
                <a href="orders" class="button">View Orders</a>
            </div>

            <div class="card">
                <h2>API Endpoints</h2>
                <p>RESTful API for data access (JSON)</p>
                <a href="api/" class="button">View APIs</a>
            </div>

            <div class="card">
                <h2>External API Call</h2>
                <p>Test external API calls and network performance</p>
                <a href="external/test" class="button" style="background: #17a2b8;">Test External Call</a>
            </div>

            <div class="card">
                <h2>Error Generation</h2>
                <p>Generate various errors for APM testing</p>
                <a href="error/test" class="button" style="background: #ffc107;">Test Errors</a>
            </div>

            <div class="card">
                <h2>Latency Demo Console</h2>
                <p>Control `/demo/*` delays (thread/sql/http/mix) from one dashboard</p>
                <a href="demo-control.jsp" class="button" style="background:#6610f2;">Open Controller</a>
            </div>

            <div class="card" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white;">
                <h2 style="color: white;">🚀 지연 테스트 모음</h2>
                <p>SQL, HTTP, Method 지연 테스트를 한 곳에서!</p>
                <a href="slow-tests.jsp" class="button" style="background:white; color:#667eea; font-weight: bold;">테스트 페이지 열기</a>
            </div>

            <div class="card" style="background: linear-gradient(135deg, #2f9e44 0%, #1c7ed6 100%); color: white;">
                <h2 style="color: white;">⚡ SQL 성능 비교</h2>
                <p>동일한 쿼리로 빠른/느린 SQL 비교 테스트</p>
                <a href="sql-test-compare.jsp" class="button" style="background:white; color:#2f9e44; font-weight: bold;">비교 테스트 열기</a>
            </div>

            <div class="card" style="background: linear-gradient(135deg, #e74c3c 0%, #c0392b 100%); color: white;">
                <h2 style="color: white;">🔥 TPS 대량 부하 테스트</h2>
                <p>목표 TPS를 설정하고 대량 트랜잭션을 발생시켜 성능을 측정합니다</p>
                <a href="tps-test.jsp" class="button" style="background:white; color:#e74c3c; font-weight: bold;">부하 테스트 열기</a>
            </div>
        </div>

        <div class="info-box">
            <h3>Application Information</h3>
            <ul>
                <li><strong>Server:</strong> Apache Tomcat 9.0.96</li>
                <li><strong>Port:</strong> 8090</li>
                <li><strong>Database:</strong> MySQL 8.0.43 (test_apm)</li>
                <li><strong>Context Path:</strong> /apm-test</li>
                <li><strong>Java Version:</strong> <%= System.getProperty("java.version") %></li>
                <li><strong>Server Time:</strong> <%= new java.util.Date() %></li>
            </ul>
        </div>

        <div class="api-list">
            <h3>Available Endpoints</h3>
            <ul>
                <li><code>GET /apm-test/users</code> - Display user list (HTML)</li>
                <li><code>GET /apm-test/orders</code> - Display order list (HTML)</li>
                <li><code>GET /apm-test/api/test</code> - Test database connection (JSON)</li>
                <li><code>GET /apm-test/api/users</code> - Get all users (JSON)</li>
                <li><code>GET /apm-test/api/orders</code> - Get all orders (JSON)</li>
                <li><code>GET /apm-test/api/stats</code> - Get statistics (JSON)</li>
                <li><code>GET /apm-test/external/test</code> - External API call test page</li>
                <li><code>GET /apm-test/external/call?target={target}</code> - Execute external API call</li>
                <li><code>GET /apm-test/error/test</code> - Error generation test page</li>
                <li><code>GET /apm-test/error/generate?type={type}</code> - Generate specific error</li>
                <li><code>GET /apm-test/slow-tests.jsp</code> - Delay test collection page</li>
                <li><code>GET /apm-test/slow-sql.jsp?seconds={n}</code> - SQL delay test (5~60 seconds)</li>
                <li><code>GET /apm-test/fast-sql.jsp</code> - Fast SQL test (same query, pg_sleep 0)</li>
                <li><code>GET /apm-test/sql-test-compare.jsp</code> - SQL performance comparison page</li>
                <li><code>GET /apm-test/slow-http.jsp?seconds={n}&type={internal|external}</code> - HTTP delay test</li>
                <li><code>GET /apm-test/slow-method.jsp?seconds={n}</code> - Method delay test</li>
                <li><code>GET /apm-test/tps-test.jsp</code> - TPS load test page</li>
            </ul>
        </div>

        <footer>
            <p>APM Test Application &copy; 2025 | Created for APM Testing</p>
        </footer>
    </div>
</body>
</html>
