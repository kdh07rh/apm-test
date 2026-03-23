package com.example.apm.util;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class SchemaInitializer {

    public static void main(String[] args) throws Exception {
        try (Connection conn = DatabaseUtil.getConnection();
             Statement stmt = conn.createStatement()) {

            stmt.execute("CREATE TABLE IF NOT EXISTS users (" +
                    "id SERIAL PRIMARY KEY, " +
                    "username VARCHAR(100) NOT NULL, " +
                    "email VARCHAR(100) NOT NULL, " +
                    "created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP" +
                    ")");

            stmt.execute("CREATE TABLE IF NOT EXISTS orders (" +
                    "id SERIAL PRIMARY KEY, " +
                    "user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE, " +
                    "product_name VARCHAR(200) NOT NULL, " +
                    "amount NUMERIC(10,2) NOT NULL, " +
                    "order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP" +
                    ")");

            ensureSampleData(stmt);
        }
    }

    private static void ensureSampleData(Statement stmt) throws SQLException {
        if (isTableEmpty(stmt, "users")) {
            stmt.executeUpdate("INSERT INTO users (username, email) VALUES " +
                    "('admin', 'admin@example.com')," +
                    "('user1', 'user1@example.com')," +
                    "('user2', 'user2@example.com')");
        }

        if (isTableEmpty(stmt, "orders")) {
            stmt.executeUpdate("INSERT INTO orders (user_id, product_name, amount) VALUES " +
                    "(1, 'Premium Subscription', 499.99)," +
                    "(2, 'Data Analytics Package', 350.50)," +
                    "(3, 'Support Add-on', 450.01)");
        }
    }

    private static boolean isTableEmpty(Statement stmt, String table) throws SQLException {
        try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM " + table)) {
            rs.next();
            return rs.getInt(1) == 0;
        }
    }
}
