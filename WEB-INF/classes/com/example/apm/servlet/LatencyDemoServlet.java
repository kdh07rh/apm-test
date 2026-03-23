package com.example.apm.servlet;

import com.example.apm.util.DatabaseUtil;

import javax.naming.InitialContext;
import javax.naming.NamingException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.sql.DataSource;
import java.io.IOException;
import java.io.PrintWriter;
import java.net.HttpURLConnection;
import java.net.URL;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.Random;
import java.util.concurrent.ThreadLocalRandom;

public class LatencyDemoServlet extends HttpServlet {

    private static final long DEFAULT_MIN_MS = 1_000L;
    private static final long DEFAULT_MAX_MS = 10_000L;
    private static final Random RANDOM = new Random();

    private enum DelayKind {
        THREAD, SQL, HTTP, FETCH
    }

    private static class DelayResult {
        private final DelayKind kind;
        private final long requestedMs;
        private final long actualDurationMs;
        private final String detail;
        private final boolean success;
        private final String errorMessage;

        private DelayResult(DelayKind kind, long requestedMs, long actualDurationMs, String detail, boolean success, String errorMessage) {
            this.kind = kind;
            this.requestedMs = requestedMs;
            this.actualDurationMs = actualDurationMs;
            this.detail = detail;
            this.success = success;
            this.errorMessage = errorMessage;
        }
    }

    private static class FetchRequest {
        private final int limit;
        private final int loops;
        private final int fetchSize;

        private FetchRequest(int limit, int loops, int fetchSize) {
            this.limit = limit;
            this.loops = loops;
            this.fetchSize = fetchSize;
        }
    }

    private static class FetchStats {
        private final int targetRows;
        private final int rowsFetched;
        private final int loopsExecuted;
        private final int fetchSize;
        private final long elapsedMs;
        private final String sqlUsed;

        private FetchStats(int targetRows, int rowsFetched, int loopsExecuted, int fetchSize, long elapsedMs, String sqlUsed) {
            this.targetRows = targetRows;
            this.rowsFetched = rowsFetched;
            this.loopsExecuted = loopsExecuted;
            this.fetchSize = fetchSize;
            this.elapsedMs = elapsedMs;
            this.sqlUsed = sqlUsed;
        }

