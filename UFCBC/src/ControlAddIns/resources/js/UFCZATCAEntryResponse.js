(function () {
    'use strict';

    function invoke(method, args) {
        Microsoft.Dynamics.NAV.InvokeExtensibilityMethod(method, args || []);
    }

    function el(tag, className, text) {
        const node = document.createElement(tag);
        if (className) node.className = className;
        if (text !== undefined && text !== null) node.textContent = text;
        return node;
    }

    function addStyle() {
        if (document.getElementById('ufc-zatca-entry-response-style')) return;
        const style = document.createElement('style');
        style.id = 'ufc-zatca-entry-response-style';
        style.textContent = `
            * { box-sizing: border-box; }
            html, body { width: 100%; height: 100%; min-width: 0; min-height: 0; margin: 0; overflow: hidden; color: #102a50; background: #f4f9ff; font-family: "Segoe UI", Arial, sans-serif; }
            button { font: inherit; }
            .zr-shell { position: relative; height: 100%; min-height: 0; overflow-x: hidden; overflow-y: auto; scrollbar-gutter: stable; padding: 24px 34px 30px; background: radial-gradient(1000px 440px at 82% -12%, rgba(177,255,220,.66), transparent 65%), radial-gradient(850px 340px at 48% 14%, rgba(197,226,255,.63), transparent 70%), linear-gradient(135deg, #f8fcff 0%, #f3f9ff 52%, #fbfffd 100%); }
            .zr-shell:before, .zr-shell:after { position: absolute; z-index: 0; width: 78%; height: 200px; border-radius: 50%; content: ""; pointer-events: none; }
            .zr-shell:before { top: -115px; right: -10%; border: 1px solid rgba(119,173,245,.18); background: rgba(255,255,255,.18); transform: rotate(-8deg); }
            .zr-shell:after { right: -23%; bottom: -150px; border: 1px solid rgba(85,222,173,.17); background: rgba(231,255,246,.34); transform: rotate(-12deg); }
            .zr-content { position: relative; z-index: 1; max-width: 1560px; margin: 0 auto; }
            .zr-header { display: flex; align-items: center; gap: 16px; margin: 0 6px 24px; }
            .zr-back { display: grid; width: 50px; height: 43px; place-items: center; border: 1px solid #b9d7fa; border-radius: 12px; color: #102a50; background: rgba(255,255,255,.85); box-shadow: 0 5px 14px rgba(44,105,180,.13); cursor: pointer; font-size: 31px; line-height: 1; }
            .zr-back:hover { background: #fff; box-shadow: 0 7px 18px rgba(44,105,180,.2); }
            .zr-title { margin: 0; color: #0c2158; font-size: 37px; font-weight: 780; letter-spacing: -.8px; line-height: 1; }
            .zr-summary { display: grid; grid-template-columns: 82px 1.1fr 1.15fr .95fr 1.05fr; align-items: center; min-height: 130px; margin-bottom: 25px; padding: 20px 26px; border: 1px solid #d4e4f6; border-radius: 20px; background: rgba(255,255,255,.83); box-shadow: 0 10px 26px rgba(38,92,158,.14), inset 0 1px rgba(255,255,255,.82); }
            .zr-document-icon { display: grid; width: 58px; height: 64px; place-items: center; border: 3px solid #0b235c; border-radius: 7px; color: #0b235c; font-size: 35px; font-weight: 800; }
            .zr-info { min-width: 0; padding: 3px 28px; border-right: 1px solid #cbd9e9; }
            .zr-info:last-child { border-right: 0; }
            .zr-label { display: block; color: #34496d; font-size: 15px; font-weight: 520; }
            .zr-value { display: block; overflow: hidden; margin-top: 8px; color: #081d54; font-size: 27px; font-weight: 780; text-overflow: ellipsis; white-space: nowrap; }
            .zr-status { display: flex; align-items: center; justify-content: center; gap: 13px; min-height: 84px; margin-left: 12px; padding: 13px 18px; border: 1px solid #b6efd0; border-radius: 16px; background: linear-gradient(135deg, #ebfff3, #bdf5cf); box-shadow: inset 0 1px rgba(255,255,255,.9), 0 5px 13px rgba(20,146,77,.17); color: #0a7336; }
            .zr-status .mark { display: grid; width: 43px; height: 43px; place-items: center; border-radius: 50%; background: #079430; box-shadow: 0 4px 11px rgba(11,139,52,.35); color: #fff; font-size: 25px; font-weight: 800; }
            .zr-status strong { font-size: 29px; letter-spacing: -.4px; }.zr-status.rejected, .zr-status.failed { color: #bf2438; border-color: #ffc2cb; background: linear-gradient(135deg, #fff0f2, #ffdfe4); }.zr-status.rejected .mark, .zr-status.failed .mark { background: #d83548; }.zr-status.awaitingresponse, .zr-status.submitting, .zr-status.readytosubmit { color: #9a6100; border-color: #f9d58a; background: linear-gradient(135deg, #fff9ea, #ffedc2); }.zr-status.awaitingresponse .mark, .zr-status.submitting .mark, .zr-status.readytosubmit .mark { background: #d28b00; }
            .zr-body { display: grid; grid-template-columns: minmax(0, 2.07fr) minmax(330px, .88fr); gap: 26px; }
            .zr-left { display: grid; gap: 24px; }.zr-card { overflow: hidden; border: 1px solid #d3e3f2; border-radius: 19px; background: rgba(255,255,255,.86); box-shadow: 0 9px 24px rgba(39,95,159,.13), inset 0 1px rgba(255,255,255,.9); }
            .zr-timeline { min-height: 174px; padding: 26px 30px 22px; }.zr-progress { display: grid; grid-template-columns: repeat(4, 1fr); position: relative; }.zr-progress:before { position: absolute; top: 22px; right: 11%; left: 11%; height: 4px; border-radius: 8px; background: #b6c8db; content: ""; }.zr-progress-line { position: absolute; top: 22px; left: 11%; width: calc(var(--progress, 0) * 26%); height: 4px; border-radius: 8px; background: linear-gradient(90deg, #08a533, #57d75d); box-shadow: 0 0 15px rgba(38,204,75,.48); }
            .zr-step { position: relative; z-index: 1; display: flex; align-items: center; flex-direction: column; min-width: 0; color: #657a96; text-align: center; }.zr-step-dot { display: grid; width: 47px; height: 47px; place-items: center; border: 3px solid #a8bacd; border-radius: 50%; background: #fff; color: #8aa0b8; font-size: 25px; font-weight: 800; }.zr-step.done { color: #102a50; }.zr-step.done .zr-step-dot { border-color: #10a935; color: #0e962d; box-shadow: 0 0 18px rgba(52,210,77,.24); }.zr-step.current .zr-step-dot { border-color: #008826; background: #0b972f; box-shadow: 0 0 23px rgba(32,209,66,.47); color: #fff; }.zr-step-label { margin-top: 11px; color: inherit; font-size: 15px; font-weight: 760; }.zr-step-date { min-height: 18px; margin-top: 6px; color: #526c8f; font-size: 12px; }.zr-step.current .zr-step-label { color: #087833; }
            .zr-section-title { display: flex; align-items: center; gap: 13px; margin: 0; padding: 22px 28px 16px; color: #0c2057; font-size: 26px; font-weight: 780; letter-spacing: -.3px; }.zr-section-title .zr-mini-mark { display: grid; width: 31px; height: 31px; place-items: center; border-radius: 7px; background: #098c2d; color: #fff; font-size: 20px; }.zr-message-table { width: calc(100% - 44px); margin: 0 22px 24px; border: 1px solid #d7e5f2; border-collapse: separate; border-spacing: 0; border-radius: 11px; overflow: hidden; }.zr-message-table th { padding: 13px 18px; background: linear-gradient(90deg, #e5f6ef, #effaf6); color: #0d2856; font-size: 15px; text-align: left; }.zr-message-table td { padding: 13px 18px; border-top: 1px solid #dce8f2; color: #172e57; font-size: 14px; }.zr-message-table th:first-child,.zr-message-table td:first-child { width: 210px; }.zr-message-table th:nth-child(2),.zr-message-table td:nth-child(2) { width: 180px; }.zr-severity { display: inline-flex; align-items: center; gap: 8px; min-width: 136px; padding: 7px 12px; border-radius: 9px; font-weight: 750; }.zr-severity.warning { background: #fff1ca; color: #ac6300; }.zr-severity.error { background: #ffe1e5; color: #c42b3e; }.zr-severity.information { background: #e3f1ff; color: #0c6bc7; }.zr-empty { padding: 25px 20px; color: #617893; text-align: center; }
            .zr-side { display: grid; align-content: start; gap: 24px; }.zr-side-title { padding: 16px 21px; background: linear-gradient(90deg, #edf9ff, #e7ddff); color: #0c2057; font-size: 21px; font-weight: 780; }.zr-fact { display: grid; grid-template-columns: minmax(0, .92fr) minmax(0, 1.25fr); gap: 0; margin: 9px 20px 21px; border-top: 1px solid #deebf5; }.zr-fact div { min-width: 0; padding: 11px 7px; border-bottom: 1px solid #e0eaf3; color: #112950; font-size: 13px; }.zr-fact div:nth-child(odd) { font-weight: 760; }.zr-fact div:nth-child(even) { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
            .zr-evidence { padding-bottom: 18px; }.zr-evidence .zr-side-title { background: linear-gradient(90deg, #eef7ff, #edf3ff); }.zr-evidence-row { display: grid; grid-template-columns: minmax(100px,.85fr) minmax(0,1fr) auto; align-items: center; gap: 8px; margin: 0 20px; padding: 11px 8px; border-bottom: 1px solid #e0eaf3; color: #102950; font-size: 13px; }.zr-evidence-row > strong { font-size: 14px; }.zr-evidence-ok { display: inline-flex; align-items: center; gap: 6px; color: #178537; }.zr-evidence-missing { color: #75869d; }.zr-evidence-button { min-width: 116px; min-height: 33px; padding: 0 10px; border: 1px solid #1885e8; border-radius: 6px; background: linear-gradient(180deg, #1994fa, #0872d8); box-shadow: 0 2px 5px rgba(19,113,216,.19); color: #fff; cursor: pointer; font-size: 12px; font-weight: 760; }.zr-evidence-button:hover { filter: brightness(1.05); }.zr-evidence-button.disabled { border-color: #d6e0eb; background: #edf2f7; box-shadow: none; color: #8597ad; cursor: default; }
            .zr-notice { display: flex; align-items: center; gap: 10px; margin: 0 0 21px; padding: 14px 17px; border: 1px solid #bcd9fb; border-radius: 12px; background: rgba(229,243,255,.78); color: #173b6b; font-size: 14px; }.zr-notice i { display: grid; width: 23px; height: 23px; place-items: center; border-radius: 50%; background: #177ada; color: #fff; font-style: normal; font-weight: 800; }
            .zr-top-actions { display: flex; flex-wrap: wrap; gap: 9px; justify-content: flex-end; margin-left: auto; }.zr-top-action { min-height: 38px; padding: 0 15px; border: 1px solid #a8cff5; border-radius: 8px; background: rgba(255,255,255,.87); box-shadow: 0 3px 9px rgba(45,103,169,.12); color: #0d3163; cursor: pointer; font-size: 13px; font-weight: 750; }.zr-top-action.primary { border-color: #0a83e6; background: linear-gradient(180deg, #1995fa, #0873dc); box-shadow: 0 3px 11px rgba(0,117,223,.27); color: #fff; }.zr-top-action.disabled { opacity: .53; cursor: default; }
            .ze-shell { position: relative; height: 100%; min-height: 0; overflow-x: hidden; overflow-y: auto; scrollbar-gutter: stable; padding: 20px 22px 32px; background: radial-gradient(1050px 430px at 73% -12%, rgba(208,229,255,.67), transparent 67%), radial-gradient(640px 340px at 100% 0, rgba(163,255,211,.4), transparent 65%), #f6fbff; }.ze-shell:after { position: absolute; right: -12%; bottom: -160px; width: 78%; height: 270px; border: 1px solid rgba(92,211,160,.19); border-radius: 50%; background: rgba(239,255,249,.4); content: ""; transform: rotate(-9deg); }.ze-content { position: relative; z-index: 1; max-width: 1650px; margin: 0 auto; }.ze-header { display: flex; align-items: flex-start; gap: 18px; }.ze-title { margin: 0; color: #0b2057; font-size: 36px; font-weight: 800; letter-spacing: -.8px; }.ze-subrow { display: flex; flex-wrap: wrap; gap: 10px; margin-top: 12px; }.ze-badge { display: inline-flex; align-items: center; min-height: 34px; padding: 0 16px; border-radius: 19px; background: #dcebff; color: #075fca; font-size: 14px; font-weight: 780; }.ze-badge.received { background: #dbf9e4; color: #057732; }.ze-actions { display: flex; flex-wrap: wrap; gap: 10px; justify-content: flex-end; margin-left: auto; }.ze-alert { display: flex; align-items: center; gap: 12px; margin-top: 20px; padding: 13px 19px; border: 1px solid #9dcaff; border-radius: 11px; background: rgba(223,241,255,.82); color: #153866; font-size: 14px; }.ze-alert i { display: grid; width: 29px; height: 29px; place-items: center; border: 2px solid #187fe3; border-radius: 50%; color: #1874cf; font-style: normal; font-weight: 800; }.ze-kpis { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 18px; margin-top: 20px; }.ze-kpi { min-height: 104px; padding: 17px 19px; border: 1px solid #c9dff7; border-top: 4px solid #1689ef; border-radius: 14px; background: rgba(255,255,255,.88); box-shadow: 0 8px 18px rgba(38,97,162,.12); }.ze-kpi.green { border-top-color: #0aaa67; }.ze-kpi.amber { border-top-color: #eda300; }.ze-kpi.warning { border-top-color: #f3a100; }.ze-kpi-row { display: flex; align-items: center; gap: 13px; }.ze-kpi-icon { display: grid; width: 48px; height: 48px; place-items: center; border-radius: 10px; background: #e5f6ed; color: #079434; font-size: 28px; font-weight: 800; }.ze-kpi.amber .ze-kpi-icon,.ze-kpi.warning .ze-kpi-icon { background: #fff3da; color: #cd8100; }.ze-kpi-label { color: #0f2a57; font-size: 16px; font-weight: 780; }.ze-kpi-value { margin: 7px 0 0 61px; color: #526c8e; font-size: 13px; }.ze-main { display: grid; grid-template-columns: minmax(0, 1.95fr) minmax(330px, 1.05fr); gap: 20px; margin-top: 20px; }.ze-main .zr-card { border-radius: 14px; }.ze-timeline-title { margin: 0; padding: 15px 22px 0; color: #0d2857; font-size: 23px; font-weight: 790; }.ze-timeline .zr-timeline { margin-top: 0; border: 0; box-shadow: none; background: transparent; }.ze-evidence .zr-evidence-row { margin: 0 14px; }.ze-evidence .zr-side-title,.ze-main .zr-side-title { border-bottom: 2px solid #896cff; }.ze-bottom-evidence { display: flex; gap: 18px; margin-top: 20px; padding-bottom: 8px; }.ze-bottom-evidence .ze-bottom-card { display: flex; flex: 0 1 355px; align-items: center; gap: 13px; min-height: 82px; padding: 16px 20px; border: 1px solid #b5ead0; border-left: 4px solid #08b989; border-radius: 14px; background: linear-gradient(135deg, #fff, #ddfff0); box-shadow: 0 7px 16px rgba(30,123,92,.12); color: #0d2a55; font-size: 20px; font-weight: 780; }.ze-bottom-card:nth-child(1) { border-left-color: #14aaf5; }.ze-bottom-card:nth-child(3) { border-left-color: #9560fc; }.ze-bottom-card .tick { color: #079739; font-size: 23px; }
            .ze-bottom-evidence .ze-bottom-card { cursor: pointer; text-align: left; }.ze-bottom-evidence .ze-bottom-card.disabled { border-color: #d8e2ec; background: #f1f5f8; box-shadow: none; color: #8090a5; cursor: not-allowed; }.ze-bottom-evidence .ze-bottom-card.disabled .tick { color: #8293a7; }
            @media (max-width: 1180px) { .zr-shell { padding: 20px; }.zr-summary { grid-template-columns: 70px repeat(3, minmax(0,1fr)); }.zr-status { grid-column: 2 / -1; margin: 16px 0 0; }.zr-body { grid-template-columns: 1fr; }.zr-side { grid-template-columns: repeat(2, minmax(0,1fr)); } }
            @media (max-width: 980px) { .ze-kpis { grid-template-columns: repeat(2, minmax(0,1fr)); }.ze-main { grid-template-columns: 1fr; }.ze-actions { margin: 15px 0 0; justify-content: flex-start; }.ze-header { flex-wrap: wrap; } }
            @media (max-width: 780px) { .zr-title,.ze-title { font-size: 29px; }.zr-header { flex-wrap: wrap; }.zr-top-actions { width: 100%; justify-content: flex-start; margin: 0; }.zr-summary { grid-template-columns: 1fr 1fr; padding: 18px; }.zr-document-icon { display: none; }.zr-info { padding: 10px 13px; }.zr-info:nth-of-type(3) { border-right: 0; }.zr-status { grid-column: 1 / -1; }.zr-body, .zr-side { grid-template-columns: 1fr; }.zr-timeline { overflow-x: auto; }.zr-progress { min-width: 650px; }.zr-message-table { display: block; overflow-x: auto; }.zr-message-table th:first-child,.zr-message-table td:first-child { width: 165px; }.zr-section-title { font-size: 21px; }.zr-evidence-row { grid-template-columns: 1fr auto; }.zr-evidence-row > span { grid-column: 1; }.zr-evidence-row button { grid-column: 2; grid-row: 1 / 3; }.ze-kpis { grid-template-columns: 1fr; }.ze-bottom-evidence { flex-direction: column; } }
        `;
        document.head.appendChild(style);
    }

    function normalized(value) { return String(value || '').toLowerCase().replace(/\s+/g, ''); }
    function isFinal(status) { return ['cleared', 'reported', 'rejected', 'failed'].indexOf(normalized(status)) >= 0; }
    function statusName(model) {
        const status = normalized(model.status);
        if (status === 'cleared') return 'Cleared';
        if (status === 'reported') return 'Reported';
        if (status === 'rejected') return 'Rejected';
        if (status === 'failed') return 'Failed';
        if (status === 'awaitingresponse') return 'Awaiting response';
        if (status === 'submitting') return 'Submitting';
        if (status === 'readytosubmit') return 'Ready to submit';
        return 'Draft';
    }
    function eventButton(label, eventName, active, primary) {
        const button = el('button', 'zr-top-action' + (primary ? ' primary' : '') + (!active ? ' disabled' : ''), label);
        button.type = 'button';
        button.disabled = !active;
        if (active) button.addEventListener('click', function () { invoke(eventName); });
        return button;
    }
    function evidenceButton(label, eventName, active) {
        const button = el('button', 'zr-evidence-button' + (!active ? ' disabled' : ''), label);
        button.type = 'button'; button.disabled = !active;
        if (active) button.addEventListener('click', function () { invoke(eventName); });
        return button;
    }
    function infoBlock(label, value) {
        const block = el('div', 'zr-info');
        block.appendChild(el('span', 'zr-label', label));
        block.appendChild(el('strong', 'zr-value', value || '—'));
        return block;
    }
    function addTimeline(host, model) {
        const card = el('section', 'zr-card zr-timeline');
        const progress = el('div', 'zr-progress');
        const steps = [
            { label: 'Prepared', date: model.queuedAt, done: !!model.queuedAt },
            { label: 'Submitted to ZATCA', date: model.submittedAt, done: !!model.submittedAt },
            { label: 'Response received', date: model.responseReceivedAt, done: !!model.responseReceivedAt },
            { label: statusName(model), date: model.responseReceivedAt, done: isFinal(model.status) }
        ];
        let lastDone = 0;
        steps.forEach(function (step, index) { if (step.done) lastDone = index; });
        progress.style.setProperty('--progress', String(lastDone));
        const line = el('span', 'zr-progress-line'); progress.appendChild(line);
        steps.forEach(function (step, index) {
            const node = el('div', 'zr-step' + (step.done ? ' done' : '') + ((index === lastDone && step.done) ? ' current' : ''));
            node.appendChild(el('span', 'zr-step-dot', step.done ? '✓' : '○'));
            node.appendChild(el('span', 'zr-step-label', step.label));
            node.appendChild(el('span', 'zr-step-date', step.date || '—'));
            progress.appendChild(node);
        });
        card.appendChild(progress); host.appendChild(card);
    }
    function addMessages(host, model) {
        const card = el('section', 'zr-card');
        const title = el('h2', 'zr-section-title');
        title.appendChild(el('span', 'zr-mini-mark', '!')); title.appendChild(document.createTextNode('Validation messages'));
        card.appendChild(title);
        const table = el('table', 'zr-message-table');
        const head = el('thead'); const hr = el('tr');
        ['Severity', 'Code', 'Message'].forEach(function (name) { hr.appendChild(el('th', '', name)); });
        head.appendChild(hr); table.appendChild(head);
        const body = el('tbody'); const messages = model.messages || [];
        const integrationFailure = normalized(model.status) === 'failed' && !!model.errorMessage;
        if (integrationFailure) {
            const row = el('tr'); const severityCell = el('td');
            severityCell.appendChild(el('span', 'zr-severity error', '⚠ Error'));
            row.appendChild(severityCell);
            row.appendChild(el('td', '', 'SUBMISSION-FAILED'));
            row.appendChild(el('td', '', model.errorMessage));
            body.appendChild(row);
        }
        if (messages.length === 0) {
            if (!integrationFailure) {
                const row = el('tr'); const cell = el('td', 'zr-empty', model.validationStatus ? 'No validation messages were returned.' : 'The response has not been received yet.'); cell.colSpan = 3; row.appendChild(cell); body.appendChild(row);
            }
        } else {
            messages.forEach(function (message) {
                const row = el('tr'); const severity = normalized(message.severity) || 'information';
                const severityCell = el('td'); severityCell.appendChild(el('span', 'zr-severity ' + severity, severity === 'error' ? '⚠ Error' : severity === 'warning' ? '⚠ Warning' : 'ⓘ Information'));
                row.appendChild(severityCell); row.appendChild(el('td', '', message.code || '—')); row.appendChild(el('td', '', message.message || '—')); body.appendChild(row);
            });
        }
        table.appendChild(body); card.appendChild(table); host.appendChild(card);
    }
    function factsCard(model) {
        const card = el('section', 'zr-card'); card.appendChild(el('div', 'zr-side-title', 'ZATCA Transmission (FactBox)'));
        const facts = el('div', 'zr-fact');
        [['Transmission ID', model.transmissionId], ['Correlation ID', model.correlationId], ['Event ID', model.eventId], ['Channel ID', model.channelId]].forEach(function (pair) { facts.appendChild(el('div', '', pair[0])); facts.appendChild(el('div', '', pair[1] || '—')); });
        card.appendChild(facts); return card;
    }
    function evidenceCard(model) {
        const card = el('section', 'zr-card zr-evidence'); card.appendChild(el('div', 'zr-side-title', 'Evidence Available'));
        const rows = [
            ['Request JSON', model.hasRequestPayload, 'View JSON', 'DownloadRequestPayload'],
            ['Signed XML', model.hasSignedXml, 'Download XML', 'DownloadSignedXml'],
            ['Invoice hash', !!model.invoiceHash, model.invoiceHash || 'Not returned', ''],
            ['QR payload', model.hasQrPayload, 'Download QR', 'DownloadQrPayload'],
            ['Raw response', model.hasRawResponse, 'Download JSON', 'DownloadRawResponse']
        ];
        rows.forEach(function (row) {
            const line = el('div', 'zr-evidence-row'); line.appendChild(el('strong', '', row[0]));
            line.appendChild(el('span', row[1] ? 'zr-evidence-ok' : 'zr-evidence-missing', row[1] ? '● Available' : (row[0] === 'Invoice hash' ? row[2] : '— Not available')));
            if (row[3]) line.appendChild(evidenceButton(row[2], row[3], !!row[1])); else line.appendChild(el('span'));
            card.appendChild(line);
        });
        return card;
    }
    function entryKpi(kind, icon, title, detail, value) {
        const card = el('section', 'ze-kpi ' + kind);
        const row = el('div', 'ze-kpi-row'); row.appendChild(el('span', 'ze-kpi-icon', icon)); row.appendChild(el('strong', 'ze-kpi-label', title)); card.appendChild(row);
        card.appendChild(el('div', 'ze-kpi-value', value || detail || '—'));
        return card;
    }
    function bottomEvidence(label, available, eventName, value) {
        const card = el('button', 'ze-bottom-card' + (!available ? ' disabled' : ''));
        card.type = 'button';
        card.disabled = !available;
        card.title = available ? (eventName ? 'Open ' + label : 'Copy ' + label) : label + ' is not available yet';
        card.appendChild(el('span', 'tick', available ? '▤ ✓' : '▤ —'));
        const labelNode = el('span', '', label);
        card.appendChild(labelNode);
        if (!available)
            return card;
        if (eventName) {
            card.addEventListener('click', function () { invoke(eventName); });
            return card;
        }
        card.addEventListener('click', function () {
            const copied = function () {
                labelNode.textContent = 'Invoice hash copied';
                window.setTimeout(function () { labelNode.textContent = label; }, 1800);
            };
            if (navigator.clipboard && navigator.clipboard.writeText)
                navigator.clipboard.writeText(value).then(copied).catch(function () { invoke('CopyInvoiceHash'); });
            else
                invoke('CopyInvoiceHash');
        });
        return card;
    }
    function renderEntry(model) {
        addStyle(); document.body.replaceChildren();
        const shell = el('main', 'ze-shell'); const content = el('div', 'ze-content');
        const header = el('header', 'ze-header'); const headerCopy = el('div'); headerCopy.appendChild(el('h1', 'ze-title', 'ZATCA E-Invoice Entry'));
        const badges = el('div', 'ze-subrow'); badges.appendChild(el('span', 'ze-badge', 'BC → ZATCA')); badges.appendChild(el('span', 'ze-badge received', model.hasRawResponse ? '● Response received' : '● Awaiting response')); headerCopy.appendChild(badges); header.appendChild(headerCopy);
        const actions = el('div', 'ze-actions'); actions.appendChild(eventButton('</> View Signed XML', 'DownloadSignedXml', !!model.hasSignedXml, true)); actions.appendChild(eventButton('▣ View QR Payload', 'DownloadQrPayload', !!model.hasQrPayload, true)); actions.appendChild(eventButton('↗ Open Source Document', 'OpenSourceDocument', !!model.canOpenSource, false)); header.appendChild(actions); content.appendChild(header);
        const alert = el('div', 'ze-alert'); alert.appendChild(el('i', '', 'i')); alert.appendChild(document.createTextNode(model.notice || 'ZATCA has processed the invoice and returned a response.')); content.appendChild(alert);
        const kpis = el('div', 'ze-kpis');
        kpis.appendChild(entryKpi('', '✓', 'Submitted', '', model.submittedAt));
        kpis.appendChild(entryKpi('amber', '◷', 'Awaiting Response', '', model.status === 'Awaiting Response' ? 'In progress' : '—'));
        kpis.appendChild(entryKpi('green', '✓', 'Cleared or Reported', '', isFinal(model.status) ? statusName(model) : '—'));
        kpis.appendChild(entryKpi('warning', '!', 'Validation Messages', '', String(model.warningCount || 0) + ' warnings, ' + String(model.errorCount || 0) + ' errors'));
        content.appendChild(kpis);
        const main = el('div', 'ze-main'); const left = el('div'); addMessages(left, model);
        const timelineCard = el('section', 'zr-card ze-timeline'); timelineCard.appendChild(el('h2', 'ze-timeline-title', 'Transmission Timeline')); const timelineHolder = el('div'); addTimeline(timelineHolder, model); const timelineSection = timelineHolder.firstChild; timelineSection.classList.remove('zr-card'); timelineCard.appendChild(timelineSection.firstChild); left.appendChild(timelineCard); main.appendChild(left);
        const side = el('aside', 'zr-side'); side.appendChild(factsCard(model)); side.appendChild(evidenceCard(model)); main.appendChild(side); content.appendChild(main);
        const evidence = el('div', 'ze-bottom-evidence'); evidence.appendChild(bottomEvidence('Signed XML', !!model.hasSignedXml, 'DownloadSignedXml')); evidence.appendChild(bottomEvidence('Invoice hash', !!model.invoiceHash, '', model.invoiceHash)); evidence.appendChild(bottomEvidence('QR payload', !!model.hasQrPayload, 'DownloadQrPayload')); content.appendChild(evidence);
        shell.appendChild(content); document.body.appendChild(shell);
    }
    function render(model) {
        addStyle(); document.body.replaceChildren();
        const shell = el('main', 'zr-shell'); const content = el('div', 'zr-content');
        const header = el('header', 'zr-header');
        const back = el('button', 'zr-back', '←'); back.type = 'button'; back.title = 'Back to ZATCA entries'; back.addEventListener('click', function () { invoke('BackToEntries'); }); header.appendChild(back);
        header.appendChild(el('h1', 'zr-title', 'ZATCA E-Invoice Response'));
        content.appendChild(header);

        const summary = el('section', 'zr-summary'); summary.appendChild(el('div', 'zr-document-icon', '▤')); summary.appendChild(infoBlock('Document No.', model.documentNo || model.invoiceNo)); summary.appendChild(infoBlock('Customer', model.customer)); summary.appendChild(infoBlock('Amount (' + (model.currency || 'SAR') + ')', model.amount));
        const status = normalized(model.status); const statusBox = el('div', 'zr-status ' + status); statusBox.appendChild(el('span', 'mark', status === 'rejected' || status === 'failed' ? '!' : status === 'awaitingresponse' || status === 'submitting' || status === 'readytosubmit' ? '◷' : '✓')); statusBox.appendChild(el('strong', '', statusName(model))); summary.appendChild(statusBox); content.appendChild(summary);

        const body = el('div', 'zr-body'); const left = el('div', 'zr-left'); addTimeline(left, model); addMessages(left, model); body.appendChild(left); const side = el('aside', 'zr-side'); side.appendChild(factsCard(model)); side.appendChild(evidenceCard(model)); body.appendChild(side); content.appendChild(body); shell.appendChild(content); document.body.appendChild(shell);
        const evidence = el('div', 'ze-bottom-evidence'); evidence.appendChild(bottomEvidence('Signed XML', !!model.hasSignedXml, 'DownloadSignedXml')); evidence.appendChild(bottomEvidence('Invoice hash', !!model.invoiceHash, '', model.invoiceHash)); evidence.appendChild(bottomEvidence('QR payload', !!model.hasQrPayload, 'DownloadQrPayload')); content.appendChild(evidence);
    }
    window.RenderResponse = function (responseJson) {
        let model = {};
        try { model = JSON.parse(responseJson || '{}'); } catch (error) { model = { notice: 'The ZATCA response screen could not read the entry data.' }; }
        if (model.viewMode === 'entry') renderEntry(model); else render(model);
    };
    addStyle();
    invoke('AddInReady');
}());
