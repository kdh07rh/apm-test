package com.example.apm.stress;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;

public class SlowResponseServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String delayParam = request.getParameter("delay");
        int delaySeconds = 5; // default 5 seconds

        if (delayParam != null) {
            try {
                delaySeconds = Integer.parseInt(delayParam);
                if (delaySeconds > 300) delaySeconds = 300; // max 5 minutes
            } catch (NumberFormatException e) {
                delaySeconds = 5;
            }
        }

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<html><head><title>Slow Response Test</title></head><body>");
        out.println("<h1>Slow Response Simulation</h1>");
        out.println("<p>Configured delay: " + delaySeconds + " seconds</p>");
        out.println("<p>Started at: " + new java.util.Date() + "</p>");
        out.flush();

        try {
            Thread.sleep(delaySeconds * 1000L);
        } catch (InterruptedException e) {
            out.println("<p style='color:orange;'>Sleep interrupted</p>");
        }

        out.println("<p>Completed at: " + new java.util.Date() + "</p>");
        out.println("<p style='color:green;'>Response delivered after " + delaySeconds + " second delay</p>");
        out.println("</body></html>");
    }
}