        private String describe() {
            StringBuilder sb = new StringBuilder();
            sb.append("FETCH burst: fetched ").append(rowsFetched).append(" row(s) across ")
                    .append(loopsExecuted).append(" loop(s) (target ").append(targetRows).append(" per loop, fetchSize=");
            if (fetchSize > 0) {
                sb.append(fetchSize);
            } else {
                sb.append("driver-default");
            }
            sb.append(")");
            if (sqlUsed != null) {
                sb.append(" using [").append(sqlUsed).append("]");
            }
            return sb.toString();
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String path = request.getPathInfo();
        if (path == null || path.isEmpty() || "/".equals(path)) {
            path = "/home";
        }

        String pageName = normalisePageName(path.substring(1));
        String kindParam = getOrDefault(request.getParameter("kind"), "thread");
        String dialect = getOrDefault(request.getParameter("dialect"), "clickhouse");
        String weightsParam = request.getParameter("weights");

        // Debug logging
        System.out.println("=== LatencyDemoServlet Debug ===");
        System.out.println("Path: " + path);
        System.out.println("Kind param: " + kindParam);
        System.out.println("Dialect param: " + dialect);
        System.out.println("================================");

        long minMs = parseLong(request.getParameter("min"), DEFAULT_MIN_MS);
        long maxMs = parseLong(request.getParameter("max"), DEFAULT_MAX_MS);

        if (minMs < 0) {
            minMs = 0;
        }
        if (maxMs < minMs) {
            maxMs = minMs;
        }

        DelayResult delayResult = executeDelay(kindParam, dialect, weightsParam, minMs, maxMs, request);
        FetchRequest fetchParamsAttr = (FetchRequest) request.getAttribute("demo.fetchParams");
        FetchStats fetchStatsAttr = (FetchStats) request.getAttribute("demo.fetchStats");
        boolean isFetchKind = "fetch".equalsIgnoreCase(kindParam);

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();
        try {
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Demo - " + escapeHtml(pageName) + "</title>");
            out.println("<link rel='stylesheet' href='" + request.getContextPath() + "/css/style.css'>");
            out.println("<style>");
            out.println(".metrics {margin-top:20px;padding:15px;border-radius:6px;background:#f8f9fa;border:1px solid #dee2e6;}");
            out.println(".metrics h2 {margin-top:0;}");
            out.println(".metrics dl {display:grid;grid-template-columns:max-content 1fr;grid-row-gap:6px;grid-column-gap:12px;}");
            out.println(".metrics dt {font-weight:bold;color:#495057;}");
            out.println(".metrics dd {margin:0;color:#212529;}");
            out.println(".error-box {background:#f8d7da;border:1px solid #f5c2c7;border-left:4px solid #f03e3e;padding:15px;border-radius:6px;margin-top:20px;}");
            out.println(".success-box {background:#d1e7dd;border:1px solid #badbcc;border-left:4px solid #2f9e44;padding:15px;border-radius:6px;margin-top:20px;}");
            out.println(".nav-links a {margin-right:12px;}");
            out.println("</style>");
            out.println("</head>");
            out.println("<body>");
            out.println("<div class='container'>");
            out.println("<h1>Latency Demo - " + escapeHtml(pageName) + "</h1>");
            out.println("<p>단일 서블릿 기반의 다중 페이지 샘플입니다. kind 파라미터로 다양한 지연을 체험할 수 있어요.</p>");

            out.println("<div class='nav-links'>");
            out.println(buildLink(request, "home", kindParam, minMs, maxMs, weightsParam, dialect, fetchParamsAttr));
            out.println(buildLink(request, "search", kindParam, minMs, maxMs, weightsParam, dialect, fetchParamsAttr));
            out.println(buildLink(request, "order", kindParam, minMs, maxMs, weightsParam, dialect, fetchParamsAttr));
            out.println(buildLink(request, "profile", kindParam, minMs, maxMs, weightsParam, dialect, fetchParamsAttr));
            out.println(buildLink(request, "checkout", kindParam, minMs, maxMs, weightsParam, dialect, fetchParamsAttr));
            out.println("</div>");

            if (delayResult.success) {
                out.println("<div class='success-box'>");
                out.println("<h2>지연 실행 성공</h2>");
                out.println("<p>선택된 지연 유형: <strong>" + delayResult.kind + "</strong></p>");
                out.println("<p>상세: " + escapeHtml(delayResult.detail) + "</p>");
                out.println("</div>");
            } else {
                out.println("<div class='error-box'>");
                out.println("<h2>지연 실행 실패</h2>");
                out.println("<p>요청한 지연 유형: <strong>" + delayResult.kind + "</strong></p>");
                out.println("<p>에러 메시지: " + escapeHtml(delayResult.errorMessage != null ? delayResult.errorMessage : "알 수 없는 오류") + "</p>");
                out.println("<p>상세: " + escapeHtml(delayResult.detail) + "</p>");
                out.println("</div>");
            }

            out.println("<div class='metrics'>");
            out.println("<h2>실행 정보</h2>");
            out.println("<dl>");
            out.println("<dt>Page</dt><dd>" + escapeHtml(pageName) + "</dd>");
            out.println("<dt>kind</dt><dd>" + escapeHtml(kindParam) + "</dd>");
            out.println("<dt>dialect</dt><dd>" + escapeHtml(dialect) + "</dd>");
            if (isFetchKind) {
                if (fetchParamsAttr != null) {
                    out.println("<dt>target rows</dt><dd>" + fetchParamsAttr.limit + " per loop</dd>");
                    out.println("<dt>loops</dt><dd>" + fetchParamsAttr.loops + "</dd>");
                    out.println("<dt>fetchSize</dt><dd>" + (fetchParamsAttr.fetchSize > 0 ? fetchParamsAttr.fetchSize : "driver default") + "</dd>");
                }
                if (fetchStatsAttr != null) {
                    out.println("<dt>rows fetched</dt><dd>" + fetchStatsAttr.rowsFetched + "</dd>");
                }
            } else {
                out.println("<dt>requested range</dt><dd>" + minMs + " ms ~ " + maxMs + " ms</dd>");
                out.println("<dt>selected</dt><dd>" + delayResult.requestedMs + " ms</dd>");
            }
            out.println("<dt>actual duration</dt><dd>" + delayResult.actualDurationMs + " ms</dd>");
            if (weightsParam != null && !weightsParam.isEmpty()) {
                out.println("<dt>weights</dt><dd>" + escapeHtml(weightsParam) + "</dd>");
            }
            String customUrl = request.getParameter("url");
            if (customUrl != null && !customUrl.isEmpty()) {
                out.println("<dt>override url</dt><dd>" + escapeHtml(customUrl) + "</dd>");
            }
            out.println("</dl>");
            out.println("</div>");

            out.println(renderUsageExamples(request));

            out.println("</div>");
            out.println("</body>");
            out.println("</html>");
        } finally {
            out.close();
        }
    }

