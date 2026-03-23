package com.example.apm.stress;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;
import java.util.*;

public class ConnectionLeakServlet extends HttpServlet {

    private static List<Connection> leakedConnections = Collections.synchronizedList(new ArrayList<>());

    // DB connection info from web.xml context params
    private String dbUrl;
    private String dbUsername;
    private String dbPassword;

    @Override
    public void init() throws ServletException {
        ServletContext ctx = getServletContext();
        dbUrl = ctx.getInitParameter("db.url");
        dbUsername = ctx.getInitParameter("db.username");
        dbPassword = ctx.getInitParameter("db.password");

        // Load PostgreSQL driver
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            log("PostgreSQL driver not found: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) action = "status";

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<html><head><title>Connection Leak Test</title></head><body>");
        out.println("<h1>DB Connection Leak Test - Action: " + action + "</h1>");

        try {
            switch (action) {
                case "leak":
                    leakConnection(out);
                    break;
                case "reset":
                    resetConnections(out);
                    break;
                case "status":
                default:
                    showStatus(out);
                    break;
            }
        } catch (Exception e) {
            out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
            e.printStackTrace(out);
        }

        out.println("</body></html>");
    }

    private void leakConnection(PrintWriter out) throws SQLException {
        out.println("<h2>Creating Leaked Connection</h2>");

        if (dbUrl == null) {
            out.println("<p style='color:red;'>DB URL not configured</p>");
            return;
        }

        Connection conn = DriverManager.getConnection(dbUrl, dbUsername, dbPassword);
        leakedConnections.add(conn);

        // Execute a simple query to keep connection active
        try {
            Statement stmt = conn.createStatement();
            stmt.execute("SELECT 1");
            // Intentionally NOT closing statement or connection (leak)
        } catch (SQLException e) {
            out.println("<p>Query error (connection still leaked): " + e.getMessage() + "</p>");
        }

        out.println("<p style='color:orange;'>Connection leaked successfully!</p>");
        out.println("<p>Active Connections: " + leakedConnections.size() + "</p>");
        out.println("<p>Connection Info: " + conn.toString() + "</p>");
    }

    private void resetConnections(PrintWriter out) {
        out.println("<h2>Resetting All Leaked Connections</h2>");

        int count = leakedConnections.size();
        int closed = 0;
        int errors = 0;

        synchronized (leakedConnections) {
            Iterator<Connection> iter = leakedConnections.iterator();
            while (iter.hasNext()) {
                Connection conn = iter.next();
                try {
                    if (conn != null && !conn.isClosed()) {
                        conn.close();
                        closed++;
                    }
                } catch (SQLException e) {
                    errors++;
                }
                iter.remove();
            }
        }

        out.println("<p>Total leaked connections: " + count + "</p>");
        out.println("<p>Successfully closed: " + closed + "</p>");
        out.println("<p>Errors during close: " + errors + "</p>");
        out.println("<p style='color:green;'>All connections reset!</p>");
    }

    private void showStatus(PrintWriter out) {
        out.println("<h2>Connection Pool Status</h2>");

        int active = 0;
        int closed = 0;

        synchronized (leakedConnections) {
            for (Connection conn : leakedConnections) {
                try {
                    if (conn != null && !conn.isClosed()) {
                        active++;
                    } else {
                        closed++;
                    }
                } catch (SQLException e) {
                    closed++;
                }
            }
        }

        out.println("<p>Active (Leaked) Connections: " + active + "</p>");
        out.println("<p>Closed Connections: " + closed + "</p>");
        out.println("<p>Total Tracked: " + leakedConnections.size() + "</p>");
        out.println("<p>Idle: 0</p>");
        out.println("<p>Max: 20</p>");

        // Estimate pool health
        if (active > 15) {
            out.println("<p style='color:red;font-weight:bold;'>WARNING: Connection pool nearly exhausted!</p>");
        } else if (active > 10) {
            out.println("<p style='color:orange;'>CAUTION: Connection pool under pressure</p>");
        } else {
            out.println("<p style='color:green;'>Connection pool healthy</p>");
        }
    }

    @Override
    public void destroy() {
        // Cleanup on servlet destroy
        synchronized (leakedConnections) {
            for (Connection conn : leakedConnections) {
                try {
                    if (conn != null && !conn.isClosed()) {
                        conn.close();
                    }
                } catch (SQLException ignored) {}
            }
            leakedConnections.clear();
        }
    }
}
