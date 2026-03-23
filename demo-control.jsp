<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Latency Demo Controller</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        body { background:#f4f6f8; }
        .controller { max-width:1000px; margin:40px auto; background:#fff; border-radius:12px; box-shadow:0 8px 24px rgba(15,23,42,0.08); padding:32px; }
        h1 { margin-bottom:12px; }
        .grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(240px,1fr)); gap:16px; margin-top:12px; }
        .field { display:flex; flex-direction:column; }
        .field label { font-size:14px; font-weight:600; color:#495057; margin-bottom:6px; }
        .field input, .field select, .field textarea { padding:10px 12px; border-radius:8px; border:1px solid #ced4da; font-size:14px; transition:border-color 0.15s ease, box-shadow 0.15s ease; }
        .field textarea { min-height:120px; resize:vertical; }
        .field input:focus, .field select:focus, .field textarea:focus { outline:none; border-color:#4dabf7; box-shadow:0 0 0 3px rgba(77,171,247,0.2); }
        .add-inline { grid-column:1/-1; }
        .add-wrapper { display:flex; gap:8px; }
        .add-wrapper input { flex:1; }
        .add-wrapper button { padding:10px 16px; border:none; border-radius:8px; background:#1c7ed6; color:#fff; cursor:pointer; font-weight:600; }
        .actions { display:flex; flex-wrap:wrap; gap:12px; margin:24px 0; }
        .actions button { padding:10px 18px; border:none; border-radius:8px; cursor:pointer; font-weight:600; font-size:14px; }
        .actions .run { background:#2f9e44; color:#fff; }
        .actions .open { background:#1c7ed6; color:#fff; }
        .actions .reset { background:#adb5bd; color:#fff; }
        .preview { background:#0b7285; color:#fff; border-radius:10px; padding:16px; margin-top:16px; font-family:monospace; word-break:break-all; line-height:1.5; }
        .preview div { margin-bottom:6px; }
        .preview div:last-child { margin-bottom:0; }
        .response { margin-top:24px; background:#101828; color:#e6edf3; padding:20px; border-radius:12px; max-height:420px; overflow:auto; font-family:monospace; }
        .response h2 { margin-top:0; font-size:16px; color:#66c2ff; }
        .hint { font-size:13px; color:#868e96; margin-top:8px; }
        .presets { margin-top:32px; }
        .presets button { margin:4px; padding:8px 12px; border-radius:20px; border:1px solid #dee2e6; background:#fff; cursor:pointer; font-size:13px; }
        .presets button:hover { background:#e7f5ff; border-color:#4dabf7; }
        .fetch-fields { display:none; grid-column:1/-1; gap:16px; grid-template-columns:repeat(auto-fit,minmax(200px,1fr)); }
        .fetch-fields .field { background:#fff; border-radius:10px; border:1px solid #dee2e6; padding:14px; }
        .fetch-fields .field label { margin-bottom:8px; }
        .fetch-guide { margin-top:36px; padding:24px; background:#fff; border-radius:12px; border:1px solid #dee2e6; }
        .fetch-guide h2 { margin-top:0; margin-bottom:12px; font-size:20px; }
        .fetch-guide p { margin:0 0 12px 0; color:#495057; font-size:14px; }
        .fetch-guide ul { margin:0 0 16px 18px; color:#495057; font-size:14px; }
        .fetch-guide table { width:100%; border-collapse:collapse; margin-top:12px; font-size:14px; }
        .fetch-guide th, .fetch-guide td { border:1px solid #dee2e6; padding:8px 10px; text-align:left; }
        .fetch-guide th { background:#f1f3f5; font-weight:600; }
        @media (max-width:640px) {
            .fetch-fields { grid-template-columns:1fr; }
        }
        @media (max-width:640px) {
            .actions { flex-direction:column; }
            .actions button { width:100%; }
            .add-wrapper { flex-direction:column; }
        }
    </style>
</head>
<body>
<div class="controller">
    <h1>Latency Demo Controller</h1>
    <p class="hint">여러 페이지(`/demo/*`)를 한 번에 호출하면서 지연 파라미터를 조정해보세요. 페이지 목록은 자유롭게 추가/삭제할 수 있습니다.</p>

    <form id="control-form">
        <div class="field" style="grid-column:1/-1;">
            <label for="pagesInput">Target Pages (한 줄당 하나)</label>
            <textarea id="pagesInput">home
search
order
profile
checkout</textarea>
            <p class="hint">앞 슬래시는 생략하고 이름만 입력하세요. 줄바꿈 또는 콤마로 구분해 여러 페이지를 지정할 수 있습니다.</p>
        </div>

        <div class="field add-inline">
            <label for="newPageInput">페이지 추가</label>
            <div class="add-wrapper">
                <input id="newPageInput" type="text" placeholder="예: campaign/landing">
                <button type="button" id="addPageButton">추가</button>
            </div>
            <p class="hint">공백은 `-`로 변환해 `/demo/{page}` 로 호출됩니다.</p>
        </div>

        <div class="grid">
            <div class="field">
                <label for="kindSelect">Delay Kind</label>
                <select id="kindSelect" name="kind">
                    <option value="thread">thread sleep</option>
                    <option value="sql">sql</option>
                    <option value="http">http</option>
                    <option value="fetch">db fetch</option>
                    <option value="mix">mix</option>
                </select>
            </div>
            <div class="field" id="dialectField" style="display:none;">
                <label for="dialectSelect">SQL Dialect</label>
                <select id="dialectSelect">
                    <option value="postgres" selected>PostgreSQL</option>
                    <option value="mysql">MySQL / MariaDB</option>
                    <option value="clickhouse">ClickHouse</option>
                    <option value="oracle">Oracle</option>
                    <option value="mssql">SQL Server</option>
                </select>
            </div>
            <div class="field" id="weightsField" style="display:none;">
                <label for="weightsInput">Mix Weights</label>
                <input id="weightsInput" type="text" value="thread:60,sql:20,http:20">
            </div>
            <div class="field" id="httpUrlField" style="display:none;">
                <label for="httpUrl">HTTP Target URL</label>
                <input id="httpUrl" type="text" placeholder="비워두면 내부 /ext/slow 호출" />
            </div>
            <div class="field" id="minField">
                <label for="minInput">Min Delay (ms)</label>
                <input id="minInput" type="number" min="0" value="1000">
            </div>
            <div class="field" id="maxField">
                <label for="maxInput">Max Delay (ms)</label>
                <input id="maxInput" type="number" min="0" value="1200">
            </div>
            <div class="field">
                <label for="repeatInput">Burst Count</label>
                <input id="repeatInput" type="number" min="1" value="1">
                <p class="hint">Fetch 실행 시 각 페이지를 연속 호출하는 횟수</p>
            </div>
            <div class="fetch-fields" id="fetchFields">
                <div class="field">
                    <label for="fetchLimitInput">Fetch Row Limit</label>
                    <input id="fetchLimitInput" type="number" min="1" value="5000">
                    <p class="hint">한 번의 쿼리에서 읽어올 최대 행 수 (기본 5000)</p>
                </div>
                <div class="field">
                    <label for="fetchLoopInput">Fetch 반복 횟수</label>
                    <input id="fetchLoopInput" type="number" min="1" value="3">
                    <p class="hint">동일 쿼리를 반복 실행해 총 FETCH 횟수를 늘립니다.</p>
                </div>
                <div class="field">
                    <label for="fetchSizeInput">Statement Fetch Size</label>
                    <input id="fetchSizeInput" type="number" min="0" value="0">
                    <p class="hint">0이면 드라이버 기본값을 사용합니다. 크게 설정할수록 커서 단위가 커집니다.</p>
                </div>
            </div>
        </div>
    </form>

    <div class="preview" id="generated-url"></div>

    <div class="actions">
        <button type="button" class="run" id="runFetch">Fetch 실행</button>
        <button type="button" class="open" id="openTab">브라우저에서 열기</button>
        <button type="button" class="reset" id="resetForm">기본값으로</button>
    </div>

    <div class="response" id="responseBox" style="display:none;">
        <h2>응답 로그</h2>
        <pre id="responseContent"></pre>
    </div>

    <section class="fetch-guide">
        <h2>DB FETCH 부하 시나리오</h2>
        <p>WAS가 DB에서 결과 집합을 대량으로 가져오면 애플리케이션 메모리와 네트워크 사용량이 동시에 증가해 성능이 저하될 수 있습니다. 새롭게 추가된 <code>db fetch</code> kind는 이러한 상황을 재현하기 위해 많은 행을 한 번에 읽어오는 요청을 만들어 줍니다.</p>
        <ul>
            <li>SELECT *로 불필요한 컬럼까지 가져오면 전송량과 처리 시간이 급격히 늘어납니다.</li>
            <li>페이징 없이 수천 건을 FETCH하면 네트워크 I/O와 JDBC 커서가 포화됩니다.</li>
            <li>조인 남용이나 EAGER 로딩은 중복 데이터를 반복적으로 가져오게 만듭니다.</li>
        </ul>
        <table>
            <thead>
            <tr>
                <th>문제</th>
                <th>개선 방법</th>
            </tr>
            </thead>
            <tbody>
            <tr>
                <td>SELECT *</td>
                <td>필요한 컬럼만 명시해서 전송량을 줄입니다.</td>
            </tr>
            <tr>
                <td>페이징 미적용</td>
                <td>LIMIT / OFFSET, ROWNUM 등으로 조회량을 제한합니다.</td>
            </tr>
            <tr>
                <td>조인 과다</td>
                <td>조인 구조를 단순화하거나 필요한 관계만 조회합니다.</td>
            </tr>
            <tr>
                <td>Lazy 로딩 미사용</td>
                <td>FetchType.LAZY를 적용하고 fetch join은 최소화합니다.</td>
            </tr>
            <tr>
                <td>커서(fetch size) 과도</td>
                <td>fetchSize를 조정하거나 스트리밍 처리를 적용합니다.</td>
            </tr>
            </tbody>
        </table>
    </section>

    <section class="presets">
        <h3>자주 쓰는 프리셋</h3>
        <div>
            <button type="button" data-preset='{"pages":["home","search","order"],"kind":"mix","weights":"thread:50,sql:30,http:20","min":1000,"max":4000}'>홈/검색/주문 Mix</button>
            <button type="button" data-preset='{"pages":["analytics","reports/daily"],"kind":"sql","dialect":"postgres","min":2000,"max":5000}'>Analytics SQL</button>
            <button type="button" data-preset='{"pages":["checkout","checkout/confirm"],"kind":"http","min":1500,"max":3500}'>Checkout HTTP</button>
            <button type="button" data-preset='{"pages":["campaign/summer","campaign/autumn"],"kind":"thread","min":500,"max":1500}'>Campaign Threads</button>
            <button type="button" data-preset='{"pages":["reports/heavy"],"kind":"fetch","dialect":"postgres","fetchLimit":12000,"fetchLoops":2,"fetchSize":2000}'>보고서 FETCH 폭탄</button>
        </div>
    </section>

    <p class="hint">URL 목록은 윗부분 Preview에 표시됩니다. Fetch 실행 시 응답 전문은 최대 800자까지 보여주며, 브라우저 열기 버튼은 각 페이지를 새 탭으로 띄웁니다.</p>
</div>

<script>
(function() {
    const contextPath = '<%= request.getContextPath() %>';
    const pagesInput = document.getElementById('pagesInput');
    const newPageInput = document.getElementById('newPageInput');
    const addPageButton = document.getElementById('addPageButton');
    const kindSelect = document.getElementById('kindSelect');
    const minInput = document.getElementById('minInput');
    const maxInput = document.getElementById('maxInput');
    const minField = document.getElementById('minField');
    const maxField = document.getElementById('maxField');
    const weightsField = document.getElementById('weightsField');
    const weightsInput = document.getElementById('weightsInput');
    const httpUrlField = document.getElementById('httpUrlField');
    const httpUrl = document.getElementById('httpUrl');
    const dialectField = document.getElementById('dialectField');
    const dialectSelect = document.getElementById('dialectSelect');
    const repeatInput = document.getElementById('repeatInput');
    const generatedUrl = document.getElementById('generated-url');
    const responseBox = document.getElementById('responseBox');
    const responseContent = document.getElementById('responseContent');
    const runFetch = document.getElementById('runFetch');
    const openTab = document.getElementById('openTab');
    const resetForm = document.getElementById('resetForm');
    const presetButtons = document.querySelectorAll('.presets button[data-preset]');
    const fetchFields = document.getElementById('fetchFields');
    const fetchLimitInput = document.getElementById('fetchLimitInput');
    const fetchLoopInput = document.getElementById('fetchLoopInput');
    const fetchSizeInput = document.getElementById('fetchSizeInput');

    function sanitizePage(page) {
        if (!page) return '';
        return page.trim().replace(/^\/+/, '').replace(/\s+/g, '-');
    }

    function getPages() {
        return pagesInput.value
            .split(/[\n,]+/)
            .map(sanitizePage)
            .filter(Boolean);
    }

    function buildQuery() {
        const params = new URLSearchParams();
        const kind = kindSelect.value;
        params.set('kind', kind);
        if (kind !== 'fetch') {
            const minVal = parseInt(minInput.value, 10);
            const maxVal = parseInt(maxInput.value, 10);
            if (!Number.isNaN(minVal) && minVal >= 0) {
                params.set('min', minVal);
            }
            if (!Number.isNaN(maxVal) && maxVal >= 0) {
                params.set('max', maxVal);
            }
        }
        if (kind === 'mix') {
            const weights = weightsInput.value.trim();
            if (weights) {
                params.set('weights', weights);
            }
        }
        if (kind === 'sql' || kind === 'fetch') {
            params.set('dialect', dialectSelect.value);
        }
        if (kind === 'fetch') {
            const limit = parseInt(fetchLimitInput.value, 10);
            if (!Number.isNaN(limit) && limit > 0) {
                params.set('fetchLimit', limit);
            }
            const loops = parseInt(fetchLoopInput.value, 10);
            if (!Number.isNaN(loops) && loops > 0) {
                params.set('fetchLoops', loops);
            }
            const fetchSize = parseInt(fetchSizeInput.value, 10);
            if (!Number.isNaN(fetchSize) && fetchSize > 0) {
                params.set('fetchSize', fetchSize);
            }
        }
        if (kind === 'http') {
            const url = httpUrl.value.trim();
            if (url) {
                params.set('url', url);
            }
        }
        return params;
    }

    function buildUrlForPage(page) {
        const query = buildQuery().toString();
        const base = window.location.origin + contextPath + '/demo/' + encodeURIComponent(page);
        return query ? base + '?' + query : base;
    }

    function escapeHtml(str) {
        const map = {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"};
        return str.replace(/[&<>"']/g, ch => map[ch] || ch);
    }

    function updateVisibility() {
        const kind = kindSelect.value;
        weightsField.style.display = kind === 'mix' ? 'block' : 'none';
        httpUrlField.style.display = kind === 'http' ? 'block' : 'none';
        dialectField.style.display = (kind === 'sql' || kind === 'fetch') ? 'block' : 'none';
        if (fetchFields) {
            fetchFields.style.display = kind === 'fetch' ? 'grid' : 'none';
        }
        if (minField) {
            minField.style.display = kind === 'fetch' ? 'none' : 'block';
        }
        if (maxField) {
            maxField.style.display = kind === 'fetch' ? 'none' : 'block';
        }
    }

    function renderUrlPreview() {
        const pages = getPages();
        const query = buildQuery().toString();
        if (!pages.length) {
            generatedUrl.innerHTML = '<div>대상 페이지를 입력하세요.</div>';
            return;
        }
        const rows = pages.map((page, idx) => {
            const url = buildUrlForPage(page);
            return '<div>' + (idx + 1) + '. <strong>' + escapeHtml(page) + '</strong> → ' + escapeHtml(url) + '</div>';
        }).join('');
        generatedUrl.innerHTML = rows;
    }

    function appendLog(text) {
        if (responseBox.style.display === 'none') {
            responseBox.style.display = 'block';
            responseContent.textContent = '';
        }
        responseContent.textContent += text + '\n';
        responseContent.scrollTop = responseContent.scrollHeight;
    }

    async function runRequests() {
        const pages = getPages();
        if (!pages.length) {
            appendLog('⚠️ 호출할 페이지가 없습니다.');
            return;
        }
        responseBox.style.display = 'block';
        responseContent.textContent = '';
        const repeat = Math.max(1, parseInt(repeatInput.value, 10) || 1);
        for (const page of pages) {
            appendLog('=== /demo/' + page + ' ===');
            for (let i = 1; i <= repeat; i++) {
                const url = buildUrlForPage(page);
                const start = performance.now();
                appendLog('#' + i + ' GET ' + url);
                try {
                    const res = await fetch(url, { cache: 'no-store' });
                    const duration = (performance.now() - start).toFixed(1);
                    const body = await res.text();
                    appendLog('↳ status: ' + res.status + ' (' + duration + ' ms)');
                    const snippet = body.length > 800 ? body.slice(0, 800) + '\n…(생략)…' : body;
                    appendLog(snippet);
                } catch (err) {
                    appendLog('↳ error: ' + err.message);
                }
                appendLog('');
            }
        }
    }

    function addPage(value) {
        const name = sanitizePage(value);
        if (!name) return;
        const pages = getPages();
        if (!pages.includes(name)) {
            pages.push(name);
            pagesInput.value = pages.join('\n');
            updatePreview();
        }
    }

    function applyPreset(button) {
        try {
            const preset = JSON.parse(button.dataset.preset);
            if (preset.pages && Array.isArray(preset.pages)) {
                pagesInput.value = preset.pages.join('\n');
            } else if (preset.page) {
                pagesInput.value = sanitizePage(preset.page);
            }
            if (preset.kind) {
                kindSelect.value = preset.kind;
            }
            if (typeof preset.min === 'number') {
                minInput.value = preset.min;
            }
            if (typeof preset.max === 'number') {
                maxInput.value = preset.max;
            }
            if (preset.weights) {
                weightsInput.value = preset.weights;
            }
            if (preset.dialect) {
                dialectSelect.value = preset.dialect;
            }
            if (preset.url) {
                httpUrl.value = preset.url;
            }
            if (typeof preset.fetchLimit === 'number') {
                fetchLimitInput.value = preset.fetchLimit;
            }
            if (typeof preset.fetchLoops === 'number') {
                fetchLoopInput.value = preset.fetchLoops;
            }
            if (typeof preset.fetchSize === 'number') {
                fetchSizeInput.value = preset.fetchSize;
            }
            updatePreview();
        } catch (e) {
            console.error('preset parse error', e);
        }
    }

    function updatePreview() {
        updateVisibility();
        renderUrlPreview();
    }

    pagesInput.addEventListener('input', updatePreview);
    kindSelect.addEventListener('change', updatePreview);
    minInput.addEventListener('input', updatePreview);
    maxInput.addEventListener('input', updatePreview);
    weightsInput.addEventListener('input', updatePreview);
    httpUrl.addEventListener('input', updatePreview);
    dialectSelect.addEventListener('change', updatePreview);
    fetchLimitInput.addEventListener('input', updatePreview);
    fetchLoopInput.addEventListener('input', updatePreview);
    fetchSizeInput.addEventListener('input', updatePreview);

    addPageButton.addEventListener('click', () => {
        addPage(newPageInput.value);
        newPageInput.value = '';
    });
    newPageInput.addEventListener('keypress', (evt) => {
        if (evt.key === 'Enter') {
            evt.preventDefault();
            addPage(newPageInput.value);
            newPageInput.value = '';
        }
    });

    runFetch.addEventListener('click', runRequests);
    openTab.addEventListener('click', () => {
        const pages = getPages();
        if (!pages.length) {
            alert('열 페이지가 없습니다.');
            return;
        }
        if (pages.length > 6 && !confirm('총 ' + pages.length + '개의 탭을 엽니다. 계속할까요?')) {
            return;
        }
        pages.forEach((page, idx) => {
            const url = buildUrlForPage(page);
            setTimeout(() => window.open(url, '_blank'), idx * 150);
        });
    });

    resetForm.addEventListener('click', () => {
        pagesInput.value = 'home\nsearch\norder\nprofile\ncheckout';
        kindSelect.value = 'thread';
        minInput.value = 1000;
        maxInput.value = 1200;
        weightsInput.value = 'thread:60,sql:20,http:20';
        httpUrl.value = '';
        dialectSelect.value = 'postgres';
        repeatInput.value = 1;
        fetchLimitInput.value = 5000;
        fetchLoopInput.value = 3;
        fetchSizeInput.value = 0;
        updatePreview();
    });

    presetButtons.forEach(btn => btn.addEventListener('click', () => applyPreset(btn)));

    updatePreview();
})();
</script>
</body>
</html>