    private DelayResult executeDelay(String kindParam, String dialect, String weightsParam, long minMs, long maxMs, HttpServletRequest request) {
        DelayKind selectedKind;

        if ("mix".equalsIgnoreCase(kindParam)) {
            selectedKind = pickWeightedKind(weightsParam);
        } else {
            selectedKind = parseKind(kindParam);
        }

        FetchRequest fetchRequest = null;
        if (selectedKind == DelayKind.FETCH) {
            fetchRequest = parseFetchRequest(request);
            request.setAttribute("demo.fetchParams", fetchRequest);
        }

        long targetMs = selectedKind == DelayKind.FETCH ? (fetchRequest != null ? fetchRequest.limit : minMs) : randomBetween(minMs, maxMs);
        long started = System.currentTimeMillis();

        try {
            switch (selectedKind) {
                case THREAD:
                    threadSleep(targetMs);
                    return success(selectedKind, targetMs, started, "Thread.sleep(" + targetMs + "ms)");
                case SQL:
                    String sqlDetail = executeSqlSleep(targetMs, dialect);
                    return success(selectedKind, targetMs, started, sqlDetail);
                case HTTP:
                    String httpDetail = performHttpDelay(targetMs, request);
                    return success(selectedKind, targetMs, started, httpDetail);
                case FETCH:
                    FetchStats stats = executeFetchBurst(dialect, fetchRequest);
                    request.setAttribute("demo.fetchStats", stats);
                    return new DelayResult(selectedKind, stats.targetRows, stats.elapsedMs, stats.describe(), true, null);
                default:
                    threadSleep(targetMs);
                    return success(DelayKind.THREAD, targetMs, started, "Fallback Thread.sleep");
            }
        } catch (Exception e) {
            long duration = System.currentTimeMillis() - started;
            return new DelayResult(selectedKind, targetMs, duration, failureDetail(selectedKind, dialect), false, e.getMessage());
        }
    }

    private DelayResult success(DelayKind kind, long targetMs, long started, String detail) {
        long duration = System.currentTimeMillis() - started;
        return new DelayResult(kind, targetMs, duration, detail, true, null);
    }

    private String failureDetail(DelayKind kind, String dialect) {
        if (kind == DelayKind.SQL || kind == DelayKind.FETCH) {
            return kind + " delay failed (dialect=" + dialect + ")";
        }
        return kind + " delay failed";
    }

