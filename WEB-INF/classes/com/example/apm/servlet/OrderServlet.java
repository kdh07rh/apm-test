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

public class OrderServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try {
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Order List - APM Test</title>");
            out.println("<link rel='stylesheet' href='css/style.css'>");
            out.println("</head>");
            out.println("<body>");
            out.println("<div class='container'>");
            out.println("<h1>Order List</h1>");
            out.println("<nav><a href='index.jsp'>Home</a> | <a href='users'>Users</a> | <a href='orders'>Orders</a> | <a href='api/test'>API Test</a></nav>");

            Connection conn = null;
            Statement stmt = null;
            ResultSet rs = null;

            try {
                conn = DatabaseUtil.getConnection();
                stmt = conn.createStatement();

                // JOIN 쿼리로 사용자 정보와 함께 조회
                String sql = "SELECT o.id, o.product_name, o.amount, o.order_date, " +
                           "u.username, u.email " +
                           "FROM orders o " +
                           "JOIN users u ON o.user_id = u.id " +
                           "ORDER BY o.order_date DESC";
                rs = stmt.executeQuery(sql);

                out.println("<table>");
                out.println("<thead>");
                out.println("<tr><th>Order ID</th><th>Product</th><th>Amount</th><th>Customer</th><th>Email</th><th>Order Date</th></tr>");
                out.println("</thead>");
                out.println("<tbody>");

                int count = 0;
                double total = 0.0;

                while (rs.next()) {
                    count++;
                    double amount = rs.getDouble("amount");
                    total += amount;

                    out.println("<tr>");
                    out.println("<td>" + rs.getInt("id") + "</td>");
                    out.println("<td>" + rs.getString("product_name") + "</td>");
                    out.println("<td class='amount'>$" + String.format("%.2f", amount) + "</td>");
                    out.println("<td>" + rs.getString("username") + "</td>");
                    out.println("<td>" + rs.getString("email") + "</td>");
                    out.println("<td>" + rs.getTimestamp("order_date") + "</td>");
                    out.println("</tr>");
                }

                out.println("</tbody>");
                out.println("<tfoot>");
                out.println("<tr class='total'><td colspan='2'>Total</td><td class='amount'>$" + String.format("%.2f", total) + "</td><td colspan='3'></td></tr>");
                out.println("</tfoot>");
                out.println("</table>");
                out.println("<p class='info'>Total " + count + " orders found. Total amount: $" + String.format("%.2f", total) + "</p>");

            } catch (Exception e) {
                out.println("<div class='error'>");
                out.println("<h2>Database Error</h2>");
                out.println("<p>" + e.getMessage() + "</p>");
                out.println("</div>");
                e.printStackTrace();
            } finally {
                try {
                    if (rs != null) rs.close();
                    if (stmt != null) stmt.close();
                    if (conn != null) DatabaseUtil.closeConnection(conn);
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }

            out.println("</div>");
            out.println("</body>");
            out.println("</html>");

        } finally {
            out.close();
        }
    }
}
