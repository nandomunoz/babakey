// Arranca la versión web en Chrome y comprueba idioma por URL, noindex y que no haya errores.
// Uso: node tests/smoke.cjs build/web   (CHROME = ruta del navegador, opcional)
const http = require('node:http'), fs = require('node:fs'), path = require('node:path'), assert = require('node:assert');
const { chromium } = require('playwright-core');
const root = path.resolve(process.argv[2]);
const types = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.png': 'image/png' };

const server = http.createServer((req, res) => {
	const file = path.join(root, new URL(req.url, 'http://x').pathname.replace(/^\/babakey\//, '/').replace(/\/$/, '/index.html'));
	if (!file.startsWith(root) || !fs.existsSync(file)) return res.writeHead(404).end();
	res.writeHead(200, { 'content-type': types[path.extname(file)] || 'application/octet-stream' });
	fs.createReadStream(file).pipe(res);
});

const titles = { es: 'Las llaves de papá', en: "Dad's Keys", ar: 'مفاتيح بابا' };

const cases = [
	['?lang=es', 'en-US', 'es', false],
	['?lang=en', 'es-ES', 'en', true],
	['?lang=ar', 'es-ES', 'ar', true],
	['?lang=xx', 'es-ES', 'es', false],
	['', 'fr-FR', 'en', true],
];

async function check(browser, base, [query, locale, expected, touch]) {
	const context = await browser.newContext({
		locale, hasTouch: touch, isMobile: touch, viewport: touch ? { width: 390, height: 844 } : { width: 1280, height: 720 },
	});
	const page = await context.newPage();
	const errors = [];
	page.on('pageerror', (e) => errors.push(e.message));
	page.on('console', (m) => { if (/SCRIPT ERROR|^ERROR/.test(m.text())) errors.push(m.text()); });
	await page.goto(base + query);
	assert.equal(await page.evaluate(() => document.getElementById('status-progress')?.lang), expected, 'idioma de la barra de carga');
	// El motor retira #status al arrancar.
	await page.waitForFunction(() => {
		const status = document.getElementById('status');
		return !status || getComputedStyle(status).visibility === 'hidden';
	}, null, { timeout: 90000, polling: 500 });
	await page.waitForTimeout(1500);
	assert.equal(await page.evaluate(() => document.documentElement.lang), expected, `idioma con "${query}"`);
	assert.equal(await page.title(), titles[expected], 'título de la pestaña');
	assert.match(await page.getAttribute('meta[name=robots]', 'content'), /noindex/);
	assert.deepEqual(errors, []);
	console.log('ok', query || '(sin lang)', locale, '->', expected, touch ? 'táctil' : 'escritorio');
	await context.close();
}

(async () => {
	await new Promise((r) => server.listen(0, '127.0.0.1', r));
	const base = `http://127.0.0.1:${server.address().port}/babakey/`;
	const browser = await chromium.launch({
		...(process.env.CHROME ? { executablePath: process.env.CHROME } : { channel: 'chrome' }),
		args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--mute-audio'],
	});
	let code = 0;
	try {
		for (const c of cases) await check(browser, base, c);
	} catch (e) {
		console.error(e.message);
		code = 1;
	}
	await Promise.race([browser.close(), new Promise((r) => setTimeout(r, 5000))]);
	process.exit(code);
})();
