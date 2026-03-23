package com.example.apm.stress;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;
import java.util.concurrent.locks.*;
import java.util.Date;
import java.text.SimpleDateFormat;

public class LockContentionServlet extends HttpServlet {

    // Shared lock for contention simulation
    private static final ReentrantLock sharedLock = new ReentrantLock(true); // fair lock
    private static final Object syncLock = new Object();

    private static volatile int lockHoldCount = 0;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String lockType = request.getParameter("type");
        if (lockType == null) lockType = "reentrant";

        String holdTimeParam = request.getParameter("hold");
        int holdTimeMs = 5000; // default 5 seconds

        if (holdTimeParam != null) {
            try {
                holdTimeMs = Integer.parseInt(holdTimeParam);
                if (holdTimeMs > 30000) holdTimeMs = 30000; // max 30 seconds
            } catch (NumberFormatException e) {
                holdTimeMs = 5000;
            }
        }

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        SimpleDateFormat sdf = new SimpleDateFormat("HH:mm:ss.SSS");

        out.println("<html><head><title>Lock Contention Test</title></head><body>");
        out.println("<h1>Lock Contention Test</h1>");
        out.println("<p>Lock Type: " + lockType + "</p>");
        out.println("<p>Hold Time: " + holdTimeMs + " ms</p>");
        out.println("<p>Thread: " + Thread.currentThread().getName() + "</p>");

        long waitStart = System.currentTimeMillis();

        try {
            if ("synchronized".equals(lockType)) {
                synchronizedLock(out, sdf, holdTimeMs);
            } else {
                reentrantLock(out, sdf, holdTimeMs);
            }
        } catch (InterruptedException e) {
            out.println("<p style='color:red;'>Interrupted while waiting for lock</p>");
        }

        long totalTime = System.currentTimeMillis() - waitStart;
        out.println("<hr>");
        out.println("<p>Total time (wait + hold): " + totalTime + " ms</p>");
        out.println("<p>Current lock hold count: " + lockHoldCount + "</p>");
        out.println("</body></html>");
    }

    private void reentrantLock(PrintWriter out, SimpleDateFormat sdf, int holdTimeMs)
            throws InterruptedException {

        out.println("<h2>ReentrantLock Contention</h2>");
        out.println("<p>Waiting for lock at: " + sdf.format(new Date()) + "</p>");
        out.flush();

        long waitStart = System.currentTimeMillis();
        sharedLock.lock();
        long waitTime = System.currentTimeMillis() - waitStart;

        try {
            lockHoldCount++;
            out.println("<p style='color:green;'>Lock acquired at: " + sdf.format(new Date()) + "</p>");
            out.println("<p>Wait time: " + waitTime + " ms</p>");
            out.println("<p>Queue length: " + sharedLock.getQueueLength() + "</p>");
            out.flush();

            // Simulate work while holding lock
            Thread.sleep(holdTimeMs);

            out.println("<p style='color:blue;'>Lock released at: " + sdf.format(new Date()) + "</p>");
        } finally {
            lockHoldCount--;
            sharedLock.unlock();
        }
    }

    private void synchronizedLock(PrintWriter out, SimpleDateFormat sdf, int holdTimeMs)
            throws InterruptedException {

        out.println("<h2>Synchronized Block Contention</h2>");
        out.println("<p>Waiting for lock at: " + sdf.format(new Date()) + "</p>");
        out.flush();

        long waitStart = System.currentTimeMillis();

        synchronized (syncLock) {
            long waitTime = System.currentTimeMillis() - waitStart;
            lockHoldCount++;

            try {
                out.println("<p style='color:green;'>Lock acquired at: " + sdf.format(new Date()) + "</p>");
                out.println("<p>Wait time: " + waitTime + " ms</p>");
                out.flush();

                // Simulate work while holding lock
                Thread.sleep(holdTimeMs);

                out.println("<p style='color:blue;'>Lock released at: " + sdf.format(new Date()) + "</p>");
            } finally {
                lockHoldCount--;
            }
        }
    }
}