    private DelayKind parseKind(String kindParam) {
        if (kindParam == null) {
            return DelayKind.THREAD;
        }
        switch (kindParam.toLowerCase(Locale.ROOT)) {
            case "sql":
                return DelayKind.SQL;
            case "http":
                return DelayKind.HTTP;
            case "fetch":
                return DelayKind.FETCH;
            case "thread":
            default:
                return DelayKind.THREAD;
        }
    }

    private DelayKind pickWeightedKind(String weightsParam) {
        Map<DelayKind, Integer> weights = parseWeights(weightsParam);
        int total = weights.values().stream().mapToInt(Integer::intValue).sum();
        if (total <= 0) {
            return DelayKind.THREAD;
        }
        int ticket = RANDOM.nextInt(total);
        int cumulative = 0;
        for (Map.Entry<DelayKind, Integer> entry : weights.entrySet()) {
            cumulative += entry.getValue();
            if (ticket < cumulative) {
                return entry.getKey();
            }
        }
        return DelayKind.THREAD;
    }

    private Map<DelayKind, Integer> parseWeights(String weightsParam) {
        Map<DelayKind, Integer> weights = new HashMap<>();
        weights.put(DelayKind.THREAD, 1);
        weights.put(DelayKind.SQL, 1);
        weights.put(DelayKind.HTTP, 1);
        weights.put(DelayKind.FETCH, 1);

        if (weightsParam == null || weightsParam.trim().isEmpty()) {
            return weights;
        }

        String[] parts = weightsParam.split(",");
        for (String part : parts) {
            String[] tokens = part.trim().split(":");
            if (tokens.length != 2) {
                continue;
            }
            DelayKind kind = parseKind(tokens[0]);
            Integer weight = parseInt(tokens[1].trim(), null);
            if (weight != null && weight > 0) {
                weights.put(kind, weight);
            }
        }
        return weights;
    }

    private FetchRequest parseFetchRequest(HttpServletRequest request) {
        Integer limitParam = parseInt(request.getParameter("fetchLimit"), null);
        int limit = limitParam != null ? limitParam : 5000;
        if (limit <= 0) {
            limit = 5000;
        }
        limit = Math.min(limit, 100_000);

        Integer loopsParam = parseInt(request.getParameter("fetchLoops"), null);
        int loops = loopsParam != null ? loopsParam : 3;
        if (loops <= 0) {
            loops = 1;
        }
        loops = Math.min(loops, 20);

        Integer fetchSizeParam = parseInt(request.getParameter("fetchSize"), null);
        int fetchSize = fetchSizeParam != null ? fetchSizeParam : 0;
        if (fetchSize < 0) {
            fetchSize = 0;
        }
        fetchSize = Math.min(fetchSize, 10_000);

        return new FetchRequest(limit, loops, fetchSize);
    }

    private void threadSleep(long targetMs) throws InterruptedException {
        Thread.sleep(targetMs);
    }

