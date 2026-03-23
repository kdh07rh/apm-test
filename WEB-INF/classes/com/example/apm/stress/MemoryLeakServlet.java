package com.example.apm.stress;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;
import java.util.*;

public class MemoryLeakServlet extends HttpServlet {

    private static List<byte[]> leakList = Collections.synchronizedList(new ArrayList<>());
    private static Map<String, Object> leakMap = Collections.synchronizedMap(new HashMap<>());

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) action = "leak";

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<html><head><title>Memory Leak Test</title></head><body>");
        out.println("<h1>Memory Leak Simulation - Action: " + action + "</h1>");

        Runtime runtime = Runtime.getRuntime();

        try {
            switch (action) {
                case "leak":
                    simulateLeak(out);
                    break;
                case "status":
                    showStatus(out, runtime);
                    break;
                case "cleanup":
                    cleanup(out);
                    break;
                default:
                    simulateLeak(out);
            }
        } catch (OutOfMemoryError e) {
            out.println("<p style='color:red;'>OutOfMemoryError: " + e.getMessage() + "</p>");
            response.setStatus(500);
        }

        // Memory info
        long used = (runtime.totalMemory() - runtime.freeMemory()) / (1024 * 1024);
        long max = runtime.maxMemory() / (1024 * 1024);
        double percent = (double) used / max * 100;

        out.println("<hr>");
        out.println("<h3>Memory Info</h3>");
        out.println("<p>Leaked Memory: <span id='leakSize'>" + (leakList.size() * 2) + "</span> MB</p>");
        out.println("<p>Used Memory: " + used + " MB</p>");
        out.println("<p>Max Memory: " + max + " MB</p>");
        out.println("<p>Usage Percent: <span id='memoryUsagePercent'>" + String.format("%.2f", percent) + "</span>%</p>");
        out.println("</body></html>");
    }

    private void simulateLeak(PrintWriter out) {
        // Allocate 2MB per request (simulating gradual leak)
        byte[] leak = new byte[2 * 1024 * 1024];
        Arrays.fill(leak, (byte) 0xFF);
        leakList.add(leak);

        // Also add to map to simulate different leak patterns
        String key = "leak_" + System.currentTimeMillis() + "_" + UUID.randomUUID().toString();
        leakMap.put(key, new byte[512 * 1024]); // 512KB

        out.println("<p>Leaked 2MB (list) + 512KB (map)</p>");
        out.println("<p>Total leaked blocks: " + leakList.size() + "</p>");
        out.println("<p>Total map entries: " + leakMap.size() + "</p>");
    }

    private void showStatus(PrintWriter out, Runtime runtime) {
        long used = (runtime.totalMemory() - runtime.freeMemory()) / (1024 * 1024);
        long max = runtime.maxMemory() / (1024 * 1024);
        double percent = (double) used / max * 100;

        out.println("<h2>Current Leak Status</h2>");
        out.println("<p>Leak List Size: " + leakList.size() + " blocks</p>");
        out.println("<p>Leak Map Size: " + leakMap.size() + " entries</p>");
        out.println("<p>Estimated Leak: " + ((leakList.size() * 2) + (leakMap.size() / 2)) + " MB</p>");
        out.println("<p>Memory Usage: " + used + " MB / " + max + " MB (" + String.format("%.2f", percent) + "%)</p>");
    }

    private void cleanup(PrintWriter out) {
        int listSize = leakList.size();
        int mapSize = leakMap.size();

        leakList.clear();
        leakMap.clear();
        System.gc();

        out.println("<h2>Cleanup Complete</h2>");
        out.println("<p>Cleared " + listSize + " list blocks</p>");
        out.println("<p>Cleared " + mapSize + " map entries</p>");
        out.println("<p>GC requested</p>");
    }
}
