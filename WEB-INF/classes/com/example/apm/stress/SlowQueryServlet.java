package com.example.apm.stress;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;

public class SlowQueryServlet extends HttpServlet {

    private String dbUrl;
    private String dbUsername;
    private String dbPassword;

    @Override
    public void init() throws ServletException {
        ServletContext ctx = getServletContext();
        dbUrl = ctx.getInitParameter("db.url");
        dbUsername = ctx.getInitParameter("db.username");
        dbPassword = ctx.getInitParameter("db.password");

        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            log("PostgreSQL driver not found: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String delayParam = request.getParameter("seconds");
        int delaySeconds = 30; // default 30 seconds (for slow query simulation)

        if (delayParam != null) {
            try {
                delaySeconds = Integer.parseInt(delayParam);
                if (delaySeconds > 120) delaySeconds = 120; // max 2 minutes
            } catch (NumberFormatException e) {
                delaySeconds = 30;
            }
        }

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<html><head><title>Slow Query Test</title></head><body>");
        out.println("<h1>Slow Query Simulation</h1>");
        out.println("<p>Query delay: " + delaySeconds + " seconds</p>");
        out.println("<p>Started at: " + new java.util.Date() + "</p>");
        out.flush();

        long startTime = System.currentTimeMillis();

        try {
            if (dbUrl != null) {
                // Use pg_sleep for real slow query
                executeSlowQuery(out, delaySeconds);
            } else {
                // Fallback to Thread.sleep if no DB configured
                out.println("<p>No DB configured, using Thread.sleep instead</p>");
                Thread.sleep(delaySeconds * 1000L);
            }
        } catch (Exception e) {
            out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
        }

        long duration = System.currentTimeMillis() - startTime;

        out.println("<hr>");
        out.println("<p>Completed at: " + new java.util.Date() + "</p>");
        out.println("<p>Actual duration: " + duration + " ms</p>");
        out.println("<table border='1'><tr><th>Query Result</th></tr>");
        out.println("<tr><td>Slow query completed successfully</td></tr></table>");
        out.println("</body></html>");
    }

    private void executeSlowQuery(PrintWriter out, int delaySeconds) throws SQLException {
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;

        try {
            conn = DriverManager.getConnection(dbUrl, dbUsername, dbPassword);
            stmt = conn.createStatement();

            // PostgreSQL pg_sleep function
            String sql = "SELECT pg_sleep(" + delaySeconds + "), now() as query_time";
            out.println("<p>Executing: " + sql + "</p>");
            out.flush();

            rs = stmt.executeQuery(sql);

            if (rs.next()) {
                out.println("<p>Query completed at DB time: " + rs.getTimestamp("query_time") + "</p>");
            }

        } finally {
            if (rs != null) try { rs.close(); } catch (SQLException ignored) {}
            if (stmt != null) try { stmt.close(); } catch (SQLException ignored) {}
            if (conn != null) try { conn.close(); } catch (SQLException ignored) {}
        }
    }
}