    private String executeSqlSleep(long targetMs, String dialect) throws NamingException, SQLException {
        try (Connection connection = acquireConnection(dialect)) {
            String lowerDialect = dialect == null ? "" : dialect.toLowerCase(Locale.ROOT);
            double seconds = targetMs / 1000.0;
            switch (lowerDialect) {
                case "postgres":
                case "postgresql":
                    // 실제 테이블 조회 + pg_sleep으로 APM 모니터링 가능하도록 수정
                    String pgSql = "WITH sleep_once AS (SELECT pg_sleep(?) as slept) " +
                                   "SELECT o.id, o.product_name, o.amount, o.order_date, " +
                                   "u.username, u.email " +
                                   "FROM orders o " +
                                   "JOIN users u ON o.user_id = u.id, sleep_once " +
                                   "ORDER BY o.order_date DESC LIMIT 10";
                    try (PreparedStatement ps = connection.prepareStatement(pgSql)) {
                        ps.setDouble(1, seconds);
                        // executeQuery() 사용하고 ResultSet을 실제로 읽음 (APM 추적 필수!)
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                                // 데이터를 실제로 읽어야 APM이 추적함
                                rs.getInt("id");
                                rs.getString("product_name");
                                rs.getDouble("amount");
                            }
                        }
                    }
                    return "SELECT orders+users+pg_sleep(" + seconds + ")";
                case "mysql":
                case "mariadb":
                    try (PreparedStatement ps = connection.prepareStatement("SELECT SLEEP(?)")) {
                        ps.setDouble(1, seconds);
                        ps.execute();
                    }
                    return "SELECT SLEEP(" + seconds + ")";
                case "clickhouse":
                    try (PreparedStatement ps = connection.prepareStatement("SELECT sleep(?)")) {
                        ps.setDouble(1, seconds);
                        ps.execute();
                    }
                    return "SELECT sleep(" + seconds + ")";
                case "oracle":
                    try (CallableStatement cs = connection.prepareCall("{ call DBMS_LOCK.SLEEP(?) }")) {
                        cs.setDouble(1, seconds);
                        cs.execute();
                    }
                    return "DBMS_LOCK.SLEEP(" + seconds + ")";
                case "mssql":
                case "sqlserver":
                case "sql_server":
                    String delay = formatSqlServerDelay(targetMs);
                    try (Statement stmt = connection.createStatement()) {
                        stmt.execute("WAITFOR DELAY '" + delay + "'");
                    }
                    return "WAITFOR DELAY '" + delay + "'";
                default:
                    // Fallback도 실제 테이블 조회로 수정
                    String fallbackSql = "WITH sleep_once AS (SELECT pg_sleep(?) as slept) " +
                                        "SELECT o.id, o.product_name, o.amount, o.order_date, " +
                                        "u.username, u.email " +
                                        "FROM orders o " +
                                        "JOIN users u ON o.user_id = u.id, sleep_once " +
                                        "ORDER BY o.order_date DESC LIMIT 10";
                    try (PreparedStatement ps = connection.prepareStatement(fallbackSql)) {
                        ps.setDouble(1, seconds);
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                                rs.getInt("id");
                                rs.getString("product_name");
                                rs.getDouble("amount");
                            }
                        }
                    }
                    return "SELECT orders+users+pg_sleep(" + seconds + ") (fallback)";
            }
        }
    }

    private FetchStats executeFetchBurst(String dialect, FetchRequest fetchRequest) throws NamingException, SQLException {
        if (fetchRequest == null) {
            throw new IllegalArgumentException("Fetch request parameters are required");
        }

        String sql = resolveFetchSql(dialect);
        int totalRows = 0;
        int loopsExecuted = 0;
        long started = System.currentTimeMillis();

        try (Connection connection = acquireConnection(dialect)) {
            for (int loop = 0; loop < fetchRequest.loops; loop++) {
                loopsExecuted++;
                try (PreparedStatement ps = connection.prepareStatement(sql)) {
                    if (fetchRequest.fetchSize > 0) {
                        ps.setFetchSize(fetchRequest.fetchSize);
                    }
                    try (ResultSet rs = ps.executeQuery()) {
                        ResultSetMetaData metaData = rs.getMetaData();
                        int columnCount = metaData.getColumnCount();
                        int loopRows = 0;
                        while (rs.next()) {
                            for (int col = 1; col <= columnCount; col++) {
                                rs.getObject(col);
                            }
                            loopRows++;
                            if (fetchRequest.limit > 0 && loopRows >= fetchRequest.limit) {
                                break;
                            }
                        }
                        totalRows += loopRows;
                    }
                }
            }
        }

        long elapsed = System.currentTimeMillis() - started;
        return new FetchStats(fetchRequest.limit, totalRows, loopsExecuted, fetchRequest.fetchSize, elapsed, sql);
    }

    private String resolveFetchSql(String dialect) {
        String lower = dialect == null ? "" : dialect.toLowerCase(Locale.ROOT);
        switch (lower) {
            case "oracle":
                return "SELECT * FROM ALL_TAB_COLUMNS";
            case "clickhouse":
                return "SELECT * FROM system.columns";
            case "mssql":
            case "sqlserver":
            case "sql_server":
                return "SELECT * FROM INFORMATION_SCHEMA.COLUMNS";
            case "mysql":
            case "mariadb":
            case "postgres":
            case "postgresql":
            case "":
                return "SELECT * FROM information_schema.columns";
            default:
                return "SELECT * FROM information_schema.columns";
        }
    }

    private String performHttpDelay(long targetMs, HttpServletRequest request) throws IOException {
        String overrideUrl = request.getParameter("url");
        String urlToCall;
        if (overrideUrl != null && !overrideUrl.trim().isEmpty()) {
            urlToCall = overrideUrl.trim();
        } else {
            StringBuilder builder = new StringBuilder();
            builder.append(request.getScheme()).append("://");
            builder.append(request.getServerName());
            if ((request.getScheme().equals("http") && request.getServerPort() != 80)
                    || (request.getScheme().equals("https") && request.getServerPort() != 443)) {
                builder.append(":").append(request.getServerPort());
            }
            builder.append(request.getContextPath()).append("/ext/slow?ms=").append(targetMs);
            urlToCall = builder.toString();
        }

        long start = System.currentTimeMillis();
        HttpURLConnection connection = (HttpURLConnection) new URL(urlToCall).openConnection();
        connection.setRequestMethod("GET");
        connection.setConnectTimeout((int) Math.max(targetMs + 1_000L, 5_000L));
        connection.setReadTimeout((int) Math.max(targetMs + 1_000L, 5_000L));
        connection.setRequestProperty("User-Agent", "LatencyDemoServlet");

        int status = connection.getResponseCode();
        long elapsed = System.currentTimeMillis() - start;
        connection.disconnect();
        return "HTTP " + status + " from " + urlToCall + " (" + elapsed + "ms)";
    }

    private DataSource lookupLatencyDataSource(String dialect) throws NamingException {
        String lower = dialect == null ? "" : dialect.toLowerCase(Locale.ROOT);
        String jndiName;
        switch (lower) {
            case "mysql":
            case "mariadb":
                jndiName = "java:comp/env/jdbc/latencyDS_mysql";
                break;
            default:
                jndiName = "java:comp/env/jdbc/latencyDS";
                break;
        }
        return lookupDataSource(jndiName);
    }

    private DataSource lookupDataSource(String jndiName) throws NamingException {
        InitialContext ctx = new InitialContext();
        try {
            return (DataSource) ctx.lookup(jndiName);
        } finally {
            ctx.close();
        }
    }

    private Connection acquireConnection(String dialect) throws NamingException, SQLException {
        System.out.println(">>> acquireConnection called with dialect: " + dialect);
        System.out.println(">>> isPostgresDialect: " + isPostgresDialect(dialect));

        if (isPostgresDialect(dialect)) {
            // Monitoring 도구에서 DriverManager 기반 커넥션만 추적되는 환경을 대비해 직접 연결합니다.
            System.out.println(">>> Using DatabaseUtil.getConnection() (DriverManager)");
            return DatabaseUtil.getConnection();
        }

        System.out.println(">>> Using JNDI DataSource");
        DataSource dataSource = lookupLatencyDataSource(dialect);
        if (dataSource == null) {
            throw new NamingException("DataSource for dialect " + dialect + " not found");
        }
        return dataSource.getConnection();
    }

    private boolean isPostgresDialect(String dialect) {
        if (dialect == null) {
            return false;
        }
        String lower = dialect.toLowerCase(Locale.ROOT);
        return "postgres".equals(lower) || "postgresql".equals(lower);
    }

    private String normalisePageName(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            return "home";
        }
        return raw.replaceAll("[^a-zA-Z0-9_-]", "-");
    }

    private long parseLong(String value, long fallback) {
        if (value == null || value.trim().isEmpty()) {
            return fallback;
        }
        try {
            return Long.parseLong(value.trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    private Integer parseInt(String value, Integer fallback) {
        if (value == null || value.trim().isEmpty()) {
            return fallback;
        }
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    private long randomBetween(long min, long max) {
        if (min >= max) {
            return min;
        }
        long bound = max == Long.MAX_VALUE ? Long.MAX_VALUE : max + 1;
        return ThreadLocalRandom.current().nextLong(min, bound);
    }

    private String formatSqlServerDelay(long targetMs) {
        long totalMillis = Math.max(targetMs, 0);
        long hours = totalMillis / (1000 * 60 * 60);
        long remainder = totalMillis % (1000 * 60 * 60);
        long minutes = remainder / (1000 * 60);
        remainder = remainder % (1000 * 60);
        long seconds = remainder / 1000;
        long millis = remainder % 1000;
        return String.format("%02d:%02d:%02d.%03d", hours, minutes, seconds, millis);
    }

    private String getOrDefault(String value, String fallback) {
        if (value == null || value.trim().isEmpty()) {
            return fallback;
        }
        return value.trim();
    }

    private String buildLink(HttpServletRequest request, String page, String kindParam, long minMs, long maxMs, String weights, String dialect, FetchRequest fetchRequest) {
        StringBuilder url = new StringBuilder();
        url.append(request.getContextPath()).append("/demo/").append(page)
                .append("?kind=").append(encode(kindParam));
        if (!"fetch".equalsIgnoreCase(kindParam)) {
            url.append("&min=").append(minMs)
                    .append("&max=").append(maxMs);
        }
        if (weights != null && !weights.isEmpty()) {
            url.append("&weights=").append(encode(weights));
        }
        if (dialect != null && !dialect.isEmpty()) {
            url.append("&dialect=").append(encode(dialect));
        }
        if ("fetch".equalsIgnoreCase(kindParam) && fetchRequest != null) {
            url.append("&fetchLimit=").append(fetchRequest.limit)
                    .append("&fetchLoops=").append(fetchRequest.loops);
            if (fetchRequest.fetchSize > 0) {
                url.append("&fetchSize=").append(fetchRequest.fetchSize);
            }
        }
        return "<a href='" + url + "'>" + escapeHtml(page) + "</a>";
    }

    private String renderUsageExamples(HttpServletRequest request) {
        String base = request.getContextPath();
        StringBuilder sb = new StringBuilder();
        sb.append("<div class='metrics' style='margin-top:30px;'>");
        sb.append("<h2>샘플 호출</h2>");
        sb.append("<ul>");
        sb.append("<li><code>").append(base).append("/demo/home?kind=thread&min=1000&max=3000</code></li>");
        sb.append("<li><code>").append(base).append("/demo/search?kind=sql&dialect=postgres&min=2000&max=5000</code></li>");
        sb.append("<li><code>").append(base).append("/demo/order?kind=http&min=1500&max=4500</code></li>");
        sb.append("<li><code>").append(base).append("/demo/profile?kind=mix&weights=thread:60,sql:20,http:20</code></li>");
        sb.append("<li><code>").append(base).append("/demo/reports/heavy?kind=fetch&dialect=postgres&fetchLimit=8000&fetchLoops=3&fetchSize=2000</code></li>");
        sb.append("</ul>");
        sb.append("<p>SQL 지연은 JNDI <code>jdbc/latencyDS</code> 데이터소스를 사용합니다. 톰캣 <code>context.xml</code>에 설정하면 즉시 동작해요.</p>");
        sb.append("</div>");
        return sb.toString();
    }

    private String escapeHtml(String input) {
        if (input == null) {
            return "";
        }
        return input
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private String encode(String input) {
        if (input == null) {
            return "";
        }
        return input.replace(" ", "%20");
    }
}
