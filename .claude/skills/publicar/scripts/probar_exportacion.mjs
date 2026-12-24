// Abre build/pwa (u otra carpeta o dirección https) en un Chrome oculto con pantalla de celular,
// espera a que cargue el juego, guarda una captura y falla si hubo errores.
// Uso: node probar_exportacion.mjs <carpeta|url> <captura.png>
import { spawn, spawnSync } from 'node:child_process';
import { createReadStream, existsSync, mkdtempSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { extname, join, resolve } from 'node:path';

const [target = 'build/pwa', shot = 'exportacion.png'] = process.argv.slice(2);
const LOAD_SECONDS = 30;
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png' };
const browsers = [
	process.env.CHROME,
	'C:/Program Files/Google/Chrome/Application/chrome.exe',
	'C:/Program Files (x86)/Google/Chrome/Application/chrome.exe',
	'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
	'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
	'/usr/bin/google-chrome', '/usr/bin/chromium',
];
const browser = browsers.find((path) => path && existsSync(path));
if (!browser) {
	console.error('No se encontró Chrome ni Edge. Indica su ruta en la variable CHROME.');
	process.exit(2);
}

let url = target;
let server;
if (!/^https?:/.test(target)) {
	const root = resolve(target);
	server = createServer((request, response) => {
		const name = decodeURIComponent(new URL(request.url, 'http://x').pathname);
		const file = join(root, name.endsWith('/') ? name + 'index.html' : name);
		if (!file.startsWith(root) || !existsSync(file) || !statSync(file).isFile()) {
			response.writeHead(404).end();
			return;
		}
		response.writeHead(200, { 'Content-Type': TYPES[extname(file)] ?? 'application/octet-stream' });
		createReadStream(file).pipe(response);
	});
	await new Promise((done) => server.listen(0, '127.0.0.1', done));
	url = `http://localhost:${server.address().port}/`;
}

const profile = mkdtempSync(join(tmpdir(), 'publicar-'));
const chrome = spawn(browser, ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${profile}`, '--no-first-run',
	'--mute-audio', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', 'about:blank'], { stdio: ['ignore', 'ignore', 'pipe'] });
const wait = (ms) => new Promise((done) => setTimeout(done, ms));
const errors = [];
let ready = false;
try {
	const port = await new Promise((done, fail) => {
		let log = '';
		setTimeout(() => fail(new Error('El navegador no respondió.')), 15000).unref();
		chrome.stderr.on('data', (data) => {
			log += data;
			const match = log.match(/DevTools listening on ws:\/\/[^:]+:(\d+)/);
			if (match) done(match[1]);
		});
	});
	const page = (await (await fetch(`http://127.0.0.1:${port}/json/list`)).json()).find((item) => item.type === 'page');
	const socket = new WebSocket(page.webSocketDebuggerUrl);
	await new Promise((done) => { socket.onopen = done; });
	const pending = new Map();
	let id = 0;
	// Una página bloqueada no contesta: se sigue sin su respuesta en lugar de esperar para siempre.
	const send = (method, params = {}) => Promise.race([wait(10000), new Promise((done) => {
		pending.set(++id, done);
		socket.send(JSON.stringify({ id, method, params }));
	})]);
	socket.onmessage = ({ data }) => {
		const message = JSON.parse(data);
		if (message.id) {
			pending.get(message.id)?.(message.result);
			pending.delete(message.id);
		} else if (message.method === 'Runtime.consoleAPICalled' && message.params.type === 'error') {
			errors.push(message.params.args.map((arg) => arg.value ?? arg.description).join(' '));
		} else if (message.method === 'Runtime.exceptionThrown') {
			const details = message.params.exceptionDetails;
			errors.push(details.exception?.description ?? details.text);
		} else if (message.method === 'Network.responseReceived' && message.params.response.status >= 400) {
			errors.push(`${message.params.response.status} ${message.params.response.url}`);
		}
	};
	await send('Runtime.enable');
	await send('Network.enable');
	await send('Emulation.setDeviceMetricsOverride', { width: 412, height: 915, deviceScaleFactor: 1, mobile: true });
	await send('Page.navigate', { url });
	const limit = Date.now() + LOAD_SECONDS * 1000;
	while (!ready && Date.now() < limit) {
		await wait(500);
		// La pantalla de carga se quita cuando arranca el juego (web/pagina-juego.html).
		const answer = await send('Runtime.evaluate', { expression:
			"document.readyState === 'complete' && !!document.getElementById('canvas') && !document.getElementById('status')?.checkVisibility()" });
		ready = answer?.result?.value === true;
	}
	await wait(3000);
	const image = await send('Page.captureScreenshot', { format: 'png' });
	if (image?.data) writeFileSync(shot, Buffer.from(image.data, 'base64'));
	else errors.push('El navegador no pudo hacer la captura.');
	send('Browser.close');
} catch (error) {
	errors.push(error.message);
} finally {
	server?.close();
	server?.closeAllConnections();
	if (chrome.exitCode === null) {
		await Promise.race([new Promise((done) => chrome.once('exit', done)), wait(3000)]);
		// En Windows, `kill` dejaría abiertos los procesos hijos.
		if (process.platform === 'win32') spawnSync('taskkill', ['/PID', String(chrome.pid), '/T', '/F'], { stdio: 'ignore' });
		else chrome.kill();
	}
	// Los procesos auxiliares del navegador tardan un poco en soltar sus archivos.
	for (let attempt = 0; attempt < 10 && existsSync(profile); attempt++) {
		await wait(500);
		try { rmSync(profile, { recursive: true, force: true }); } catch { /* se reintenta */ }
	}
}
if (!ready) errors.push(`El juego no terminó de cargar en ${LOAD_SECONDS} s.`);
for (const error of errors) console.log(`ERROR ${error}`);
console.log(errors.length ? `Resultado: ${errors.length} errores` : 'Resultado: el juego carga sin errores');
console.log(`Captura: ${resolve(shot)}`);
process.exit(errors.length ? 1 : 0);
