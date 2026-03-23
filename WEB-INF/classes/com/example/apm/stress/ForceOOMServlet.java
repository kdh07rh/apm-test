package com.example.apm.stress;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;
import java.util.*;

public class ForceOOMServlet extends HttpServlet {

    private static List<byte[]> staticLeakList = new ArrayList<>();
    private List<byte[]> normalAllocations = new ArrayList<>();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) action = "status";

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        Runtime runtime = Runtime.getRuntime();
        long usedBefore = (runtime.totalMemory() - runtime.freeMemory()) / (1024 * 1024);

        out.println("<html><head><title>Force OOM Test</title></head><body>");
        out.println("<h1>Force OOM Test - Action: " + action + "</h1>");

        try {
            switch (action) {
                case "gradual":
                    gradualAllocation(out);
                    break;
                case "static":
                    staticLeak(out);
                    break;
                case "infinite":
                    infiniteAllocation(out);
                    break;
                case "instant":
                    instantOOM(out);
                    break;
                case "normal-usage":
                    normalUsage(out);
                    break;
                case "cleanup":
                    String type = request.getParameter("type");
                    cleanup(out, type);
                    break;
                case "status":
                default:
                    showStatus(out);
                    break;
            }
        } catch (OutOfMemoryError e) {
            out.println("<p style='color:red;font-weight:bold;'>OOM ERROR: " + e.getMessage() + "</p>");
            response.setStatus(500);
        }

        long usedAfter = (runtime.totalMemory() - runtime.freeMemory()) / (1024 * 1024);
        long maxMemory = runtime.maxMemory() / (1024 * 1024);
        double usagePercent = (double) usedAfter / maxMemory * 100;

        out.println("<hr>");
        out.println("<h3>Memory Status</h3>");
        out.println("<p>Used Before: " + usedBefore + " MB</p>");
        out.println("<p>Used After: " + usedAfter + " MB</p>");
        out.println("<p>Max Memory: " + maxMemory + " MB</p>");
        out.println("<p>Usage Percent: " + String.format("%.2f", usagePercent) + "%</p>");
        out.println("<p>Static Leak Size: " + staticLeakList.size() + " blocks</p>");
        out.println("</body></html>");
    }

    private void gradualAllocation(PrintWriter out) throws OutOfMemoryError {
        out.println("<h2>Gradual Memory Allocation (5MB per request)</h2>");

        byte[] block = new byte[5 * 1024 * 1024]; // 5MB
        Arrays.fill(block, (byte) 1);
        normalAllocations.add(block);

        out.println("<p>Allocated 5MB block. Total normal allocations: " + normalAllocations.size() + "</p>");
        out.println("<p>leakSize: " + (normalAllocations.size() * 5) + " MB</p>");
    }

    private void staticLeak(PrintWriter out) throws OutOfMemoryError {
        out.println("<h2>Static Memory Leak (10MB per request)</h2>");

        byte[] block = new byte[10 * 1024 * 1024]; // 10MB
        Arrays.fill(block, (byte) 2);
        staticLeakList.add(block);

        out.println("<p>Added 10MB to static leak. Total static leak: " + staticLeakList.size() + " blocks</p>");
        out.println("<p>leakSize: " + (staticLeakList.size() * 10) + " MB</p>");
    }

    private void infiniteAllocation(PrintWriter out) throws OutOfMemoryError {
        out.println("<h2>Infinite Memory Allocation</h2>");

        List<byte[]> infiniteList = new ArrayList<>();
        int count = 0;

        while (true) {
            byte[] block = new byte[50 * 1024 * 1024]; // 50MB chunks
            Arrays.fill(block, (byte) 3);
            infiniteList.add(block);
            count++;
            out.println("<p>Allocated block #" + count + " (50MB)</p>");
            out.flush();
        }
    }

    private void instantOOM(PrintWriter out) throws OutOfMemoryError {
        out.println("<h2>Instant OOM (2GB allocation attempt)</h2>");

        byte[] hugeBlock = new byte[2 * 1024 * 1024 * 1024]; // 2GB
        Arrays.fill(hugeBlock, (byte) 4);

        out.println("<p>Allocated 2GB block</p>");
    }

    private void normalUsage(PrintWriter out) {
        out.println("<h2>Normal Large Data Processing</h2>");

        List<String> tempData = new ArrayList<>();
        for (int i = 0; i < 10000; i++) {
            tempData.add("Data item " + i + " - " + UUID.randomUUID().toString());
        }

        out.println("<p>Processed " + tempData.size() + " items</p>");
        out.println("<p>Memory used temporarily for processing</p>");
    }

    private void cleanup(PrintWriter out, String type) {
        out.println("<h2>Memory Cleanup</h2>");

        if ("all".equals(type) || type == null) {
            int staticCount = staticLeakList.size();
            int normalCount = normalAllocations.size();
            staticLeakList.clear();
            normalAllocations.clear();
            System.gc();
            out.println("<p>Cleared " + staticCount + " static blocks and " + normalCount + " normal blocks</p>");
        } else if ("normal".equals(type)) {
            int normalCount = normalAllocations.size();
            normalAllocations.clear();
            System.gc();
            out.println("<p>Cleared " + normalCount + " normal blocks (static leak preserved)</p>");
        } else if ("static".equals(type)) {
            int staticCount = staticLeakList.size();
            staticLeakList.clear();
            System.gc();
            out.println("<p>Cleared " + staticCount + " static blocks</p>");
        }

        out.println("<p>GC requested</p>");
    }

    private void showStatus(PrintWriter out) {
        Runtime runtime = Runtime.getRuntime();
        long used = (runtime.totalMemory() - runtime.freeMemory()) / (1024 * 1024);
        long max = runtime.maxMemory() / (1024 * 1024);
        double percent = (double) used / max * 100;

        out.println("<h2>Current Memory Status</h2>");
        out.println("<p>메모리 사용량: " + used + " MB / " + max + " MB (" + String.format("%.2f", percent) + "%)</p>");
        out.println("<p>Static Leak Blocks: " + staticLeakList.size() + "</p>");
        out.println("<p>Normal Allocation Blocks: " + normalAllocations.size() + "</p>");
        out.println("<p>Estimated Leak Size: " + ((staticLeakList.size() * 10) + (normalAllocations.size() * 5)) + " MB</p>");
    }
}
