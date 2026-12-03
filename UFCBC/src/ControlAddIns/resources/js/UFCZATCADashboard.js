(function () {
    'use strict';

    function invoke(name) {
        Microsoft.Dynamics.NAV.InvokeExtensibilityMethod(name, []);
    }

    function element(tag, className, text) {
        const node = document.createElement(tag);
        if (className) node.className = className;
        if (text) node.textContent = text;
        return node;
    }

    const style = document.createElement('style');
    style.textContent = `
        * { box-sizing: border-box; }
        html, body { width: 100%; height: 100%; margin: 0; overflow: hidden; font-family: "Segoe UI", Arial, sans-serif; }
        .zd-shell { min-height: 100%; padding: 36px 44px; color: #102b5c; background: radial-gradient(1000px 360px at 88% -10%, rgba(155, 255, 204, .55), transparent 66%), radial-gradient(800px 330px at 38% 8%, rgba(194, 224, 255, .68), transparent 68%), linear-gradient(135deg, #fafdff, #f1f8ff 60%, #f9fffc); }
        .zd-content { max-width: 1280px; margin: 0 auto; }
        .zd-title { margin: 0; color: #0b2259; font-size: 38px; font-weight: 780; letter-spacing: -.8px; }
        .zd-subtitle { margin: 10px 0 28px; color: #527096; font-size: 18px; }
        .zd-tiles { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 26px; max-width: 960px; }
        .zd-tile { display: flex; min-height: 210px; align-items: flex-start; gap: 21px; padding: 29px; border: 1px solid #cddff2; border-top: 5px solid #1488ef; border-radius: 19px; background: rgba(255, 255, 255, .9); box-shadow: 0 12px 28px rgba(37, 91, 153, .14), inset 0 1px rgba(255,255,255,.95); color: inherit; cursor: pointer; text-align: left; transition: transform .15s ease, box-shadow .15s ease; }
        .zd-tile.setup { border-top-color: #08a66a; }
        .zd-tile:hover { transform: translateY(-3px); box-shadow: 0 16px 32px rgba(37, 91, 153, .2); }
        .zd-icon { display: grid; flex: 0 0 auto; width: 58px; height: 58px; place-items: center; border-radius: 15px; background: #e5f2ff; color: #0879df; font-size: 29px; font-weight: 800; }
        .setup .zd-icon { background: #e0f9ec; color: #07904e; }
        .zd-copy { min-width: 0; }
        .zd-label { display: block; margin-bottom: 10px; color: #60799b; font-size: 13px; font-weight: 800; letter-spacing: .7px; }
        .zd-name { display: block; color: #0c285c; font-size: 26px; font-weight: 780; letter-spacing: -.3px; }
        .zd-description { display: block; margin-top: 12px; color: #506d94; font-size: 16px; line-height: 1.5; }
        .zd-open { display: inline-block; margin-top: 20px; color: #087ce4; font-size: 16px; font-weight: 760; }
        .setup .zd-open { color: #078b50; }
        @media (max-width: 760px) { .zd-shell { padding: 25px; overflow-y: auto; } .zd-title { font-size: 31px; } .zd-tiles { grid-template-columns: 1fr; } }
    `;
    document.head.appendChild(style);

    function tile(icon, label, name, description, eventName, className) {
        const button = element('button', 'zd-tile ' + className);
        button.type = 'button';
        button.appendChild(element('span', 'zd-icon', icon));
        const copy = element('span', 'zd-copy');
        copy.appendChild(element('span', 'zd-label', label));
        copy.appendChild(element('strong', 'zd-name', name));
        copy.appendChild(element('span', 'zd-description', description));
        copy.appendChild(element('span', 'zd-open', 'Open ' + name + ' →'));
        button.appendChild(copy);
        button.addEventListener('click', function () { invoke(eventName); });
        return button;
    }

    window.RenderDashboard = function () {
        document.body.replaceChildren();
        const shell = element('main', 'zd-shell');
        const content = element('div', 'zd-content');
        content.appendChild(element('h1', 'zd-title', 'ZATCA Compliant E-Invoices'));
        content.appendChild(element('p', 'zd-subtitle', 'Configure the integration and manage your ZATCA e-invoice submissions in one workspace.'));
        const tiles = element('div', 'zd-tiles');
        tiles.appendChild(tile('▤', 'PROCESSING', 'ZATCA E-Invoice Entries', 'Review invoices, submit them to ZATCA, and inspect the returned response.', 'OpenZatcaEntries', 'entries'));
        tiles.appendChild(tile('⚙', 'CONFIGURATION', 'ZATCA Setup', 'Maintain the API endpoints, credentials, seller details, and processing settings.', 'OpenZatcaSetup', 'setup'));
        content.appendChild(tiles);
        shell.appendChild(content);
        document.body.appendChild(shell);
    };

    invoke('AddInReady');
}());
