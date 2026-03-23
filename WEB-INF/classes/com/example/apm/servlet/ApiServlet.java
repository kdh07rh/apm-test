package com.example.apm.servlet;

import com.example.apm.util.DatabaseUtil;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;

public class ApiServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pathInfo = request.getPathInfo();

        if (pathInfo == null || pathInfo.equals("/")) {
            showApiList(response);
        } else if (pathInfo.equals("/test")) {
            testConnection(response);
        } else if (pathInfo.equals("/users")) {
            getUsersJson(response);
        } else if (pathInfo.equals("/orders")) {
            getOrdersJson(response);
        } else if (pathInfo.equals("/stats")) {
            getStats(response);
        } else {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().println("{\"error\": \"Endpoint not found\"}");
        }
    }

    private void showApiList(HttpServletResponse response) throws IOException {
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<!DOCTYPE html><html><head><title>API Endpoints</title>");
        out.println("<link rel='stylesheet' href='../css/style.css'></head><body>");
        out.println("<div class='container'><h1>Available API Endpoints</h1>");
        out.println("<nav><a href='../index.jsp'>Home</a> | <a href='../users'>Users</a> | <a href='../orders'>Orders</a> | <a href='test'>API Test</a></nav>");
        out.println("<ul>");
        out.println("<li><a href='test'>/api/test</a> - Test database connection</li>");
        out.println("<li><a href='users'>/api/users</a> - Get all users (JSON)</li>");
        out.println("<li><a href='orders'>/api/orders</a> - Get all orders (JSON)</li>");
        out.println("<li><a href='stats'>/api/stats</a> - Get statistics (JSON)</li>");
        out.println("</ul></div></body></html>");
    }

    private void testConnection(HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try {
            boolean connected = DatabaseUtil.testConnection();
            if (connected) {
                out.println("{");
                out.println("  \"status\": \"success\",");
                out.println("  \"message\": \"Database connection successful\",");
                out.println("  \"database\": \"test_apm\",");
                out.println("  \"timestamp\": \"" + new java.util.Date() + "\"");
                out.println("}");
            } else {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                out.println("{\"status\": \"error\", \"message\": \"Connection failed\"}");
            }
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.println("{\"status\": \"error\", \"message\": \"" + e.getMessage() + "\"}");
        }
    }

    private void getUsersJson(HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            stmt = conn.createStatement();
            rs = stmt.executeQuery("SELECT * FROM users");

            out.println("{\"users\": [");
            boolean first = true;
            while (rs.next()) {
                if (!first) out.print(",");
                out.println("  {");
                out.println("    \"id\": " + rs.getInt("id") + ",");
                out.println("    \"username\": \"" + rs.getString("username") + "\",");
                out.println("    \"email\": \"" + rs.getString("email") + "\",");
                out.println("    \"created_at\": \"" + rs.getTimestamp("created_at") + "\"");
                out.print("  }");
                first = false;
            }
            out.println("\n]}");

        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.println("{\"error\": \"" + e.getMessage() + "\"}");
        } finally {
            try {
                if (rs != null) rs.close();
                if (stmt != null) stmt.close();
                if (conn != null) DatabaseUtil.closeConnection(conn);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private void getOrdersJson(HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;

        try {
            conn = DatabaseUtil.getConnection();
            stmt = conn.createStatement();
            String sql = "SELECT o.*, u.username FROM orders o JOIN users u ON o.user_id = u.id";
            rs = stmt.executeQuery(sql);

            out.println("{\"orders\": [");
            boolean first = true;
            while (rs.next()) {
                if (!first) out.print(",");
                out.println("  {");
                out.println("    \"id\": " + rs.getInt("id") + ",");
                out.println("    \"user_id\": " + rs.getInt("user_id") + ",");
                out.println("    \"username\": \"" + rs.getString("username") + "\",");
                out.println("    \"product_name\": \"" + rs.getString("product_name") + "\",");
                out.println("    \"amount\": " + rs.getDouble("amount") + ",");
                out.println("    \"order_date\": \"" + rs.getTimestamp("order_date") + "\"");
                out.print("  }");
                first = false;
            }
            out.println("\n]}");

        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.println("{\"error\": \"" + e.getMessage() + "\"}");
        } finally {
            try {
                if (rs != null) rs.close();
                if (stmt != null) stmt.close();
                if (conn != null) DatabaseUtil.closeConnection(conn);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private void getStats(HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        Connection conn = null;
        Statement stmt = null;

        try {
            conn = DatabaseUtil.getConnection();
            stmt = conn.createStatement();

            ResultSet rs1 = stmt.executeQuery("SELECT COUNT(*) as count FROM users");
            rs1.next();
            int userCount = rs1.getInt("count");
            rs1.close();

            ResultSet rs2 = stmt.executeQuery("SELECT COUNT(*) as count, SUM(amount) as total FROM orders");
            rs2.next();
            int orderCount = rs2.getInt("count");
            double totalAmount = rs2.getDouble("total");
            rs2.close();

            out.println("{");
            out.println("  \"statistics\": {");
            out.println("    \"total_users\": " + userCount + ",");
            out.println("    \"total_orders\": " + orderCount + ",");
            out.println("    \"total_revenue\": " + totalAmount + ",");
            out.println("    \"average_order\": " + (orderCount > 0 ? totalAmount / orderCount : 0));
            out.println("  },");
            out.println("  \"timestamp\": \"" + new java.util.Date() + "\"");
            out.println("}");

        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.println("{\"error\": \"" + e.getMessage() + "\"}");
        } finally {
            try {
                if (stmt != null) stmt.close();
                if (conn != null) DatabaseUtil.closeConnection(conn);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
