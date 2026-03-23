package com.example.apm.stress;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;

public class InfiniteLoopServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String durationParam = request.getParameter("duration");
        int durationSeconds = 30; // default 30 seconds

        if (durationParam != null) {
            try {
                durationSeconds = Integer.parseInt(durationParam);
                if (durationSeconds > 120) durationSeconds = 120; // max 2 minutes
            } catch (NumberFormatException e) {
                durationSeconds = 30;
            }
        }

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<html><head><title>Infinite Loop Test</title></head><body>");
        out.println("<h1>CPU Intensive Infinite Loop Test</h1>");
        out.println("<p>Duration: " + durationSeconds + " seconds</p>");

        long startTime = System.currentTimeMillis();
        long endTime = startTime + (durationSeconds * 1000L);
        long iterations = 0;

        out.println("<p>Starting CPU-intensive loop at: " + new java.util.Date(startTime) + "</p>");
        out.flush();

        // CPU-intensive loop
        while (System.currentTimeMillis() < endTime) {
            // Perform CPU-intensive operations
            double result = 0;
            for (int i = 0; i < 100000; i++) {
                result += Math.sin(i) * Math.cos(i) * Math.tan(i % 89 + 1);
            }
            iterations++;

            // Prevent compiler optimization
            if (result == Double.MAX_VALUE) {
                out.println("<!-- " + result + " -->");
            }
        }

        long actualDuration = System.currentTimeMillis() - startTime;

        out.println("<p>Loop completed!</p>");
        out.println("<p>Total iterations: " + iterations + "</p>");
        out.println("<p>Actual duration: " + actualDuration + " ms</p>");
        out.println("<p>Ended at: " + new java.util.Date() + "</p>");
        out.println("</body></html>");
    }
}
