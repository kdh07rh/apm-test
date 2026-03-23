<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TPS 부하 테스트 - APM Test Application</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        :root {
            --primary: #7c3aed;
            --primary-light: #a78bfa;
            --primary-dark: #5b21b6;
            --accent: #6366f1;
            --bg-dark: #0f0b1a;
            --bg-card: #1a1128;
            --bg-card-hover: #231740;
            --border: #2d2248;
            --text: #e2e0ea;
            --text-dim: #9891a8;
            --success: #22c55e;
            --error: #ef4444;
            --warning: #f59e0b;
            --info: #3b82f6;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Segoe UI', -apple-system, BlinkMacSystemFont, sans-serif;
            background: var(--bg-dark);
            color: var(--text);
            min-height: 100vh;
            line-height: 1.6;
        }

        /* Navigation */
        .nav-bar {
            background: linear-gradient(135deg, var(--primary-dark), var(--accent));
            padding: 0 24px;
            display: flex;
            align-items: center;
            height: 56px;
            box-shadow: 0 2px 12px rgba(124,58,237,0.3);
            position: sticky;
            top: 0;
            z-index: 100;
        }
        .nav-bar .brand {
            font-size: 18px;
            font-weight: 700;
            color: #fff;
            margin-right: 40px;
            letter-spacing: -0.3px;
        }
        .nav-bar a {
            color: rgba(255,255,255,0.75);
            text-decoration: none;
            padding: 16px 16px;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.2s;
            border-bottom: 2px solid transparent;
            display: flex;
            align-items: center;
            height: 56px;
        }
        .nav-bar a:hover { color: #fff; background: rgba(255,255,255,0.08); }
        .nav-bar a.active {
            color: #fff;
            border-bottom-color: #fff;
            background: rgba(255,255,255,0.1);
        }

        /* Layout */
        .container {
            max-width: 1440px;
            margin: 0 auto;
            padding: 24px;
        }
        .page-header {
            margin-bottom: 24px;
        }
        .page-header h1 {
            font-size: 28px;
            font-weight: 700;
            background: linear-gradient(135deg, var(--primary-light), var(--accent));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        .page-header p {
            color: var(--text-dim);
            font-size: 14px;
            margin-top: 4px;
        }

        /* Grid */
        .grid-2 { display: grid; grid-template-columns: 380px 1fr; gap: 24px; }
        .grid-3 { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; }
        .grid-4 { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; }

        /* Cards */
        .card {
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
        }
        .card-title {
            font-size: 13px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            color: var(--primary-light);
            margin-bottom: 16px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .card-title::before {
            content: '';
            width: 3px;
            height: 14px;
            background: var(--primary);
            border-radius: 2px;
        }

        /* Form Controls */
        .form-group { margin-bottom: 14px; }
        .form-group label {
            display: block;
            font-size: 12px;
            font-weight: 600;
            color: var(--text-dim);
            margin-bottom: 5px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .form-group input[type="number"],
        .form-group input[type="text"] {
            width: 100%;
            padding: 8px 12px;
            background: rgba(255,255,255,0.05);
            border: 1px solid var(--border);
            border-radius: 8px;
            color: var(--text);
            font-size: 14px;
            transition: border-color 0.2s;
        }
        .form-group input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(124,58,237,0.15);
        }
        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 12px;
        }

        /* Checkboxes */
        .endpoint-list { max-height: 400px; overflow-y: auto; }
        .endpoint-item {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 6px 8px;
            border-radius: 6px;
            transition: background 0.15s;
            cursor: pointer;
        }
        .endpoint-item:hover { background: rgba(255,255,255,0.04); }
        .endpoint-item input[type="checkbox"] {
            accent-color: var(--primary);
            width: 16px;
            height: 16px;
            cursor: pointer;
        }
        .endpoint-item label {
            font-size: 12px;
            color: var(--text);
            cursor: pointer;
            flex: 1;
        }
        .endpoint-item .method {
            font-size: 10px;
            font-weight: 700;
            padding: 2px 6px;
            border-radius: 4px;
            background: rgba(34,197,94,0.15);
            color: var(--success);
            flex-shrink: 0;
        }

        /* Buttons */
        .btn {
            padding: 8px 20px;
            border: none;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .btn:disabled { opacity: 0.5; cursor: not-allowed; }
        .btn-primary {
            background: linear-gradient(135deg, var(--primary), var(--accent));
            color: #fff;
            box-shadow: 0 2px 8px rgba(124,58,237,0.3);
        }
        .btn-primary:hover:not(:disabled) { transform: translateY(-1px); box-shadow: 0 4px 12px rgba(124,58,237,0.4); }
        .btn-danger { background: rgba(239,68,68,0.15); color: var(--error); border: 1px solid rgba(239,68,68,0.3); }
        .btn-danger:hover:not(:disabled) { background: rgba(239,68,68,0.25); }
        .btn-secondary { background: rgba(255,255,255,0.08); color: var(--text); border: 1px solid var(--border); }
        .btn-secondary:hover:not(:disabled) { background: rgba(255,255,255,0.12); }
        .btn-sm { padding: 5px 12px; font-size: 11px; }
        .btn-group { display: flex; gap: 8px; flex-wrap: wrap; }

        /* Select */
        select {
            width: 100%;
            padding: 8px 12px;
            background: rgba(255,255,255,0.05);
            border: 1px solid var(--border);
            border-radius: 8px;
            color: var(--text);
            font-size: 14px;
        }
        select:focus { outline: none; border-color: var(--primary); }

        /* Metric Cards */
        .metric-card {
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: 10px;
            padding: 16px;
            text-align: center;
        }
        .metric-card .metric-label {
            font-size: 11px;
            color: var(--text-dim);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 6px;
        }
        .metric-card .metric-value {
            font-size: 28px;
            font-weight: 700;
            font-variant-numeric: tabular-nums;
        }
        .metric-card .metric-unit {
            font-size: 12px;
            color: var(--text-dim);
            margin-top: 2px;
        }
        .metric-card.highlight { border-color: var(--primary); box-shadow: 0 0 16px rgba(124,58,237,0.15); }

        /* Status */
        .status-bar {
            display: flex;
            align-items: center;
            gap: 16px;
            margin-bottom: 20px;
            padding: 12px 20px;
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: 10px;
        }
        .status-indicator {
            width: 10px;
            height: 10px;
            border-radius: 50%;
            flex-shrink: 0;
        }
        .status-idle { background: var(--text-dim); }
        .status-running { background: var(--success); animation: pulse 1.5s infinite; }
        .status-completed { background: var(--info); }
        .status-stopped { background: var(--warning); }
        .status-error { background: var(--error); }
        @keyframes pulse { 0%,100%{ opacity:1; } 50%{ opacity:0.4; } }

        .status-text {
            font-size: 14px;
            font-weight: 600;
        }

        /* Progress Bar */
        .progress-container {
            flex: 1;
            height: 8px;
            background: rgba(255,255,255,0.08);
            border-radius: 4px;
            overflow: hidden;
        }
        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, var(--primary), var(--accent));
            border-radius: 4px;
            transition: width 0.3s;
            width: 0%;
        }
        .progress-time {
            font-size: 13px;
            font-variant-numeric: tabular-nums;
            color: var(--text-dim);
            white-space: nowrap;
        }

        /* Charts */
        .chart-container {
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
        }
        .chart-container canvas {
            width: 100% !important;
            height: 200px !important;
        }
        .chart-header {
            font-size: 13px;
            font-weight: 600;
            color: var(--primary-light);
            margin-bottom: 12px;
        }

        /* Results Table */
        .results-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
        }
        .results-table th {
            text-align: left;
            padding: 10px 14px;
            background: rgba(124,58,237,0.1);
            color: var(--primary-light);
            font-weight: 600;
            font-size: 11px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 1px solid var(--border);
        }
        .results-table td {
            padding: 10px 14px;
            border-bottom: 1px solid rgba(255,255,255,0.04);
            font-variant-numeric: tabular-nums;
        }
        .results-table tr:hover td { background: rgba(255,255,255,0.02); }

        /* Endpoint breakdown */
        .endpoint-breakdown {
            max-height: 300px;
            overflow-y: auto;
        }
        .ep-row {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 8px 0;
            border-bottom: 1px solid rgba(255,255,255,0.04);
            font-size: 12px;
        }
        .ep-row .ep-name { flex: 1; color: var(--text-dim); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .ep-row .ep-count { font-weight: 600; min-width: 50px; text-align: right; }
        .ep-row .ep-bar-container { width: 100px; height: 6px; background: rgba(255,255,255,0.06); border-radius: 3px; overflow: hidden; }
        .ep-row .ep-bar { height: 100%; background: var(--primary); border-radius: 3px; transition: width 0.3s; }

        /* Scrollbar */
        ::-webkit-scrollbar { width: 6px; }
        ::-webkit-scrollbar-track { background: transparent; }
        ::-webkit-scrollbar-thumb { background: rgba(255,255,255,0.12); border-radius: 3px; }
        ::-webkit-scrollbar-thumb:hover { background: rgba(255,255,255,0.2); }

        /* Section spacing */
        .section-gap { margin-top: 24px; }
        .dashboard-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-top: 16px; }
        .full-width { grid-column: 1 / -1; }

        /* Toast / notification */
        .toast {
            position: fixed;
            bottom: 24px;
            right: 24px;
            padding: 12px 20px;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 500;
            z-index: 1000;
            transform: translateY(100px);
            opacity: 0;
            transition: all 0.3s;
        }
        .toast.show { transform: translateY(0); opacity: 1; }
        .toast-success { background: rgba(34,197,94,0.9); color: #fff; }
        .toast-error { background: rgba(239,68,68,0.9); color: #fff; }

        /* Custom endpoint add row */
        .add-endpoint-row {
            display: flex;
            gap: 8px;
            margin-top: 10px;
        }
        .add-endpoint-row input { flex: 1; }

        /* Scenario Presets */
        .preset-section { margin-top: 0; }
        .preset-section .card-title { margin-bottom: 10px; }
        .preset-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 8px;
        }
        .preset-btn {
            display: flex;
            flex-direction: column;
            align-items: flex-start;
            padding: 10px 12px;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: var(--bg-card);
            color: var(--text);
            cursor: pointer;
            transition: all 0.2s;
            text-align: left;
            font-size: 12px;
        }
        .preset-btn:hover {
            border-color: var(--primary);
            background: var(--bg-card-hover);
            transform: translateY(-1px);
        }
        .preset-btn .preset-icon { font-size: 18px; margin-bottom: 4px; }
        .preset-btn .preset-name { font-weight: 600; font-size: 13px; color: var(--text); }
        .preset-btn .preset-desc { color: var(--text-dim); font-size: 11px; margin-top: 2px; line-height: 1.3; }
        .endpoint-separator {
            font-size: 11px;
            font-weight: 600;
            color: var(--primary-light);
            padding: 8px 8px 4px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-top: 1px solid var(--border);
            margin-top: 4px;
        }

        @media (max-width: 1200px) {
            .grid-2 { grid-template-columns: 1fr; }
            .grid-4 { grid-template-columns: repeat(2, 1fr); }
        }
        @media (max-width: 768px) {
            .grid-3, .grid-4 { grid-template-columns: 1fr; }
            .dashboard-grid { grid-template-columns: 1fr; }
            .nav-bar { overflow-x: auto; }
        }
    </style>
</head>
<body>

<!-- Navigation -->
<nav class="nav-bar">
    <span class="brand">APM Test</span>
    <a href="/apm-test/">Home</a>
    <a href="/apm-test/demo/home">지연 테스트</a>
    <a href="/apm-test/latency-controller.jsp">Latency Controller</a>
    <a href="/apm-test/tps-test.jsp" class="active">TPS 부하 테스트</a>
</nav>

<div class="container">
    <div class="page-header">
        <h1>TPS 부하 테스트</h1>
        <p>브라우저 기반 초당 트랜잭션 부하 테스트 도구 - 대상 엔드포인트에 설정된 TPS로 요청을 발생시킵니다.</p>
    </div>

    <!-- Status Bar -->
    <div class="status-bar">
        <div class="status-indicator status-idle" id="statusDot"></div>
        <span class="status-text" id="statusText">대기 중</span>
        <div class="progress-container">
            <div class="progress-fill" id="progressBar"></div>
        </div>
        <span class="progress-time" id="progressTime">0s / 0s</span>
        <div class="btn-group">
            <button class="btn btn-primary" id="btnStart" onclick="startTest()">&#9654; 시작</button>
            <button class="btn btn-danger" id="btnStop" onclick="stopTest()" disabled>&#9632; 중지</button>
            <button class="btn btn-secondary" id="btnReset" onclick="resetTest()">&#8635; 초기화</button>
        </div>
    </div>

    <div class="grid-2">
        <!-- Left Panel: Configuration -->
        <div>
            <!-- TPS Configuration -->
            <div class="card">
                <div class="card-title">TPS 설정</div>
                <div class="form-row">
                    <div class="form-group">
                        <label>목표 TPS</label>
                        <input type="number" id="targetTps" value="100" min="1" max="5000" step="1">
                    </div>
                    <div class="form-group">
                        <label>테스트 시간 (초)</label>
                        <input type="number" id="duration" value="30" min="1" max="300" step="1">
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>동시 워커 수</label>
                        <input type="number" id="workers" value="10" min="1" max="100" step="1">
                    </div>
                    <div class="form-group">
                        <label>램프업 시간 (초)</label>
                        <input type="number" id="rampUp" value="5" min="0" max="60" step="1">
                    </div>
                </div>
            </div>

            <!-- Endpoint Selection -->
            <div class="card section-gap">
                <div class="card-title">대상 엔드포인트</div>
                <div class="btn-group" style="margin-bottom: 10px;">
                    <button class="btn btn-sm btn-secondary" onclick="selectAllEndpoints(true)">전체 선택</button>
                    <button class="btn btn-sm btn-secondary" onclick="selectAllEndpoints(false)">전체 해제</button>
                </div>
                <div class="endpoint-list" id="endpointList">
                    <!-- Populated by JS -->
                </div>
                <div class="add-endpoint-row">
                    <input type="text" id="customEndpoint" placeholder="사용자 정의 URL (예: /apm-test/api/custom)">
                    <button class="btn btn-sm btn-secondary" onclick="addCustomEndpoint()">+ 추가</button>
                </div>
                <div class="form-group" style="margin-top: 12px;">
                    <label>분배 방식</label>
                    <select id="distribution">
                        <option value="roundrobin">라운드 로빈</option>
                        <option value="random">랜덤</option>
                    </select>
                </div>
            </div>
            <!-- Scenario Presets -->
            <div class="card section-gap preset-section">
                <div class="card-title">시나리오 프리셋</div>
                <div class="preset-grid">
                    <button class="preset-btn" onclick="applyPreset('threadPool')">
                        <span class="preset-icon">🔥</span>
                        <span class="preset-name">스레드풀 고갈</span>
                        <span class="preset-desc">TPS 200 + Slow Method 5초 → 큐 적체</span>
                    </button>
                    <button class="preset-btn" onclick="applyPreset('dbPool')">
                        <span class="preset-icon">🗄️</span>
                        <span class="preset-name">DB 커넥션풀 고갈</span>
                        <span class="preset-desc">TPS 100 + Slow SQL 10초 → DB 병목</span>
                    </button>
                    <button class="preset-btn" onclick="applyPreset('httpQueue')">
                        <span class="preset-icon">🌐</span>
                        <span class="preset-name">HTTP 큐 적체</span>
                        <span class="preset-desc">TPS 150 + Slow HTTP 5초 → 외부호출 병목</span>
                    </button>
                    <button class="preset-btn" onclick="applyPreset('lockContention')">
                        <span class="preset-icon">🔒</span>
                        <span class="preset-name">Lock 경합</span>
                        <span class="preset-desc">TPS 50 + Lock 5초 hold → 스레드 대기</span>
                    </button>
                    <button class="preset-btn" onclick="applyPreset('mixedSlow')">
                        <span class="preset-icon">🎯</span>
                        <span class="preset-name">Mixed 지연</span>
                        <span class="preset-desc">TPS 100 + SQL/HTTP/Method 혼합 지연</span>
                    </button>
                    <button class="preset-btn" onclick="applyPreset('highTpsFast')">
                        <span class="preset-icon">⚡</span>
                        <span class="preset-name">고속 TPS 측정</span>
                        <span class="preset-desc">TPS 1000 + 빠른 엔드포인트 → 최대 처리량</span>
                    </button>
                    <button class="preset-btn" onclick="applyPreset('gradualRamp')">
                        <span class="preset-icon">📈</span>
                        <span class="preset-name">점진적 부하 증가</span>
                        <span class="preset-desc">TPS 500 + 30초 램프업 → 한계점 탐색</span>
                    </button>
                    <button class="preset-btn" onclick="applyPreset('demoMix')">
                        <span class="preset-icon">🎛️</span>
                        <span class="preset-name">Demo 컨트롤러 혼합</span>
                        <span class="preset-desc">TPS 80 + Demo 엔드포인트 mix 모드</span>
                    </button>
                </div>
            </div>
        </div>

        <!-- Right Panel: Dashboard -->
        <div>
            <!-- Key Metrics -->
            <div class="grid-4">
                <div class="metric-card highlight">
                    <div class="metric-label">현재 TPS</div>
                    <div class="metric-value" id="metricCurrentTps">0</div>
                    <div class="metric-unit">req/s</div>
                </div>
                <div class="metric-card">
                    <div class="metric-label">전체 요청</div>
                    <div class="metric-value" id="metricTotalReqs">0</div>
                    <div class="metric-unit">requests</div>
                </div>
                <div class="metric-card">
                    <div class="metric-label">성공</div>
                    <div class="metric-value" id="metricSuccess" style="color:var(--success)">0</div>
                    <div class="metric-unit">2xx 응답</div>
                </div>
                <div class="metric-card">
                    <div class="metric-label">에러</div>
                    <div class="metric-value" id="metricErrors" style="color:var(--error)">0</div>
                    <div class="metric-unit">non-2xx / 실패</div>
                </div>
            </div>

            <div class="grid-4 section-gap">
                <div class="metric-card">
                    <div class="metric-label">평균 응답시간</div>
                    <div class="metric-value" id="metricAvgRt">0</div>
                    <div class="metric-unit">ms</div>
                </div>
                <div class="metric-card">
                    <div class="metric-label">최소 / 최대</div>
                    <div class="metric-value" id="metricMinMax" style="font-size:20px;">- / -</div>
                    <div class="metric-unit">ms</div>
                </div>
                <div class="metric-card">
                    <div class="metric-label">P95 응답시간</div>
                    <div class="metric-value" id="metricP95">0</div>
                    <div class="metric-unit">ms</div>
                </div>
                <div class="metric-card">
                    <div class="metric-label">P99 응답시간</div>
                    <div class="metric-value" id="metricP99">0</div>
                    <div class="metric-unit">ms</div>
                </div>
            </div>

            <!-- Charts -->
            <div class="dashboard-grid">
                <div class="chart-container">
                    <div class="chart-header">실시간 TPS 추이</div>
                    <canvas id="chartTps"></canvas>
                </div>
                <div class="chart-container">
                    <div class="chart-header">응답시간 분포</div>
                    <canvas id="chartRtDist"></canvas>
                </div>
                <div class="chart-container">
                    <div class="chart-header">성공 / 에러 비율</div>
                    <canvas id="chartSuccessError"></canvas>
                </div>
                <div class="chart-container">
                    <div class="chart-header">엔드포인트별 요청 수</div>
                    <div class="endpoint-breakdown" id="endpointBreakdown">
                        <div style="color:var(--text-dim); font-size:13px; padding:20px 0; text-align:center;">테스트를 시작하면 데이터가 표시됩니다.</div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Results Summary -->
    <div class="card section-gap" id="resultsSummary" style="display:none;">
        <div class="card-title">테스트 결과 요약</div>
        <div style="overflow-x: auto;">
            <table class="results-table" id="resultsTable">
                <thead>
                    <tr>
                        <th>항목</th>
                        <th>값</th>
                    </tr>
                </thead>
                <tbody id="resultsBody"></tbody>
            </table>
        </div>
        <div style="margin-top: 16px;">
            <button class="btn btn-secondary" onclick="exportResults()">&#128190; JSON 내보내기</button>
        </div>
    </div>
</div>

<!-- Toast -->
<div class="toast" id="toast"></div>

<script>
(function() {
    'use strict';

    /* ============================================================
       Constants & State
       ============================================================ */
    const BASE_URL = window.location.origin;

    const DEFAULT_ENDPOINTS = [
        // === 기본 (빠른) 엔드포인트 ===
        { url: '/apm-test/health', label: 'Health Check (가장 빠름)', method: 'GET', checked: true, group: 'fast' },
        { url: '/apm-test/api/test', label: 'DB Connection Test', method: 'GET', checked: true, group: 'fast' },
        { url: '/apm-test/api/users', label: 'Users JSON', method: 'GET', checked: true, group: 'fast' },
        { url: '/apm-test/api/orders', label: 'Orders JSON', method: 'GET', checked: false, group: 'fast' },
        { url: '/apm-test/api/stats', label: 'Statistics JSON', method: 'GET', checked: false, group: 'fast' },
        { url: '/apm-test/users', label: 'Users HTML', method: 'GET', checked: false, group: 'fast' },
        { url: '/apm-test/orders', label: 'Orders HTML', method: 'GET', checked: false, group: 'fast' },
        // === 지연 엔드포인트 (큐 적체 유발) ===
        { url: '/apm-test/slow-method.jsp?seconds=5', label: 'Slow Method 5초 (Thread.sleep)', method: 'GET', checked: false, group: 'delay' },
        { url: '/apm-test/slow-method.jsp?seconds=10', label: 'Slow Method 10초', method: 'GET', checked: false, group: 'delay' },
        { url: '/apm-test/slow-sql.jsp?seconds=5', label: 'Slow SQL 5초 (pg_sleep)', method: 'GET', checked: false, group: 'delay' },
        { url: '/apm-test/slow-sql.jsp?seconds=10', label: 'Slow SQL 10초', method: 'GET', checked: false, group: 'delay' },
        { url: '/apm-test/slow-http.jsp?seconds=5&type=internal', label: 'Slow HTTP 5초 (내부호출)', method: 'GET', checked: false, group: 'delay' },
        { url: '/apm-test/slow-http.jsp?seconds=10&type=external', label: 'Slow HTTP 10초 (외부호출)', method: 'GET', checked: false, group: 'delay' },
        { url: '/apm-test/slow-response?delay=5', label: 'Slow Response 5초', method: 'GET', checked: false, group: 'delay' },
        { url: '/apm-test/slow-response?delay=10', label: 'Slow Response 10초', method: 'GET', checked: false, group: 'delay' },
        { url: '/apm-test/slow-query?seconds=5', label: 'Slow Query 5초 (DB)', method: 'GET', checked: false, group: 'delay' },
        // === Demo 컨트롤러 ===
        { url: '/apm-test/demo/home?kind=thread&min=10&max=50', label: 'Demo Thread (빠름 10~50ms)', method: 'GET', checked: false, group: 'demo' },
        { url: '/apm-test/demo/home?kind=thread&min=3000&max=5000', label: 'Demo Thread (느림 3~5초)', method: 'GET', checked: false, group: 'demo' },
        { url: '/apm-test/demo/search?kind=sql&min=2000&max=5000', label: 'Demo SQL (느림 2~5초)', method: 'GET', checked: false, group: 'demo' },
        { url: '/apm-test/demo/order?kind=http&min=2000&max=4000', label: 'Demo HTTP (느림 2~4초)', method: 'GET', checked: false, group: 'demo' },
        { url: '/apm-test/demo/checkout?kind=mix&min=1000&max=3000', label: 'Demo Mix (혼합 1~3초)', method: 'GET', checked: false, group: 'demo' },
        // === 스트레스 (위험) ===
        { url: '/apm-test/lock-contention-test?type=reentrant&hold=5000', label: 'Lock 경합 5초 (ReentrantLock)', method: 'GET', checked: false, group: 'stress' },
        { url: '/apm-test/lock-contention-test?type=synchronized&hold=5000', label: 'Lock 경합 5초 (synchronized)', method: 'GET', checked: false, group: 'stress' },
        { url: '/apm-test/connection-leak-test?action=leak', label: 'DB Connection Leak (주의!)', method: 'GET', checked: false, group: 'stress' }
    ];

    let state = createInitialState();

    function createInitialState() {
        return {
            status: 'idle', // idle | running | completed | stopped
            running: false,
            startTime: null,
            elapsed: 0,
            abortController: null,

            // Metrics
            totalRequests: 0,
            successCount: 0,
            errorCount: 0,
            responseTimes: [],       // all response times for percentile calc
            rtWindow: [],            // rolling 1-second window for current TPS
            perSecondTps: [],        // historical TPS per second
            perSecondRt: [],         // average RT per second
            endpointCounts: {},      // endpoint -> count

            // Chart data
            tpsHistory: [],
            rtDistBuckets: [0,0,0,0,0,0,0], // <10, <50, <100, <200, <500, <1000, 1000+

            // Scheduling
            schedulerInterval: null,
            dashboardInterval: null,
            tokenBucket: { tokens: 0, lastRefill: 0 },
            activeWorkers: 0,
            roundRobinIdx: 0
        };
    }

    /* ============================================================
       Initialize Endpoint List
       ============================================================ */
    var GROUP_LABELS = {
        'fast': '기본 (빠른) 엔드포인트',
        'delay': '지연 엔드포인트 (큐 적체 유발)',
        'demo': 'Demo 컨트롤러',
        'stress': '스트레스 (주의 필요)'
    };

    function renderEndpoints() {
        const list = document.getElementById('endpointList');
        list.innerHTML = '';
        var lastGroup = '';
        DEFAULT_ENDPOINTS.forEach(function(ep, i) {
            if (ep.group && ep.group !== lastGroup) {
                lastGroup = ep.group;
                var sep = document.createElement('div');
                sep.className = 'endpoint-separator';
                sep.textContent = GROUP_LABELS[ep.group] || ep.group;
                list.appendChild(sep);
            }
            const div = document.createElement('div');
            div.className = 'endpoint-item';
            div.innerHTML =
                '<input type="checkbox" id="ep_' + i + '" data-url="' + escapeHtml(ep.url) + '" ' + (ep.checked ? 'checked' : '') + '>' +
                '<span class="method">' + ep.method + '</span>' +
                '<label for="ep_' + i + '">' + escapeHtml(ep.url) + '<br><span style="color:var(--text-dim);font-size:11px;">' + escapeHtml(ep.label) + '</span></label>';
            list.appendChild(div);
        });
    }

    function escapeHtml(s) {
        var d = document.createElement('div');
        d.textContent = s;
        return d.innerHTML;
    }

    renderEndpoints();

    window.selectAllEndpoints = function(checked) {
        document.querySelectorAll('#endpointList input[type="checkbox"]').forEach(function(cb) {
            cb.checked = checked;
        });
    };

    window.addCustomEndpoint = function() {
        var input = document.getElementById('customEndpoint');
        var url = input.value.trim();
        if (!url) return;
        if (!url.startsWith('/')) url = '/' + url;
        DEFAULT_ENDPOINTS.push({ url: url, label: 'Custom', method: 'GET', checked: true });
        renderEndpoints();
        input.value = '';
        showToast('엔드포인트가 추가되었습니다.', 'success');
    };

    /* ============================================================
       Scenario Presets
       ============================================================ */
    var PRESETS = {
        threadPool: {
            name: '스레드풀 고갈',
            tps: 200, duration: 60, workers: 50, rampUp: 5, distribution: 'roundrobin',
            endpoints: ['/apm-test/slow-method.jsp?seconds=5', '/apm-test/slow-response?delay=5']
        },
        dbPool: {
            name: 'DB 커넥션풀 고갈',
            tps: 100, duration: 60, workers: 30, rampUp: 3, distribution: 'roundrobin',
            endpoints: ['/apm-test/slow-sql.jsp?seconds=10', '/apm-test/slow-query?seconds=5']
        },
        httpQueue: {
            name: 'HTTP 큐 적체',
            tps: 150, duration: 60, workers: 40, rampUp: 5, distribution: 'random',
            endpoints: ['/apm-test/slow-http.jsp?seconds=5&type=internal', '/apm-test/slow-http.jsp?seconds=10&type=external']
        },
        lockContention: {
            name: 'Lock 경합',
            tps: 50, duration: 45, workers: 20, rampUp: 3, distribution: 'roundrobin',
            endpoints: ['/apm-test/lock-contention-test?type=reentrant&hold=5000', '/apm-test/lock-contention-test?type=synchronized&hold=5000']
        },
        mixedSlow: {
            name: 'Mixed 지연',
            tps: 100, duration: 60, workers: 30, rampUp: 5, distribution: 'random',
            endpoints: ['/apm-test/slow-sql.jsp?seconds=5', '/apm-test/slow-http.jsp?seconds=5&type=internal', '/apm-test/slow-method.jsp?seconds=5']
        },
        highTpsFast: {
            name: '고속 TPS 측정',
            tps: 1000, duration: 30, workers: 80, rampUp: 10, distribution: 'roundrobin',
            endpoints: ['/apm-test/health', '/apm-test/api/test', '/apm-test/api/users']
        },
        gradualRamp: {
            name: '점진적 부하 증가',
            tps: 500, duration: 60, workers: 60, rampUp: 30, distribution: 'roundrobin',
            endpoints: ['/apm-test/api/test', '/apm-test/api/users', '/apm-test/api/orders', '/apm-test/api/stats']
        },
        demoMix: {
            name: 'Demo 컨트롤러 혼합',
            tps: 80, duration: 60, workers: 25, rampUp: 5, distribution: 'random',
            endpoints: ['/apm-test/demo/home?kind=thread&min=3000&max=5000', '/apm-test/demo/search?kind=sql&min=2000&max=5000', '/apm-test/demo/order?kind=http&min=2000&max=4000', '/apm-test/demo/checkout?kind=mix&min=1000&max=3000']
        }
    };

    window.applyPreset = function(key) {
        var p = PRESETS[key];
        if (!p) return;

        // Set form values
        document.getElementById('targetTps').value = p.tps;
        document.getElementById('duration').value = p.duration;
        document.getElementById('workers').value = p.workers;
        document.getElementById('rampUp').value = p.rampUp;
        document.getElementById('distribution').value = p.distribution;

        // Uncheck all, then check matching endpoints
        document.querySelectorAll('#endpointList input[type="checkbox"]').forEach(function(cb) {
            cb.checked = false;
        });
        p.endpoints.forEach(function(url) {
            var cb = document.querySelector('#endpointList input[data-url="' + url + '"]');
            if (cb) {
                cb.checked = true;
            } else {
                // Add as custom if not found
                DEFAULT_ENDPOINTS.push({ url: url, label: 'Preset', method: 'GET', checked: true, group: 'delay' });
                renderEndpoints();
                // Re-apply checks after re-render
                document.querySelectorAll('#endpointList input[type="checkbox"]').forEach(function(c) { c.checked = false; });
                p.endpoints.forEach(function(u) {
                    var c2 = document.querySelector('#endpointList input[data-url="' + u + '"]');
                    if (c2) c2.checked = true;
                });
            }
        });

        showToast('프리셋 적용: ' + p.name + ' (TPS ' + p.tps + ', ' + p.duration + '초)', 'success');
    };

    /* ============================================================
       Get Selected Endpoints
       ============================================================ */
    function getSelectedEndpoints() {
        var eps = [];
        document.querySelectorAll('#endpointList input[type="checkbox"]:checked').forEach(function(cb) {
            eps.push(cb.getAttribute('data-url'));
        });
        return eps;
    }

    /* ============================================================
       Token Bucket Rate Limiter
       ============================================================ */
    function initTokenBucket(tps) {
        state.tokenBucket = {
            tokens: 0,
            lastRefill: performance.now(),
            rate: tps,       // tokens per second
            maxTokens: tps * 2 // burst capacity
        };
    }

    function tryConsumeToken() {
        var now = performance.now();
        var tb = state.tokenBucket;
        var elapsed = (now - tb.lastRefill) / 1000;
        tb.tokens = Math.min(tb.maxTokens, tb.tokens + elapsed * tb.rate);
        tb.lastRefill = now;
        if (tb.tokens >= 1) {
            tb.tokens -= 1;
            return true;
        }
        return false;
    }

    /* ============================================================
       Get Current Target TPS (with ramp-up)
       ============================================================ */
    function getCurrentTargetTps() {
        var targetTps = parseInt(document.getElementById('targetTps').value) || 100;
        var rampUp = parseInt(document.getElementById('rampUp').value) || 0;
        if (rampUp <= 0 || !state.startTime) return targetTps;
        var elapsed = (performance.now() - state.startTime) / 1000;
        if (elapsed >= rampUp) return targetTps;
        return Math.max(1, Math.round(targetTps * (elapsed / rampUp)));
    }

    /* ============================================================
       Send Single Request
       ============================================================ */
    function sendRequest(url) {
        if (!state.running) return Promise.resolve();
        var start = performance.now();
        state.activeWorkers++;
        return fetch(BASE_URL + url, {
            method: 'GET',
            signal: state.abortController ? state.abortController.signal : undefined,
            cache: 'no-store'
        }).then(function(resp) {
            var rt = performance.now() - start;
            recordResponse(url, rt, resp.ok, resp.status);
        }).catch(function(err) {
            if (err.name === 'AbortError') return;
            var rt = performance.now() - start;
            recordResponse(url, rt, false, 0);
        }).finally(function() {
            state.activeWorkers--;
        });
    }

    function recordResponse(url, rt, success, status) {
        state.totalRequests++;
        if (success) {
            state.successCount++;
        } else {
            state.errorCount++;
        }
        var rtRounded = Math.round(rt * 100) / 100;
        state.responseTimes.push(rtRounded);
        state.rtWindow.push({ time: performance.now(), rt: rtRounded });

        // RT distribution buckets
        if (rt < 10) state.rtDistBuckets[0]++;
        else if (rt < 50) state.rtDistBuckets[1]++;
        else if (rt < 100) state.rtDistBuckets[2]++;
        else if (rt < 200) state.rtDistBuckets[3]++;
        else if (rt < 500) state.rtDistBuckets[4]++;
        else if (rt < 1000) state.rtDistBuckets[5]++;
        else state.rtDistBuckets[6]++;

        // Endpoint counts
        if (!state.endpointCounts[url]) state.endpointCounts[url] = 0;
        state.endpointCounts[url]++;
    }

    /* ============================================================
       Get Next Endpoint
       ============================================================ */
    function getNextEndpoint(endpoints) {
        var mode = document.getElementById('distribution').value;
        if (mode === 'random') {
            return endpoints[Math.floor(Math.random() * endpoints.length)];
        }
        // round-robin
        var ep = endpoints[state.roundRobinIdx % endpoints.length];
        state.roundRobinIdx++;
        return ep;
    }

    /* ============================================================
       Scheduler
       ============================================================ */
    function runScheduler() {
        var endpoints = getSelectedEndpoints();
        if (endpoints.length === 0) return;

        var maxWorkers = parseInt(document.getElementById('workers').value) || 10;
        var currentTarget = getCurrentTargetTps();

        // Update token bucket rate dynamically (for ramp-up)
        state.tokenBucket.rate = currentTarget;
        state.tokenBucket.maxTokens = currentTarget * 2;

        // Try to send as many requests as tokens allow and workers allow
        var sent = 0;
        var maxBatch = Math.min(currentTarget, 200); // max per tick to avoid blocking
        while (sent < maxBatch && state.activeWorkers < maxWorkers && tryConsumeToken()) {
            var url = getNextEndpoint(endpoints);
            sendRequest(url);
            sent++;
        }
    }

    /* ============================================================
       Percentile Calculation
       ============================================================ */
    function percentile(sortedArr, p) {
        if (sortedArr.length === 0) return 0;
        var idx = Math.ceil(p / 100 * sortedArr.length) - 1;
        return sortedArr[Math.max(0, idx)];
    }

    /* ============================================================
       Dashboard Update
       ============================================================ */
    function updateDashboard() {
        if (!state.startTime) return;

        var now = performance.now();
        var duration = parseInt(document.getElementById('duration').value) || 30;
        state.elapsed = (now - state.startTime) / 1000;

        // Progress
        var pct = Math.min(100, (state.elapsed / duration) * 100);
        document.getElementById('progressBar').style.width = pct + '%';
        document.getElementById('progressTime').textContent =
            Math.floor(state.elapsed) + 's / ' + duration + 's';

        // Clean RT window (keep last 1 second)
        var windowStart = now - 1000;
        state.rtWindow = state.rtWindow.filter(function(r) { return r.time >= windowStart; });
        var currentTps = state.rtWindow.length;

        // Collect TPS history
        state.tpsHistory.push(currentTps);

        // Sorted response times for percentiles
        var sorted = state.responseTimes.slice().sort(function(a, b) { return a - b; });
        var avg = sorted.length > 0 ? sorted.reduce(function(a, b) { return a + b; }, 0) / sorted.length : 0;
        var minRt = sorted.length > 0 ? sorted[0] : 0;
        var maxRt = sorted.length > 0 ? sorted[sorted.length - 1] : 0;
        var p95 = percentile(sorted, 95);
        var p99 = percentile(sorted, 99);

        // Update metric displays
        document.getElementById('metricCurrentTps').textContent = currentTps;
        document.getElementById('metricTotalReqs').textContent = state.totalRequests.toLocaleString();
        document.getElementById('metricSuccess').textContent = state.successCount.toLocaleString();
        document.getElementById('metricErrors').textContent = state.errorCount.toLocaleString();
        document.getElementById('metricAvgRt').textContent = avg.toFixed(1);
        document.getElementById('metricMinMax').textContent = minRt.toFixed(0) + ' / ' + maxRt.toFixed(0);
        document.getElementById('metricP95').textContent = p95.toFixed(1);
        document.getElementById('metricP99').textContent = p99.toFixed(1);

        // Draw charts
        drawTpsChart();
        drawRtDistChart();
        drawSuccessErrorChart();
        updateEndpointBreakdown();

        // Check if test should end
        if (state.elapsed >= duration && state.running) {
            completeTest();
        }
    }

    /* ============================================================
       Charts - Pure Canvas
       ============================================================ */
    function drawTpsChart() {
        var canvas = document.getElementById('chartTps');
        var ctx = canvas.getContext('2d');
        var dpr = window.devicePixelRatio || 1;
        var rect = canvas.getBoundingClientRect();
        canvas.width = rect.width * dpr;
        canvas.height = 200 * dpr;
        ctx.scale(dpr, dpr);
        var w = rect.width;
        var h = 200;

        ctx.clearRect(0, 0, w, h);

        var data = state.tpsHistory;
        if (data.length < 2) return;

        var targetTps = parseInt(document.getElementById('targetTps').value) || 100;
        var maxVal = Math.max(targetTps * 1.3, Math.max.apply(null, data) * 1.1);
        var pad = { top: 10, right: 10, bottom: 25, left: 45 };
        var cw = w - pad.left - pad.right;
        var ch = h - pad.top - pad.bottom;

        // Grid lines and labels
        ctx.strokeStyle = 'rgba(255,255,255,0.06)';
        ctx.fillStyle = 'rgba(255,255,255,0.35)';
        ctx.font = '10px sans-serif';
        ctx.textAlign = 'right';
        for (var i = 0; i <= 4; i++) {
            var yVal = maxVal * (i / 4);
            var yPos = pad.top + ch - (ch * i / 4);
            ctx.beginPath();
            ctx.moveTo(pad.left, yPos);
            ctx.lineTo(w - pad.right, yPos);
            ctx.stroke();
            ctx.fillText(Math.round(yVal), pad.left - 5, yPos + 3);
        }

        // X axis labels
        ctx.textAlign = 'center';
        var maxPoints = Math.min(data.length, 120);
        var displayData = data.slice(-maxPoints);
        var startSec = Math.max(0, data.length - maxPoints);
        for (var s = 0; s < displayData.length; s += Math.max(1, Math.floor(displayData.length / 6))) {
            var xPos = pad.left + (s / Math.max(1, displayData.length - 1)) * cw;
            ctx.fillText((startSec + s) + 's', xPos, h - 5);
        }

        // Target TPS line (dashed)
        var targetY = pad.top + ch - (targetTps / maxVal) * ch;
        ctx.save();
        ctx.strokeStyle = 'rgba(245,158,11,0.5)';
        ctx.setLineDash([5, 5]);
        ctx.lineWidth = 1;
        ctx.beginPath();
        ctx.moveTo(pad.left, targetY);
        ctx.lineTo(w - pad.right, targetY);
        ctx.stroke();
        ctx.fillStyle = 'rgba(245,158,11,0.7)';
        ctx.textAlign = 'left';
        ctx.fillText('목표: ' + targetTps, pad.left + 4, targetY - 4);
        ctx.restore();

        // TPS line
        ctx.beginPath();
        ctx.strokeStyle = '#7c3aed';
        ctx.lineWidth = 2;
        ctx.lineJoin = 'round';
        for (var j = 0; j < displayData.length; j++) {
            var x = pad.left + (j / Math.max(1, displayData.length - 1)) * cw;
            var y = pad.top + ch - (displayData[j] / maxVal) * ch;
            if (j === 0) ctx.moveTo(x, y);
            else ctx.lineTo(x, y);
        }
        ctx.stroke();

        // Gradient fill
        var gradient = ctx.createLinearGradient(0, pad.top, 0, pad.top + ch);
        gradient.addColorStop(0, 'rgba(124,58,237,0.25)');
        gradient.addColorStop(1, 'rgba(124,58,237,0)');
        ctx.lineTo(pad.left + cw, pad.top + ch);
        ctx.lineTo(pad.left, pad.top + ch);
        ctx.closePath();
        ctx.fillStyle = gradient;
        ctx.fill();
    }

    function drawRtDistChart() {
        var canvas = document.getElementById('chartRtDist');
        var ctx = canvas.getContext('2d');
        var dpr = window.devicePixelRatio || 1;
        var rect = canvas.getBoundingClientRect();
        canvas.width = rect.width * dpr;
        canvas.height = 200 * dpr;
        ctx.scale(dpr, dpr);
        var w = rect.width;
        var h = 200;

        ctx.clearRect(0, 0, w, h);

        var buckets = state.rtDistBuckets;
        var labels = ['<10', '<50', '<100', '<200', '<500', '<1s', '1s+'];
        var colors = ['#22c55e', '#84cc16', '#eab308', '#f59e0b', '#f97316', '#ef4444', '#dc2626'];
        var maxVal = Math.max.apply(null, buckets) || 1;
        var pad = { top: 10, right: 10, bottom: 30, left: 45 };
        var cw = w - pad.left - pad.right;
        var ch = h - pad.top - pad.bottom;
        var barWidth = cw / labels.length * 0.7;
        var gap = cw / labels.length * 0.3;

        // Y axis
        ctx.fillStyle = 'rgba(255,255,255,0.35)';
        ctx.font = '10px sans-serif';
        ctx.textAlign = 'right';
        for (var g = 0; g <= 4; g++) {
            var yVal = maxVal * (g / 4);
            var yPos = pad.top + ch - (ch * g / 4);
            ctx.strokeStyle = 'rgba(255,255,255,0.06)';
            ctx.beginPath();
            ctx.moveTo(pad.left, yPos);
            ctx.lineTo(w - pad.right, yPos);
            ctx.stroke();
            ctx.fillText(Math.round(yVal), pad.left - 5, yPos + 3);
        }

        // Bars
        ctx.textAlign = 'center';
        for (var b = 0; b < labels.length; b++) {
            var bx = pad.left + b * (barWidth + gap) + gap / 2;
            var barH = (buckets[b] / maxVal) * ch;
            var by = pad.top + ch - barH;

            // Bar
            ctx.fillStyle = colors[b];
            ctx.beginPath();
            roundRect(ctx, bx, by, barWidth, barH, 3);
            ctx.fill();

            // Count on top
            if (buckets[b] > 0) {
                ctx.fillStyle = 'rgba(255,255,255,0.7)';
                ctx.font = '10px sans-serif';
                ctx.fillText(buckets[b], bx + barWidth / 2, by - 4);
            }

            // Label
            ctx.fillStyle = 'rgba(255,255,255,0.5)';
            ctx.font = '10px sans-serif';
            ctx.fillText(labels[b], bx + barWidth / 2, h - 8);
            ctx.fillText('ms', bx + barWidth / 2, h - 0);
        }
    }

    function drawSuccessErrorChart() {
        var canvas = document.getElementById('chartSuccessError');
        var ctx = canvas.getContext('2d');
        var dpr = window.devicePixelRatio || 1;
        var rect = canvas.getBoundingClientRect();
        canvas.width = rect.width * dpr;
        canvas.height = 200 * dpr;
        ctx.scale(dpr, dpr);
        var w = rect.width;
        var h = 200;

        ctx.clearRect(0, 0, w, h);

        var total = state.successCount + state.errorCount;
        if (total === 0) {
            ctx.fillStyle = 'rgba(255,255,255,0.2)';
            ctx.font = '13px sans-serif';
            ctx.textAlign = 'center';
            ctx.fillText('데이터 없음', w / 2, h / 2);
            return;
        }

        var successPct = state.successCount / total;
        var errorPct = state.errorCount / total;

        var pad = { top: 30, bottom: 40 };
        var barH = 40;
        var barY = (h - pad.top - pad.bottom) / 2 + pad.top - barH / 2;
        var barW = w - 80;
        var barX = 40;

        // Background bar
        ctx.fillStyle = 'rgba(255,255,255,0.05)';
        roundRect(ctx, barX, barY, barW, barH, 8);
        ctx.fill();

        // Success portion
        if (successPct > 0) {
            ctx.fillStyle = 'rgba(34,197,94,0.8)';
            ctx.beginPath();
            var sw = barW * successPct;
            roundRect(ctx, barX, barY, sw, barH, successPct >= 1 ? 8 : [8, 0, 0, 8]);
            ctx.fill();
        }

        // Error portion
        if (errorPct > 0) {
            ctx.fillStyle = 'rgba(239,68,68,0.8)';
            ctx.beginPath();
            var ew = barW * errorPct;
            var ex = barX + barW * successPct;
            roundRect(ctx, ex, barY, ew, barH, errorPct >= 1 ? 8 : [0, 8, 8, 0]);
            ctx.fill();
        }

        // Labels
        ctx.fillStyle = '#fff';
        ctx.font = 'bold 14px sans-serif';
        ctx.textAlign = 'center';

        if (successPct > 0.08) {
            ctx.fillText((successPct * 100).toFixed(1) + '%', barX + barW * successPct / 2, barY + barH / 2 + 5);
        }
        if (errorPct > 0.08) {
            ctx.fillText((errorPct * 100).toFixed(1) + '%', barX + barW * successPct + barW * errorPct / 2, barY + barH / 2 + 5);
        }

        // Legend
        ctx.font = '12px sans-serif';
        var ly = barY + barH + 25;

        ctx.fillStyle = 'rgba(34,197,94,0.8)';
        ctx.fillRect(w / 2 - 100, ly - 8, 10, 10);
        ctx.fillStyle = 'var(--text)';
        ctx.textAlign = 'left';
        ctx.fillStyle = 'rgba(255,255,255,0.7)';
        ctx.fillText('성공 ' + state.successCount.toLocaleString(), w / 2 - 85, ly);

        ctx.fillStyle = 'rgba(239,68,68,0.8)';
        ctx.fillRect(w / 2 + 20, ly - 8, 10, 10);
        ctx.fillStyle = 'rgba(255,255,255,0.7)';
        ctx.fillText('에러 ' + state.errorCount.toLocaleString(), w / 2 + 35, ly);

        // Totals at top
        ctx.fillStyle = 'rgba(255,255,255,0.5)';
        ctx.font = '11px sans-serif';
        ctx.textAlign = 'center';
        ctx.fillText('전체 ' + total.toLocaleString() + '건', w / 2, pad.top - 10);
    }

    function roundRect(ctx, x, y, w, h, r) {
        if (typeof r === 'number') r = [r, r, r, r];
        ctx.beginPath();
        ctx.moveTo(x + r[0], y);
        ctx.lineTo(x + w - r[1], y);
        ctx.quadraticCurveTo(x + w, y, x + w, y + r[1]);
        ctx.lineTo(x + w, y + h - r[2]);
        ctx.quadraticCurveTo(x + w, y + h, x + w - r[2], y + h);
        ctx.lineTo(x + r[3], y + h);
        ctx.quadraticCurveTo(x, y + h, x, y + h - r[3]);
        ctx.lineTo(x, y + r[0]);
        ctx.quadraticCurveTo(x, y, x + r[0], y);
        ctx.closePath();
    }

    function updateEndpointBreakdown() {
        var container = document.getElementById('endpointBreakdown');
        var entries = Object.entries(state.endpointCounts);
        if (entries.length === 0) return;

        entries.sort(function(a, b) { return b[1] - a[1]; });
        var maxCount = entries[0][1] || 1;

        var html = '';
        entries.forEach(function(entry) {
            var pct = (entry[1] / maxCount * 100).toFixed(0);
            html += '<div class="ep-row">' +
                '<span class="ep-name" title="' + escapeHtml(entry[0]) + '">' + escapeHtml(entry[0]) + '</span>' +
                '<span class="ep-count">' + entry[1].toLocaleString() + '</span>' +
                '<div class="ep-bar-container"><div class="ep-bar" style="width:' + pct + '%"></div></div>' +
                '</div>';
        });
        container.innerHTML = html;
    }

    /* ============================================================
       Test Controls
       ============================================================ */
    window.startTest = function() {
        var endpoints = getSelectedEndpoints();
        if (endpoints.length === 0) {
            showToast('하나 이상의 엔드포인트를 선택하세요.', 'error');
            return;
        }

        var targetTps = parseInt(document.getElementById('targetTps').value);
        var duration = parseInt(document.getElementById('duration').value);
        var workers = parseInt(document.getElementById('workers').value);

        if (!targetTps || targetTps < 1 || targetTps > 5000) {
            showToast('목표 TPS는 1~5000 범위여야 합니다.', 'error');
            return;
        }
        if (!duration || duration < 1 || duration > 300) {
            showToast('테스트 시간은 1~300초 범위여야 합니다.', 'error');
            return;
        }
        if (!workers || workers < 1 || workers > 100) {
            showToast('워커 수는 1~100 범위여야 합니다.', 'error');
            return;
        }

        // Reset state but keep endpoints
        state = createInitialState();
        state.running = true;
        state.status = 'running';
        state.startTime = performance.now();
        state.abortController = new AbortController();

        initTokenBucket(targetTps);

        setStatus('running', '실행 중 - 목표 ' + targetTps + ' TPS');
        document.getElementById('btnStart').disabled = true;
        document.getElementById('btnStop').disabled = false;
        document.getElementById('resultsSummary').style.display = 'none';

        // Disable config inputs during test
        toggleInputs(true);

        // Scheduler: runs frequently to dispatch requests
        // Run at 20ms intervals = 50 times/sec for smooth distribution
        state.schedulerInterval = setInterval(runScheduler, 20);

        // Dashboard: updates every second
        state.dashboardInterval = setInterval(updateDashboard, 1000);

        showToast('부하 테스트가 시작되었습니다.', 'success');
    };

    window.stopTest = function() {
        if (!state.running) return;
        state.running = false;
        state.status = 'stopped';
        cleanup();
        setStatus('stopped', '중지됨 - ' + Math.floor(state.elapsed) + '초 경과');
        showResults();
        showToast('테스트가 중지되었습니다.', 'error');
    };

    window.resetTest = function() {
        if (state.running) {
            state.running = false;
            cleanup();
        }
        state = createInitialState();
        setStatus('idle', '대기 중');
        document.getElementById('progressBar').style.width = '0%';
        document.getElementById('progressTime').textContent = '0s / 0s';
        document.getElementById('metricCurrentTps').textContent = '0';
        document.getElementById('metricTotalReqs').textContent = '0';
        document.getElementById('metricSuccess').textContent = '0';
        document.getElementById('metricErrors').textContent = '0';
        document.getElementById('metricAvgRt').textContent = '0';
        document.getElementById('metricMinMax').textContent = '- / -';
        document.getElementById('metricP95').textContent = '0';
        document.getElementById('metricP99').textContent = '0';
        document.getElementById('resultsSummary').style.display = 'none';
        document.getElementById('endpointBreakdown').innerHTML =
            '<div style="color:var(--text-dim); font-size:13px; padding:20px 0; text-align:center;">테스트를 시작하면 데이터가 표시됩니다.</div>';
        toggleInputs(false);

        // Clear canvases
        ['chartTps', 'chartRtDist', 'chartSuccessError'].forEach(function(id) {
            var c = document.getElementById(id);
            var ctx = c.getContext('2d');
            ctx.clearRect(0, 0, c.width, c.height);
        });
    };

    function completeTest() {
        state.running = false;
        state.status = 'completed';
        cleanup();
        setStatus('completed', '완료 - ' + Math.floor(state.elapsed) + '초');
        updateDashboard(); // Final update
        showResults();
        showToast('부하 테스트가 완료되었습니다.', 'success');
    }

    function cleanup() {
        if (state.schedulerInterval) { clearInterval(state.schedulerInterval); state.schedulerInterval = null; }
        if (state.dashboardInterval) { clearInterval(state.dashboardInterval); state.dashboardInterval = null; }
        if (state.abortController) { state.abortController.abort(); state.abortController = null; }
        document.getElementById('btnStart').disabled = false;
        document.getElementById('btnStop').disabled = true;
        toggleInputs(false);
    }

    function toggleInputs(disabled) {
        ['targetTps', 'duration', 'workers', 'rampUp', 'distribution'].forEach(function(id) {
            document.getElementById(id).disabled = disabled;
        });
        document.querySelectorAll('#endpointList input[type="checkbox"]').forEach(function(cb) {
            cb.disabled = disabled;
        });
    }

    function setStatus(type, text) {
        var dot = document.getElementById('statusDot');
        dot.className = 'status-indicator status-' + type;
        document.getElementById('statusText').textContent = text;
    }

    /* ============================================================
       Results Summary
       ============================================================ */
    function showResults() {
        var sorted = state.responseTimes.slice().sort(function(a, b) { return a - b; });
        var avg = sorted.length > 0 ? sorted.reduce(function(a, b) { return a + b; }, 0) / sorted.length : 0;
        var minRt = sorted.length > 0 ? sorted[0] : 0;
        var maxRt = sorted.length > 0 ? sorted[sorted.length - 1] : 0;
        var p50 = percentile(sorted, 50);
        var p90 = percentile(sorted, 90);
        var p95 = percentile(sorted, 95);
        var p99 = percentile(sorted, 99);
        var totalDuration = state.elapsed;
        var actualTps = totalDuration > 0 ? (state.totalRequests / totalDuration) : 0;
        var successRate = state.totalRequests > 0 ? (state.successCount / state.totalRequests * 100) : 0;

        var targetTps = parseInt(document.getElementById('targetTps').value) || 100;

        var rows = [
            ['상태', state.status === 'completed' ? '정상 완료' : '사용자 중지'],
            ['실행 시간', totalDuration.toFixed(1) + '초'],
            ['목표 TPS', targetTps + ' req/s'],
            ['실제 TPS (평균)', actualTps.toFixed(1) + ' req/s'],
            ['TPS 달성률', (actualTps / targetTps * 100).toFixed(1) + '%'],
            ['전체 요청 수', state.totalRequests.toLocaleString()],
            ['성공 (2xx)', state.successCount.toLocaleString()],
            ['에러', state.errorCount.toLocaleString()],
            ['성공률', successRate.toFixed(2) + '%'],
            ['평균 응답시간', avg.toFixed(1) + ' ms'],
            ['최소 응답시간', minRt.toFixed(1) + ' ms'],
            ['최대 응답시간', maxRt.toFixed(1) + ' ms'],
            ['P50 응답시간', p50.toFixed(1) + ' ms'],
            ['P90 응답시간', p90.toFixed(1) + ' ms'],
            ['P95 응답시간', p95.toFixed(1) + ' ms'],
            ['P99 응답시간', p99.toFixed(1) + ' ms'],
            ['동시 워커 수', document.getElementById('workers').value],
            ['대상 엔드포인트 수', getSelectedEndpoints().length + '개']
        ];

        var tbody = document.getElementById('resultsBody');
        tbody.innerHTML = '';
        rows.forEach(function(r) {
            var tr = document.createElement('tr');
            tr.innerHTML = '<td>' + r[0] + '</td><td style="font-weight:600;">' + r[1] + '</td>';
            tbody.appendChild(tr);
        });

        document.getElementById('resultsSummary').style.display = 'block';
        document.getElementById('resultsSummary').scrollIntoView({ behavior: 'smooth', block: 'start' });
    }

    /* ============================================================
       Export JSON
       ============================================================ */
    window.exportResults = function() {
        var sorted = state.responseTimes.slice().sort(function(a, b) { return a - b; });
        var avg = sorted.length > 0 ? sorted.reduce(function(a, b) { return a + b; }, 0) / sorted.length : 0;
        var totalDuration = state.elapsed || 0;
        var targetTps = parseInt(document.getElementById('targetTps').value) || 100;

        var result = {
            testInfo: {
                timestamp: new Date().toISOString(),
                status: state.status,
                targetTps: targetTps,
                actualTps: totalDuration > 0 ? parseFloat((state.totalRequests / totalDuration).toFixed(2)) : 0,
                durationSeconds: parseFloat(totalDuration.toFixed(1)),
                workers: parseInt(document.getElementById('workers').value),
                rampUpSeconds: parseInt(document.getElementById('rampUp').value),
                distribution: document.getElementById('distribution').value,
                endpoints: getSelectedEndpoints()
            },
            metrics: {
                totalRequests: state.totalRequests,
                successCount: state.successCount,
                errorCount: state.errorCount,
                successRate: state.totalRequests > 0 ? parseFloat((state.successCount / state.totalRequests * 100).toFixed(2)) : 0,
                responseTime: {
                    avg: parseFloat(avg.toFixed(2)),
                    min: sorted.length > 0 ? parseFloat(sorted[0].toFixed(2)) : 0,
                    max: sorted.length > 0 ? parseFloat(sorted[sorted.length - 1].toFixed(2)) : 0,
                    p50: parseFloat(percentile(sorted, 50).toFixed(2)),
                    p90: parseFloat(percentile(sorted, 90).toFixed(2)),
                    p95: parseFloat(percentile(sorted, 95).toFixed(2)),
                    p99: parseFloat(percentile(sorted, 99).toFixed(2))
                }
            },
            endpointBreakdown: state.endpointCounts,
            tpsHistory: state.tpsHistory,
            responseTimeDistribution: {
                '<10ms': state.rtDistBuckets[0],
                '<50ms': state.rtDistBuckets[1],
                '<100ms': state.rtDistBuckets[2],
                '<200ms': state.rtDistBuckets[3],
                '<500ms': state.rtDistBuckets[4],
                '<1000ms': state.rtDistBuckets[5],
                '>=1000ms': state.rtDistBuckets[6]
            }
        };

        var blob = new Blob([JSON.stringify(result, null, 2)], { type: 'application/json' });
        var url = URL.createObjectURL(blob);
        var a = document.createElement('a');
        a.href = url;
        a.download = 'tps-test-result-' + new Date().toISOString().replace(/[:.]/g, '-').slice(0, 19) + '.json';
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(url);
        showToast('결과가 JSON 파일로 내보내졌습니다.', 'success');
    };

    /* ============================================================
       Toast Notification
       ============================================================ */
    var toastTimer = null;
    function showToast(msg, type) {
        var el = document.getElementById('toast');
        el.textContent = msg;
        el.className = 'toast toast-' + type + ' show';
        if (toastTimer) clearTimeout(toastTimer);
        toastTimer = setTimeout(function() {
            el.classList.remove('show');
        }, 3000);
    }

    /* ============================================================
       Keyboard shortcut
       ============================================================ */
    document.addEventListener('keydown', function(e) {
        if (e.target.tagName === 'INPUT' || e.target.tagName === 'SELECT') return;
        if (e.key === 'Enter' && !state.running) { startTest(); }
        if (e.key === 'Escape' && state.running) { stopTest(); }
    });

})();
</script>
</body>
</html>
