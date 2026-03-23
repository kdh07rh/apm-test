package com.example.apm.servlet;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

public class SlowExternalServlet extends HttpServlet {

    private static final long DEFAULT_DELAY_MS = 1_000L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        long delayMs = parseLongParameter(request.getParameter("ms"), DEFAULT_DELAY_MS);
        if (delayMs < 0) {
            delayMs = 0;
        }

        int status = parseStatus(request.getParameter("status"));
        long started = System.currentTimeMillis();
        boolean slept = false;
        try {
            Thread.sleep(delayMs);
            slept = true;
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }

        long elapsed = System.currentTimeMillis() - started;
        response.setContentType("text/plain;charset=UTF-8");
        response.setStatus(status);
        response.setHeader("X-Slow-Time", String.valueOf(elapsed));
        response.setHeader("X-Requested-Delay", String.valueOf(delayMs));

        PrintWriter out = response.getWriter();
        out.println("slow-endpoint");
        out.println("requested_ms=" + delayMs);
        out.println("slept=" + slept);
        out.println("elapsed_ms=" + elapsed);
        out.println("status=" + status);
    }

    private long parseLongParameter(String value, long fallback) {
        if (value == null || value.trim().isEmpty()) {
            return fallback;
        }
        try {
            return Long.parseLong(value.trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    private int parseStatus(String value) {
        if (value == null || value.trim().isEmpty()) {
            return HttpServletResponse.SC_OK;
        }
        try {
            int status = Integer.parseInt(value.trim());
            if (status < 100 || status > 599) {
                return HttpServletResponse.SC_OK;
            }
            return status;
        } catch (NumberFormatException e) {
            return HttpServletResponse.SC_OK;
        }
    }
}
