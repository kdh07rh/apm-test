package com.example.apm.servlet;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.Date;
import java.lang.management.ManagementFactory;
import java.lang.management.GarbageCollectorMXBean;
import java.lang.management.MemoryMXBean;
import java.lang.management.MemoryUsage;
import java.net.InetAddress;

public class HealthCheckServlet extends HttpServlet {
    private static final String VERSION = "21.0-second-change";
    private static final long START_TIME = System.currentTimeMillis();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        long uptime = ManagementFactory.getRuntimeMXBean().getUptime() / 1000;
        int cpuCount = Runtime.getRuntime().availableProcessors();
        int threadCount = Thread.activeCount();
        String osName = System.getProperty("os.name");
        String jvmVersion = System.getProperty("java.version");
        String hostname = InetAddress.getLocalHost().getHostName();
        long gcCount = 0;
        long gcTime = 0;
        for (GarbageCollectorMXBean gc : ManagementFactory.getGarbageCollectorMXBeans()) {
            gcCount += gc.getCollectionCount();
            gcTime += gc.getCollectionTime();
        }
        MemoryMXBean memBean = ManagementFactory.getMemoryMXBean();
        MemoryUsage heap = memBean.getHeapMemoryUsage();
        MemoryUsage nonHeap = memBean.getNonHeapMemoryUsage();
        long servletUptime = (System.currentTimeMillis() - START_TIME) / 1000;
        out.println("{");
        out.println("  \"status\": \"healthy\",");
        out.println("  \"version\": \"" + VERSION + "\",");
        out.println("  \"hostname\": \"" + hostname + "\",");
        out.println("  \"timestamp\": \"" + new Date() + "\",");
        out.println("  \"os\": \"" + osName + "\",");
        out.println("  \"jvm\": \"" + jvmVersion + "\",");
        out.println("  \"jvmUptimeSeconds\": " + uptime + ",");
        out.println("  \"servletUptimeSeconds\": " + servletUptime + ",");
        out.println("  \"cpuCores\": " + cpuCount + ",");
        out.println("  \"activeThreads\": " + threadCount + ",");
        out.println("  \"gc\": { \"count\": " + gcCount + ", \"timeMs\": " + gcTime + " },");
        out.println("  \"heapMemory\": { \"used\": " + heap.getUsed() + ", \"max\": " + heap.getMax() + " },");
        out.println("  \"nonHeapMemory\": { \"used\": " + nonHeap.getUsed() + ", \"max\": " + nonHeap.getMax() + " }");
        out.println("}");
    }
}
